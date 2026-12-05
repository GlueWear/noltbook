::  %noltbook-calls: managed Galene/TURN call access, bundled with Noltbook.
::
::  ROLES. One agent, two roles, decided by whether a gateway key is set:
::
::    ordinary ship   holds only non-secret service configuration and sends
::                    %call-request to its configured broker over Ames.
::    broker ship     additionally holds the loopback gateway key, and is the
::                    only installation that ever talks to the gateway.
::
::  AUTHORITY. The broker reads src.bowl and uses it as the subject. Nothing
::  in a request payload can name a different host, so a ship can only ever
::  act inside its own namespace. The intended participant travels as a
::  SEPARATE field: naming a participant grants that participant access to
::  the requester's room, it does not transfer authority to them.
::
::  SECRETS. The gateway key lives only in broker state and is never emitted
::  by a scry, a fact, or a log line. Galene join tokens and TURN credentials
::  pass through in typed form to one local agent and are never logged, never
::  scryable, and never cached past their expiry.
::
::  This agent does NOT touch the existing Noltbook mesh call path. It has no
::  Eyre binding and no browser-reachable mark.
::
/-  nc=noltbook-calls, noltbook
/+  default-agent, dbug
|%
+$  versioned-state
  $%  state-0
      state-1
      state-2
      state-3
      state-4
  ==
::  The %0 shapes, kept ONLY so old state can be read and discarded. The log
::  and last-health are bounded diagnostics, never durable data, so dropping
::  them is the smallest safe migration.
+$  safe-row-0  [req=@ud host=@p op=@tas ok=? err=(unit call-error:nc) at=@da]
+$  health-0    [ok=? at=@da note=@t]
::  pend: an in-flight request, keyed by [authenticated-ship request-id].
::  `return` is the LOCAL agent to hand a completed access grant to.
::  pend-0: the shape %0 and %1 were SAVED with. A widened mold must never
::  be applied retroactively to an older state version -- the saved noun does
::  not have the extra slot, and !< then refuses the whole state.
+$  pend-0
  $:  at=@da
      op=@tas
      room=@tas
      who=(unit @p)
      return=(unit @tas)
  ==
+$  pend
  $:  at=@da
      op=@tas
      room=@tas
      who=(unit @p)
      return=(unit @tas)
      context=ctx:nc
  ==
+$  state-0
  $:  %0
      ::  ---- client configuration (non-secret)
      broker=@p
      mode=service-mode:nc
      ::  ---- BROKER ONLY. Never emitted anywhere.
      gateway-key=@t
      ::  ---- in flight
      ::  outbox: requests WE sent, keyed by [broker request-id]
      ::  pending: requests sent TO US as broker, keyed by [requester id]
      ::  They are separate maps because a ship that brokers for itself
      ::  would otherwise collide on one key.
      outbox=(map [@p @ud] pend-0)
      pending=(map [@p @ud] pend-0)
      ::  ---- safe history: outcomes only, never credentials
      log=(list safe-row-0)
      last-health=(unit health-0)
  ==
+$  state-1
  $:  %1
      broker=@p
      mode=service-mode:nc
      gateway-key=@t
      outbox=(map [@p @ud] pend-0)
      pending=(map [@p @ud] pend-0)
      log=(list safe-row:nc)
      last-health=(unit health:nc)
  ==
+$  state-2
  $:  %2
      broker=@p
      mode=service-mode:nc
      gateway-key=@t
      outbox=(map [@p @ud] pend)
      pending=(map [@p @ud] pend)
      log=(list safe-row:nc)
      last-health=(unit health:nc)
      ::  DEVELOPMENT gate for the backend SFU path. Default %.n, so an
      ::  ordinary call produces no managed-infrastructure traffic at all.
      ::  Read synchronously by %noltbook via a scry, which is why %noltbook
      ::  itself needs no new state and no migration.
      sfu-gate=?
  ==
+$  state-3
  $:  %3
      broker=@p
      mode=service-mode:nc
      ::  BROKER-LOCAL. Never transmitted to a requesting ship.
      gateway-base=@t
      ::  BROKER-ONLY SECRET. Never emitted anywhere.
      gateway-key=@t
      outbox=(map [@p @ud] pend)
      pending=(map [@p @ud] pend)
      log=(list safe-row:nc)
      last-health=(unit health:nc)
      ::  Correlates a safe health scry with the button press that requested it.
      last-health-req=(unit @ud)
      sfu-gate=?
      ::  Safe outcome only; never contains the submitted key.
      last-config=(unit config-result:nc)
  ==
+$  state-4
  $:  %4
      broker=@p
      mode=service-mode:nc
      gateway-base=@t
      gateway-key=@t
      outbox=(map [@p @ud] pend)
      pending=(map [@p @ud] pend)
      log=(list safe-row:nc)
      last-health=(unit health:nc)
      last-health-req=(unit @ud)
      sfu-gate=?
      last-config=(unit config-result:nc)
      ::  the lanes every request and answer travels on (LANES below)
      =pools
  ==
::  LANES. A request used to go out on a wire of its own (/ask/<req>) and so did
::  its answer (/ans/~ship/<req>). Gall never closes the Ames flow a poke used,
::  so every call request left one flow open for good on the asking ship and one
::  on the broker: 85,435 on ~nolset by 2026-12-01, 98.6% of the flows it had
::  opened, and nothing on a 408 kernel can remove them.
::
::  Now each [direction ship] pair keeps a small pool of numbered lanes,
::  /lane/ask/~broker/<n> and /lane/ans/~ship/<n>, and +lane-route puts each
::  event's messages on a lane with nothing in flight. Only the sender ever sees
::  a wire, so the other ship, Glurff and older builds see no change at all.
::
::  Not one fixed wire per ship: one message that is never acknowledged (a
::  wedged flow, as on ~natlut) would then hold up every later one behind it. A
::  lane with a message in flight is not reused while another can be had, and a
::  lane that stays stuck while the same ship acknowledges our other lanes is
::  retired after +lane-stale. A retired lane costs one flow, as every request
::  did before. A ship that is simply offline acknowledges nothing, so nothing
::  is retired and the pool stays at +lane-cap.
::
::  lane: n messages in flight; since, its last progress (going busy, or an
::  ack); seen, the first time the ship acknowledged another lane while this one
::  waited.
+$  lane   [n=@ud since=@da seen=(unit @da)]
+$  pool   [next=@ud lanes=(map @ud lane)]
+$  pools  (map [?(%ask %ans) @p] pool)
+$  card  card:agent:gall
::  access-raw: the flat tuple +ot yields for a credential-bearing answer.
::  Named here because a multi-line $: cannot be written inline as the type
::  of a =/ binding.
+$  access-raw
  $:  grp=@t
      loc=@t
      tok=@t
      sfu=@t
      par=@t
      gn=@ud
      dl=@ud
      ax=@ud
      rn=@ud
      stun=(list @t)
      turn=(list @t)
      tu=@t
      tc=@t
  ==
::  +req-txt: plain decimal. (scot %ud) inserts dot separators, which would
::  make the id inconsistent between Hoon, Go and the browser.
++  req-txt
  |=  n=@ud
  ^-  @t
  (crip (skip (trip (scot %ud n)) |=(c=@tD =('.' c))))
::  bounded safe history
++  log-cap  128
++  add-log
  |=  [l=(list safe-row:nc) r=safe-row:nc]
  ^-  (list safe-row:nc)
  ::  Bind the cons to a LIST type first. +scag is a wet gate whose body is
  ::  `^+ b`, so handing it a literal [r l] would fix b to the non-empty
  ::  shape and scag's own ~ base case would then fail to nest.
  =/  full=(list safe-row:nc)  [r l]
  (scag log-cap full)
::  +err-of: map a warden error string onto a SAFE category. Anything
::  unrecognised becomes %malformed rather than being passed through, so an
::  upstream string can never reach a caller verbatim.
++  err-of
  |=  e=@t
  ^-  call-error:nc
  ?:  =(e 'no-such-room')                        %room-unavailable
  ?:  =(e 'room-ended')                          %room-ended
  ?:  =(e 'room-ending')                         %room-ended
  ?:  =(e 'room-provisioning')                   %room-unavailable
  ?:  =(e 'lease-expired')                       %expired
  ?:  =(e 'unauthorized')                        %unauthorized
  ?:  =(e 'service-unavailable')                 %service-unavailable
  ?:  =(e 'participant-quota')                   %participant-limit
  ?:  =(e 'room-quota')                          %quota
  ?:  =(e 'room-quota-host')                     %quota
  ?:  =(e 'room-quota-global')                   %quota
  ?:  =(e 'ticket-quota')                        %quota
  ?:  =(e 'ticket-quota-room')                   %quota
  ?:  =(e 'ticket-quota-host')                   %quota
  ?:  =(e 'command-cap')                         %quota
  ?:  =(e 'busy-host')                           %rate-limited
  ?:  =(e 'busy-global')                         %rate-limited
  ?:  =(e 'rate-limited-requests')               %rate-limited
  ?:  =(e 'rate-limited-rooms')                  %rate-limited
  ?:  =(e 'rate-limited-tickets')                %rate-limited
  ?:  =(e 'rate-limited-roster')                 %rate-limited
  ?:  =(e 'request-id-reused-with-different-body')  %conflict
  ?:  =(e 'request-retired')                     %conflict
  ?:  =(e 'in-progress')                         %conflict
  ?:  =(e 'mute-unstable')                       %service-unavailable
  %malformed
::  +quota-detail-of: recover WHICH limit err-of collapsed into %quota. Closed
::  vocabulary: an unrecognised string yields ~, never a passed-through value.
++  quota-detail-of
  |=  e=@t
  ^-  (unit quota-detail:nc)
  ?:  =(e 'room-quota')         `%room
  ?:  =(e 'room-quota-host')    `%room-host
  ?:  =(e 'room-quota-global')  `%room-global
  ?:  =(e 'ticket-quota')       `%ticket
  ?:  =(e 'ticket-quota-room')  `%ticket-room
  ?:  =(e 'ticket-quota-host')  `%ticket-host
  ?:  =(e 'command-cap')        `%command
  ~
::
::  +lane-cap: lanes a pool may hold. At the cap, a new message joins the lane
::  with the fewest in flight. +lane-stale: how long a lane may wait after the
::  ship has acknowledged another one before it is retired.
++  lane-cap    8
++  lane-stale  ~m10
::
::  +pool-pick: retire stuck lanes, then the lowest idle lane, else a new lane
::  while under the cap, else the least loaded one.
++  pool-pick
  |=  [p=pool now=@da]
  ^-  [@ud pool]
  =.  lanes.p
    %-  ~(rep by lanes.p)
    |=  [[s=@ud l=lane] acc=(map @ud lane)]
    ?:  ?&  (gth n.l 0)
            ?=(^ seen.l)
            (gte now (add u.seen.l lane-stale))
        ==
      acc
    (~(put by acc) s l)
  =/  idle=(list @ud)
    %+  sort
      %+  murn  ~(tap by lanes.p)
      |=([s=@ud l=lane] ?.(=(0 n.l) ~ `s))
    lth
  ?^  idle  [i.idle p]
  ?:  (lth ~(wyt by lanes.p) lane-cap)
    [next.p p(next +(next.p), lanes (~(put by lanes.p) next.p [0 now ~]))]
  =/  load=(list [s=@ud l=lane])
    %+  sort  ~(tap by lanes.p)
    |=  [a=[s=@ud l=lane] b=[s=@ud l=lane]]
    ?:  =(n.l.a n.l.b)  (lth s.a s.b)
    (lth n.l.a n.l.b)
  ?~  load
    [next.p p(next +(next.p), lanes (~(put by lanes.p) next.p [0 now ~]))]
  [s.i.load p]
::
::  +pool-add: one more message in flight on lane s
++  pool-add
  |=  [p=pool s=@ud now=@da]
  ^-  pool
  =/  l=lane  (~(gut by lanes.p) s [0 now ~])
  =/  nl=lane  ?:(=(0 n.l) [1 now ~] l(n +(n.l)))
  p(lanes (~(put by lanes.p) s nl))
::
::  +pool-ack: lane s heard back (an ack or a nack). It is evidence the ship
::  is reachable, so every other lane still waiting starts its stale clock.
::  An ack on a retired lane frees nothing but still counts as evidence.
++  pool-ack
  |=  [p=pool s=@ud now=@da]
  ^-  pool
  =.  lanes.p
    %-  ~(urn by lanes.p)
    |=  [k=@ud l=lane]
    ^-  lane
    ?:  =(k s)  l
    ?.  &((gth n.l 0) ?=(~ seen.l))  l
    l(seen `now)
  =/  l  (~(get by lanes.p) s)
  ?~  l  p
  p(lanes (~(put by lanes.p) s [?:(=(0 n.u.l) 0 (dec n.u.l)) now ~]))
::
::  +lane-route: give every /lane/<dir>/<ship> poke in one event's cards its
::  lane. All of one event's messages to one ship share a lane, so messages
::  that must arrive in order (a %call-fail-detail and its %call-fail) do.
::  Anything else passes through untouched.
++  lane-route
  |=  [cards=(list card) ps=pools now=@da]
  ^-  [(list card) pools]
  =|  out=(list card)
  =|  got=(map [?(%ask %ans) @p] @ud)
  |-  ^-  [(list card) pools]
  ?~  cards  [(flop out) ps]
  =/  c=card  i.cards
  ?.  ?=([%pass [%lane ?(%ask %ans) @ ~] *] c)
    $(cards t.cards, out [c out])
  =/  key=[?(%ask %ans) @p]  [i.t.p.c (slav %p i.t.t.p.c)]
  =/  pl=pool  (~(gut by ps) key *pool)
  =/  had=(unit @ud)  (~(get by got) key)
  =^  s=@ud  pl
    ?^  had  [u.had pl]
    (pool-pick pl now)
  %=  $
    cards  t.cards
    out    [[%pass (weld `path`p.c /(scot %ud s)) q.c] out]
    ps     (~(put by ps) key (pool-add pl s now))
    got    (~(put by got) key s)
  ==
--
%-  agent:dbug
=|  state-4
=*  state  -
^-  agent:gall
=<
|_  =bowl:gall
+*  this  .
    def   ~(. (default-agent this %.n) bowl)
    hc    ~(. +> bowl)
::
++  on-init
  ::  Production default: a newly installed ship uses the managed SFU path.
  ::  Push the mode immediately so %noltbook cannot remain on its bunted mesh
  ::  value until the next %noltbook-calls reload.
  :_  this(state [%4 default-broker:nc %managed default-gateway-base:nc '' ~ ~ ~ ~ ~ %.y ~ ~])
  ~[(mode-card:hc %.y)]
++  on-save  !>(state)
++  on-load
  |=  old-vase=vase
  ^-  (quip card _this)
  =/  old  !<(versioned-state old-vase)
  ?-  -.old
    ::  diagnostics are dropped, configuration and the gateway key are kept
    ::  %0 diagnostics are dropped; the pend shape also changed, so in-flight
    ::  requests are dropped with them. Configuration and the gateway key are
    ::  the only things worth carrying forward.
    %0  `this(state [%4 broker.old mode.old default-gateway-base:nc gateway-key.old ~ ~ ~ ~ ~ %.n ~ ~])
    %1  `this(state [%4 broker.old mode.old default-gateway-base:nc gateway-key.old ~ ~ log.old last-health.old ~ %.n ~ ~])
    ::  re-push the mode on every load: that is what stops %noltbook's
    ::  cached copy drifting after either agent restarts.
    %2  :_  this(state [%4 broker.old mode.old default-gateway-base:nc gateway-key.old outbox.old pending.old log.old last-health.old ~ sfu-gate.old ~ ~])
        ~[(mode-card:hc sfu-gate.old)]
    ::  %3 -> %4 adds the lane pools, empty. Requests still in flight on the old
    ::  per-request wires finish there; their acks need nothing (+on-agent).
    %3  :_  this(state [%4 broker.old mode.old gateway-base.old gateway-key.old outbox.old pending.old log.old last-health.old last-health-req.old sfu-gate.old last-config.old ~])
        ~[(mode-card:hc sfu-gate.old)]
    %4  :_  this(state old)
        ~[(mode-card:hc sfu-gate.old)]
  ==
::
++  on-poke
  |=  [=mark =vase]
  ^-  (quip card _this)
  ::  LANES: every return below passes through here, where its requests and
  ::  answers get their lanes (+lane-route)
  =;  res=(quip card _this)
    =/  lr  (lane-route -.res pools.state now.bowl)
    =/  nt=_this  +.res
    [-.lr nt(pools.state +.lr)]
  ?+    mark  (on-poke:def mark vase)
  ::
  ::  LOCAL actions only. The mark has no +json grab, so Eyre cannot
  ::  deliver one; this check additionally refuses another ship.
      %noltbook-calls-action
    ?>  =(src.bowl our.bowl)
    =/  act  !<(action:nc vase)
    ::  Only the access actions carry a correlation token; every other
    ::  action sends an empty one.
    =/  ctx=ctx:nc
      ?+  -.act  ''
        %access         context.act
        %renew-access   context.act
        %ensure-access  context.act
        %mute-access    context.act
        %unmute-access  context.act
      ==
    ?-    -.act
        %set-broker
      `this(broker.state who.act, mode.state mode.act)
    ::
        %configure
      =/  ep  (normalize-gateway:hc endpoint.act)
      ?~  ep
        `this(last-config.state `[req.act %.n %invalid-endpoint now.bowl])
      =/  key-ok=?
        ?~  key.act  %.y
        &(!=(0 (met 3 u.key.act)) (lte (met 3 u.key.act) 1.024))
      ?.  key-ok
        `this(last-config.state `[req.act %.n %invalid-key now.bowl])
      =/  new-key=@t  ?~(key.act gateway-key.state u.key.act)
      =/  new-mode=service-mode:nc  ?:(=(broker.act default-broker:nc) %managed %custom)
      =.  broker.state       broker.act
      =.  mode.state         new-mode
      =.  gateway-base.state  u.ep
      =.  gateway-key.state  new-key
      =.  last-config.state  `[req.act %.y %saved now.bowl]
      `this
    ::
        %set-sfu-gate
      ::  The browser reaches this only through %noltbook's same-ship action
      ::  boundary. The gate lives HERE and is pushed to %noltbook, which caches it.
      ::  %noltbook must never scry us synchronously, so the authoritative
      ::  direction is always calls -> noltbook.
      :_  this(sfu-gate.state on.act)
      ~[(mode-card:hc on.act)]
    ::
        %set-gateway-key
      ::  Broker-only secret. Stored, never emitted.
      `this(gateway-key.state key.act)
    ::
        %status
      ::  Asks the broker whether it is configured to serve. This needs no
      ::  warden operation and therefore consumes no quota.
      ::  The System UI permits only one test at a time. Retire any older
      ::  service-status row before recording this one, so an unreachable
      ::  broker can never grow durable outbox state through repeated tests.
      =.  outbox.state  (drop-status:hc outbox.state)
      =.  outbox.state
        %+  ~(put by outbox.state)  [broker.state req.act]
        [now.bowl %service-status %$ ~ ~ ctx]
      :_  this
      ~[(ask:hc req.act %service-status %$ ~ 0 ~ ctx)]
    ::
        %ensure
      ?.  sfu-gate.state  `this
      =.  outbox.state
        %+  ~(put by outbox.state)  [broker.state req.act]
        [now.bowl %ensure-room room.act ~ ~ ctx]
      :_  this
      ~[(ask:hc req.act %ensure-room room.act ~ ttl.act ~ ctx)]
    ::
        %ensure-access
      ?.  sfu-gate.state  `this
      ::  Store the eventual participant hand-off with the room request.
      ::  %call-room below starts access only after ensure succeeds.
      =.  outbox.state
        %+  ~(put by outbox.state)  [broker.state req.act]
        [now.bowl %ensure-room room.act `who.act `return.act ctx]
      :_  this
      ~[(ask:hc req.act %ensure-room room.act ~ ttl.act ~ ctx)]
    ::
        %renew
      ?.  sfu-gate.state  `this
      =.  outbox.state
        %+  ~(put by outbox.state)  [broker.state req.act]
        [now.bowl %renew-room room.act ~ ~ ctx]
      :_  this
      ~[(ask:hc req.act %renew-room room.act ~ ttl.act ~ ctx)]
    ::
        %room-status
      ?.  sfu-gate.state  `this
      =.  outbox.state
        %+  ~(put by outbox.state)  [broker.state req.act]
        [now.bowl %room-status room.act ~ ~ ctx]
      :_  this
      ~[(ask:hc req.act %room-status room.act ~ 0 ~ ctx)]
    ::
        %evict
      ?.  sfu-gate.state  `this
      =.  outbox.state
        %+  ~(put by outbox.state)  [broker.state req.act]
        [now.bowl %evict-participant room.act `who.act ~ ctx]
      :_  this
      ~[(ask:hc req.act %evict-participant room.act `who.act 0 ~ ctx)]
    ::
        %mute-access
      ?.  sfu-gate.state  `this
      ::  The return agent rides with the room request, but only the access that
      ::  follows a SUCCESSFUL change is ever handed to it (%call-room below).
      =.  outbox.state
        %+  ~(put by outbox.state)  [broker.state req.act]
        [now.bowl %mute-participant room.act `who.act `return.act ctx]
      :_  this
      ~[(ask:hc req.act %mute-participant room.act `who.act 0 ~ ctx)]
    ::
        %unmute-access
      ?.  sfu-gate.state  `this
      =.  outbox.state
        %+  ~(put by outbox.state)  [broker.state req.act]
        [now.bowl %unmute-participant room.act `who.act `return.act ctx]
      :_  this
      ~[(ask:hc req.act %unmute-participant room.act `who.act 0 ~ ctx)]
    ::
        %end
      ?.  sfu-gate.state  `this
      =.  outbox.state
        %+  ~(put by outbox.state)  [broker.state req.act]
        [now.bowl %end-room room.act ~ ~ ctx]
      :_  this
      ~[(ask:hc req.act %end-room room.act ~ 0 ~ ctx)]
    ::
        %access
      ?.  sfu-gate.state  `this
      =.  outbox.state
        %+  ~(put by outbox.state)  [broker.state req.act]
        [now.bowl %issue-access room.act `who.act `return.act ctx]
      :_  this
      ~[(ask:hc req.act %issue-access room.act `who.act 0 `return.act ctx)]
    ::
        %renew-access
      ?.  sfu-gate.state  `this
      =.  outbox.state
        %+  ~(put by outbox.state)  [broker.state req.act]
        [now.bowl %renew-access room.act `who.act `return.act ctx]
      :_  this
      ~[(ask:hc req.act %renew-access room.act `who.act 0 `return.act ctx)]
    ==
  ::
      ::  DEV SINK for the typed hand-off. Accepts a completed grant from
      ::  our OWN calls agent and records only THAT it arrived -- the
      ::  participant and the expiry, never the join token and never the
      ::  TURN credential. This is how the credential path is verified
      ::  end to end without any secret becoming observable.
      %noltbook-calls-access
    ?>  =(src.bowl our.bowl)
    =/  r  !<(call-result:nc vase)
    =.  log.state
      %+  add-log  log.state
      ?-    -.r
          %granted
        ::  broker slot carries OUR ship (we granted locally); the
        ::  authority and participant are recorded explicitly.
        [0 our.bowl `our.bowl `participant.access.r %granted %.y ~ expires.access.r]
      ::
          %failed
        [0 our.bowl `our.bowl who.r %failed %.n `err.r now.bowl]
      ==
    `this
  ::
      %noltbook-calls-remote
    =/  rem  !<(remote:nc vase)
    ?-    -.rem
    ::
    ::  ===== BROKER SIDE =====
    ::  src.bowl is read here and nowhere else. It is the ONLY subject.
        %call-request
      =/  who=@p  src.bowl
      ::  in-flight duplicate: never start a second gateway request
      ?:  (~(has by pending.state) [who req.rem])
        `this
      ?:  =('' gateway-key.state)
        :_  this
        ~[(fail-to:hc who req.rem %service-unavailable)]
      ::  %service-status PROBES the whole chain. It used to answer from a
      ::  local flag, which reported "configured" and proved nothing. It now
      ::  performs a real readiness request through the gateway, which in
      ::  turn contacts the warden and Galene, and consumes no warden quota.
      ?:  =(%service-status op.rem)
        =.  pending.state
          %+  ~(put by pending.state)  [who req.rem]
          [now.bowl %service-status %$ ~ ~ context.rem]
        :_  this
        ~[(ready-card:hc who req.rem)]
      =.  pending.state
        %+  ~(put by pending.state)  [who req.rem]
        [now.bowl op.rem room.rem who.rem ~ context.rem]
      :_  this
      ~[(gw-card:hc who req.rem op.rem room.rem who.rem ttl.rem)]
    ::
    ::  ===== CLIENT SIDE =====
    ::  Credential-bearing. Recorded in the safe log WITHOUT the credential,
    ::  then handed to exactly one local agent.
        %call-ok
      ::  Only our configured broker may answer us. Without this any ship
      ::  could poke a forged grant carrying attacker-chosen URLs.
      ?.  =(src.bowl broker.state)  `this
      =/  key  [src.bowl req.rem]
      =/  pd   (~(get by outbox.state) key)
      =.  outbox.state  (~(del by outbox.state) key)
      ::  the log records the OUTCOME only -- never the grant
      =.  log.state
        %+  add-log  log.state
        [req.rem src.bowl ~ ~ %access %.y ~ now.bowl]
      ?~  pd  `this
      ?~  return.u.pd  `this
      :_  this
      ~[(hand-off:hc u.return.u.pd [%granted context.rem access.rem])]
    ::
        %call-health
      ?.  =(src.bowl broker.state)  `this
      =.  outbox.state  (~(del by outbox.state) [src.bowl req.rem])
      =.  last-health.state  `health.rem
      =.  last-health-req.state  `req.rem
      =.  log.state
        %+  add-log  log.state
        [req.rem src.bowl ~ ~ %health ok.health.rem ~ now.bowl]
      `this
    ::
        %call-room
      ?.  =(src.bowl broker.state)  `this
      =/  key  [src.bowl req.rem]
      =/  pd   (~(get by outbox.state) key)
      =.  outbox.state  (~(del by outbox.state) key)
      =.  log.state
        %+  add-log  log.state
        [req.rem src.bowl ~ ~ %room %.y ~ now.bowl]
      ::  A successful room operation says nothing about Galene or the
      ::  database, so it must NOT be recorded as service health. Health is
      ::  set only by the real probe in %call-health.
      ::  A compound startup now advances to access. Derive its request id
      ::  from the stable ensure id, so duplicate room replies cannot mint a
      ::  second credential and an application retry remains idempotent.
      ?~  pd  `this
      ::  A mute or unmute has landed and revoked what the participant held: now
      ::  issue access that matches it. Derived from the change's own id, so a
      ::  duplicate room reply cannot mint twice.
      ?:  ?=(?(%mute-participant %unmute-participant) op.u.pd)
        ?~  who.u.pd     `this
        ?~  return.u.pd  `this
        =/  next=@ud  `@ud`(sham [req.rem %renew-access u.who.u.pd])
        =.  outbox.state
          %+  ~(put by outbox.state)  [src.bowl next]
          [now.bowl %renew-access room.u.pd who.u.pd return.u.pd context.u.pd]
        :_  this
        ~[(ask:hc next %renew-access room.u.pd who.u.pd 0 return.u.pd context.u.pd)]
      ?.  =(%ensure-room op.u.pd)  `this
      ?~  who.u.pd     `this
      ?~  return.u.pd  `this
      =/  next=@ud  `@ud`(sham [req.rem %access u.who.u.pd])
      =.  outbox.state
        %+  ~(put by outbox.state)  [src.bowl next]
        [now.bowl %issue-access room.u.pd who.u.pd return.u.pd context.u.pd]
      :_  this
      ~[(ask:hc next %issue-access room.u.pd who.u.pd 0 return.u.pd context.u.pd)]
    ::
        %call-fail
      ?.  =(src.bowl broker.state)  `this
      =/  key  [src.bowl req.rem]
      ::  the pending record is READ before it is deleted: it holds the
      ::  return agent and the correlation token, which are the only way to
      ::  tell the requester its request is over.
      =/  pd   (~(get by outbox.state) key)
      =.  outbox.state  (~(del by outbox.state) key)
      =.  log.state
        %+  add-log  log.state
        [req.rem src.bowl ~ ~ %fail %.n `err.rem now.bowl]
      =/  was-health=?  ?~(pd %.n =(%service-status op.u.pd))
      =?  last-health.state  was-health
        `(dead-health:hc %gateway-unconfigured)
      =?  last-health-req.state  was-health
        `req.rem
      ?~  pd  `this
      ?~  return.u.pd  `this
      ::  a failed mute or unmute is not an access failure: the participant's call
      ::  must not fail because the server change did
      ?:  ?=(?(%mute-participant %unmute-participant) op.u.pd)  `this
      :_  this
      ~[(hand-off:hc u.return.u.pd [%failed context.u.pd who.u.pd err.rem])]
    ::
        %call-fail-detail
      ::  the diagnostic subtype for the %call-fail right behind it on this wire.
      ::  READ-ONLY: the pending record stays for that %call-fail to consume.
      ::  Given on /diagnostics to local subscribers only (on-watch requires
      ::  src.bowl == our.bowl); nothing is poked, so a return agent that never
      ::  subscribes -- including one decoding its own copy of these molds --
      ::  sees no change at all.
      ?.  =(src.bowl broker.state)  `this
      =/  pd  (~(get by outbox.state) [src.bowl req.rem])
      ?~  pd  `this
      :_  this
      :~  :*  %give  %fact  ~[/diagnostics]  %noltbook-calls-diagnostic
              !>(`call-diagnostic:nc`[%quota context.u.pd who.u.pd op.u.pd detail.rem])
      ==  ==
    ==
  ==
::
++  on-arvo
  |=  [=wire =sign-arvo]
  ^-  (quip card _this)
  ::  LANES: as in +on-poke, every answer below gets its lane here
  =;  res=(quip card _this)
    =/  lr  (lane-route -.res pools.state now.bowl)
    =/  nt=_this  +.res
    [-.lr nt(pools.state +.lr)]
  ::  readiness probe leg
  ?:  ?=([%gwr @ @ ~] wire)
    ?.  ?=([%iris %http-response *] sign-arvo)  `this
    =/  who=@p   (slav %p i.t.wire)
    =/  req=@ud  (slav %ud i.t.t.wire)
    ?.  (~(has by pending.state) [who req])  `this
    =.  pending.state  (~(del by pending.state) [who req])
    =/  res  client-response.sign-arvo
    ?.  ?=(%finished -.res)
      :_  this
      ~[(health-to:hc who req (dead-health:hc %gateway-unreachable))]
    =/  code=@ud  status-code.response-header.res
    =/  ff  full-file.res
    ?~  ff
      :_  this
      ~[(health-to:hc who req (dead-health:hc %gateway-empty))]
    ?:  =(401 code)
      :_  this
      ~[(health-to:hc who req (dead-health:hc %gateway-auth))]
    =/  jon  (de:json:html q.data.u.ff)
    ?~  jon
      :_  this
      ~[(health-to:hc who req (dead-health:hc %gateway-malformed))]
    =/  h  (health-of:hc u.jon)
    ?~  h
      :_  this
      ~[(health-to:hc who req (dead-health:hc %gateway-malformed))]
    :_  this
    ~[(health-to:hc who req u.h)]
  ?.  ?=([%gw @ @ ~] wire)  (on-arvo:def wire sign-arvo)
  ?.  ?=([%iris %http-response *] sign-arvo)  `this
  ::  identity comes from the WIRE, which we authored from src.bowl.
  =/  who=@p   (slav %p i.t.wire)
  =/  req=@ud  (slav %ud i.t.t.wire)
  ?.  (~(has by pending.state) [who req])  `this
  =/  pd  (~(got by pending.state) [who req])
  =.  pending.state  (~(del by pending.state) [who req])
  =/  res  client-response.sign-arvo
  ?.  ?=(%finished -.res)
    :_  this
    ~[(fail-to:hc who req %service-unavailable)]
  =/  code=@ud  status-code.response-header.res
  ?.  =(200 code)
    :_  this
    ~[(fail-to:hc who req %service-unavailable)]
  =/  ff  full-file.res
  ?~  ff
    :_  this
    ~[(fail-to:hc who req %malformed)]
  =/  jon  (de:json:html q.data.u.ff)
  ?~  jon
    :_  this
    ~[(fail-to:hc who req %malformed)]
  ::  Envelope first: every answer must be about the request we sent, for
  ::  the host we sent it for. A broken or hostile gateway cannot otherwise
  ::  manufacture an answer.
  =/  env
    %.  u.jon
    =,  dejs-soft:format
    (ot ~[['ok' bo] ['req' so] ['subject' so]])
  ?~  env
    :_  this
    ~[(fail-to:hc who req %malformed)]
  =/  ev=[ok=? rq=@t sub=@t]  u.env
  ?.  ?&(=(rq.ev (req-txt req)) =(sub.ev (scot %p who)))
    :_  this
    ~[(fail-to:hc who req %malformed)]
  ?.  ok.ev
    ::  a definitive negative: map to a SAFE category, never pass the
    ::  upstream string through.
    =/  ez
      %.  u.jon
      =,  dejs-soft:format
      (ot ~[['error' so]])
    =/  cat=call-error:nc  ?~(ez %malformed (err-of `@t`u.ez))
    ::  For %quota, also send WHICH limit, from a closed vocabulary. It goes
    ::  FIRST: both leave in this one event, so +lane-route puts them on one lane,
    ::  Ames delivers the two in order, and the requester still holds its pending
    ::  record when the detail arrives. Every other failure is unchanged.
    =/  qd=(unit quota-detail:nc)  ?~(ez ~ (quota-detail-of `@t`u.ez))
    :_  this
    ?~  qd  ~[(fail-to:hc who req cat)]
    ~[(answer:hc who req [%call-fail-detail req u.qd]) (fail-to:hc who req cat)]
  ::  success. Room-level operations carry no credential.
  ?.  ?|(=(op.pd %issue-access) =(op.pd %renew-access))
    =/  rr  (room-of:hc u.jon room.pd)
    ?~  rr
      :_  this
      ~[(fail-to:hc who req %malformed)]
    :_  this
    ~[(room-to:hc who req u.rr)]
  ::  credential-bearing success: parse into the typed access grant.
  =/  ac  (access-of:hc u.jon room.pd)
  ?~  ac
    :_  this
    ~[(fail-to:hc who req %malformed)]
  :_  this
  ~[(ok-to:hc who req u.ac context.pd)]
::
++  on-agent
  |=  [=wire =sign:agent:gall]
  ^-  (quip card _this)
  ?.  ?=(%poke-ack -.sign)  (on-agent:def wire sign)
  ::  a nacked poke is a bounded failure: no retry, no storm. Ack or nack, it
  ::  frees its lane (+pool-ack). An ack on an old per-request wire (/ask/<req>,
  ::  /ans/~ship/<req>, sent before %4) needs nothing.
  ?.  ?=([%lane ?(%ask %ans) @ @ ~] wire)  `this
  =/  key=[?(%ask %ans) @p]  [i.t.wire (slav %p i.t.t.wire)]
  =/  pl  (~(get by pools.state) key)
  ?~  pl  `this
  =/  np=pool  (pool-ack u.pl (slav %ud i.t.t.t.wire) now.bowl)
  `this(pools.state (~(put by pools.state) key np))
::
++  on-watch  |=(=path ?>(=(src.bowl our.bowl) `this))
::
++  on-peek
  |=  =path
  ^-  (unit (unit cage))
  ?+  path  ~
    ::  Non-secret configuration only.
    [%x %config ~]
      ``noltbook-calls-config+!>([broker.state mode.state gateway-base.state !=('' gateway-key.state) sfu-gate.state last-config.state])
    ::  Outcomes only. NEVER a token, a TURN credential, or a gateway key.
    [%x %log ~]      ``noun+!>(log.state)
    [%x %health ~]
      ``noltbook-calls-health+!>([last-health-req.state last-health.state])
    ::  reports only WHETHER a gateway key is configured, never its value
    [%x %broker ~]   ``noun+!>(!=('' gateway-key.state))
    ::  the backend SFU gate, read synchronously by %noltbook
    [%x %gate ~]     ``noun+!>(sfu-gate.state)
    [%x %outbox ~]   ``noun+!>(~(tap by outbox.state))
    [%x %pending ~]  ``noun+!>(~(tap by pending.state))
  ==
++  on-leave  |=(path `this)
++  on-fail   on-fail:def
--
::
::  helper core: cards and parsing only.
|_  =bowl:gall
::
::  +ask: send one request to the configured broker. When this ship IS the
::  broker the poke is to ourselves, which Gall delivers normally and which
::  still arrives with src.bowl == our.bowl.
::
::  +ask and +answer leave the lane number off the wire: +lane-route adds it as
::  the card leaves +on-poke or +on-arvo. A card that ever skipped that would
::  still work, on one fixed wire per ship.
++  ask
  |=  [req=@ud op=@tas room=@tas who=(unit @p) ttl=@ud return=(unit @tas) context=ctx:nc]
  ^-  card
  =/  rem=remote:nc  [%call-request req op room who ttl context]
  :*  %pass  /lane/ask/(scot %p broker.state)
      %agent  [broker.state %noltbook-calls]
      %poke  %noltbook-calls-remote  !>(rem)
  ==
::
++  answer
  |=  [who=@p req=@ud rem=remote:nc]
  ^-  card
  :*  %pass  /lane/ans/(scot %p who)
      %agent  [who %noltbook-calls]
      %poke  %noltbook-calls-remote  !>(rem)
  ==
::
::  +mode-card: tell %noltbook which transport NEW calls should use.
::  Carries a mode, never the gate's own state, and never a credential.
++  mode-card
  |=  on=?
  ^-  card
  :*  %pass  /sfu-mode/(scot %da now.bowl)
      %agent  [our.bowl %noltbook]
      %poke  %noltbook-sfu-mode
      !>(`call-transport:noltbook`?:(on %sfu %mesh))
  ==
::
++  health-to  |=([who=@p req=@ud h=health:nc] (answer who req [%call-health req h]))
::  Keep at most one client-side service health probe in flight. Access and
::  lifecycle operations are deliberately untouched.
++  drop-status
  |=  box=(map [@p @ud] pend)
  ^-  (map [@p @ud] pend)
  %-  ~(rep by box)
  |=  [[key=[@p @ud] val=pend] acc=(map [@p @ud] pend)]
  ?:  =(%service-status op.val)  acc
  (~(put by acc) key val)
::  Broker-local base URL validation. The gateway key is attached to every
::  request, so the endpoint is deliberately restricted to loopback. A page
::  compromise therefore cannot redirect the secret to an external host.
::  One trailing slash is normalized; the port remains operator-configurable.
++  normalize-gateway
  |=  raw=@t
  ^-  (unit @t)
  =/  txt=tape  (trip raw)
  =/  len=@ud  (lent txt)
  ?:  ?|(=(0 len) (gth len 128))  ~
  =/  norm=tape
    ?:  =('/' (snag (dec len) txt))
      (scag (dec len) txt)
    txt
  =/  pre-len=(unit @ud)
    ?:  =("http://127.0.0.1:" (scag 17 norm))  `17
    ?:  =("http://localhost:" (scag 17 norm))  `17
    ?:  =("https://127.0.0.1:" (scag 18 norm))  `18
    ?:  =("https://localhost:" (scag 18 norm))  `18
    ~
  ?~  pre-len  ~
  =/  port-txt=tape  (slag u.pre-len norm)
  ?:  ?|(=(0 (lent port-txt)) (gth (lent port-txt) 5))  ~
  =/  port  (rush (crip port-txt) dim:ag)
  ?~  port  ~
  ?:  ?|(=(0 u.port) (gth u.port 65.535))  ~
  `(crip norm)
::
++  gateway-url
  |=  tail=tape
  ^-  @t
  (crip (weld (trip gateway-base.state) tail))
::  +dead-health: everything below the failing stage is reported false rather
::  than unknown, and the stage names where it stopped.
++  dead-health
  |=  stage=@tas
  ^-  health:nc
  [%.n %.y %.n %.n %.n %.n %.n %unknown stage now.bowl]
::  +health-of: parse the gateway's readiness answer. Non-secret throughout.
++  health-of
  |=  jon=json
  ^-  (unit health:nc)
  =/  r
    %.  jon
    =,  dejs-soft:format
    %-  ot
    :~  ['ok' bo]
        ['gateway_authenticated' bo]
        ['warden_reachable' bo]
        ['warden_authenticated' bo]
        ['warden_db_ready' bo]
        ['galene_reachable' bo]
    ==
  ?~  r  ~
  =/  g=[ok=? ga=? wr=? wa=? db=? gl=?]  u.r
  :-  ~
  :*  ok.g  %.y  ga.g  wr.g  wa.g  db.g  gl.g  %unknown
      ?:(ok.g %healthy %degraded)  now.bowl
  ==
::
++  fail-to  |=([who=@p req=@ud e=call-error:nc] (answer who req [%call-fail req e]))
++  ok-to    |=([who=@p req=@ud a=access:nc c=ctx:nc] (answer who req [%call-ok req a c]))
++  room-to  |=([who=@p req=@ud r=room-result:nc] (answer who req [%call-room req r]))
::
::  +hand-off: give ONE typed outcome -- grant or failure -- to ONE local
::  agent. Never to another ship, never to Eyre.
++  hand-off
  |=  [agent=@tas r=call-result:nc]
  ^-  card
  :*  %pass  /access/(scot %da now.bowl)
      %agent  [our.bowl agent]
      %poke  %noltbook-calls-access  !>(r)
  ==
::
::  +ready-card: probe the gateway's own readiness. BROKER ONLY. GET, no
::  body, and the answer contains no credential of any kind.
++  ready-card
  |=  [who=@p req=@ud]
  ^-  card
  =/  hdrs=header-list:http
    :~  ['X-Argus-Key' gateway-key.state]
    ==
  =/  hreq=request:http
    [%'GET' (gateway-url "/readyz") hdrs ~]
  :*  %pass  /gwr/(scot %p who)/(scot %ud req)
      %arvo  %i  %request  hreq  *outbound-config:iris
  ==
::
::  +gw-card: the loopback gateway request. BROKER ONLY.
::
::  `subject` is the authenticated ship and is inserted HERE, never taken
::  from the payload. The URL is built only from the validated loopback base
::  stored by this broker.
++  gw-card
  |=  [who=@p req=@ud op=@tas room=@tas participant=(unit @p) ttl=@ud]
  ^-  card
  =/  base=(list [@t json])
    :~  ['req' [%s (req-txt req)]]
        ['op' [%s op]]
        ['room' [%s room]]
        ['subject' [%s (scot %p who)]]
    ==
  =.  base
    ?:  =(0 ttl)  base
    (snoc base [`@t`'ttl' (numb:enjs:format ttl)])
  =/  jon=json
    %-  pairs:enjs:format
    ?~  participant  base
    (snoc base [`@t`'participant' `json`[%s (scot %p u.participant)]])
  =/  body=@t  (en:json:html jon)
  =/  hdrs=header-list:http
    :~  ['X-Argus-Key' gateway-key.state]
        ['Content-Type' 'application/json']
    ==
  =/  hreq=request:http
    [%'POST' (gateway-url "/command") hdrs `(as-octs:mimes:html body)]
  :*  %pass  /gw/(scot %p who)/(scot %ud req)
      %arvo  %i  %request  hreq  *outbound-config:iris
  ==
::
::  +room-of: parse a safe room-level answer. Every room-level warden
::  answer carries the same fields, so this parse is total.
++  room-of
  |=  [jon=json room=@tas]
  ^-  (unit room-result:nc)
  =/  r
    %.  jon
    =,  dejs-soft:format
    (ot ~[['group' so] ['state' so] ['gen' ni] ['deadline' ni] ['clients' ni]])
  ?~  r  ~
  ::  +ot yields an UNFACED tuple; bind faces explicitly before use.
  =/  g=[grp=@t st=@t gn=@ud dl=@ud cl=@ud]  u.r
  `[[room gn.g (from-unix dl.g)] grp.g `@tas`st.g cl.g]
::
::  +access-of: parse a credential-bearing answer into the typed grant.
::  Every field is required; a missing or malformed one yields ~ and the
::  caller reports %malformed. No partial grant is ever produced.
++  access-of
  |=  [jon=json room=@tas]
  ^-  (unit access:nc)
  =/  r
    %.  jon
    =,  dejs-soft:format
    %-  ot
    :~  ['group' so]
        ['location' so]
        ['token' so]
        ['sfu' so]
        ['participant' so]
        ['gen' ni]
        ['deadline' ni]
        ['access_expires' ni]
        ['renew_after' ni]
        ['stun_urls' (ar so)]
        ['turn_urls' (ar so)]
        ['turn_username' so]
        ['turn_credential' so]
    ==
  ?~  r  ~
  ::  +ot yields an UNFACED tuple; bind the named mold before use.
  =/  a=access-raw  u.r
  =/  ices=(list ice-server:nc)
    :~  [stun.a ~ ~]
        [turn.a `tu.a `tc.a]
    ==
  :-  ~
  :*  [room gn.a (from-unix dl.a)]
      grp.a
      sfu.a
      loc.a
      tok.a
      (slav %p par.a)
      ices
      (from-unix ax.a)
      (from-unix rn.a)
  ==
::
::  +from-unix: seconds since the epoch to @da.
++  from-unix
  |=  s=@ud
  ^-  @da
  (add ~1970.1.1 (mul s ~s1))
--
