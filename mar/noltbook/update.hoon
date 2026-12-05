/-  noltbook
=,  enjs:format
|_  upd=update:noltbook
++  grab
  |%
  ++  noun  update:noltbook
  --
++  grow
  |%
  ++  noun  upd
  ++  json
    ^-  ^json
    |^
    ?-  -.upd
        %api-result
      =/  r  api-result.upd
      %+  frond  'api-result'
      %-  pairs
      :~  ['requestId' (numb request-id.r)]
          ['ok' b+ok.r]
          ['code' s+(crip (trip (scot %tas code.r)))]
          ['message' s+message.r]
          ['noteId' ?~(note-id.r ~ s+(crip (trip u.note-id.r)))]
          ['msgId' ?~(msg-id.r ~ s+(scot %da u.msg-id.r))]
          ['eid' ?~(eid.r ~ s+(scot %uv u.eid.r))]
          ['artifactId' ?~(artifact-id.r ~ s+(crip (trip u.artifact-id.r)))]
          ['callId' ?~(call-id.r ~ s+(crip (trip u.call-id.r)))]
      ==
    ::
        %note-list
      (frond 'note-list' a+(turn notes.upd |=(n=note:noltbook (note-json-local n (~(has in import-only-dms.upd) id.n)))))
    ::
        %note-created
      (frond 'note-created' (note-to-json note.upd))
    ::
        %import-dm-note-created
      (frond 'note-created' (note-json-local note.upd %.y))
    ::
        %note-renamed
      %+  frond  'note-renamed'
      %-  pairs
      :~  ['id' s+(crip (trip id.upd))]
          ['name' s+name.upd]
      ==
    ::
        %note-deleted
      (frond 'note-deleted' (frond 'id' s+(crip (trip id.upd))))
    ::
        %note-meta-updated
      %+  frond  'note-meta-updated'
      %-  pairs
      :~  ['id' s+(crip (trip id.upd))]
          ['visibility' s+(crip (trip (scot %tas visibility.upd)))]
          ['iconUrl' ?~(icon-url.upd ~ s+u.icon-url.upd)]
          ['writable' b+writable.upd]
      ==
    ::
        %note-type-updated
      %+  frond  'note-type-updated'
      %-  pairs
      :~  ['id' s+(crip (trip id.upd))]
          ['type' s+(crip (trip (scot %tas type.upd)))]
      ==
    ::
    ::  ===== document notes =====
        %document-updated
      %+  frond  'document-updated'
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.upd))]
          ['body' s+body.doc.upd]
          ['revision' (numb revision.doc.upd)]
          ['updatedBy' s+(scot %p updated-by.doc.upd)]
          ['updatedAt' s+(scot %da updated-at.doc.upd)]
          ['versions' (numb versions.stats.upd)]
          ['bytes' (numb bytes.stats.upd)]
      ==
    ::
        %document-save-result
      %+  frond  'document-save-result'
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.upd))]
          ['requestId' ?~(request-id.upd ~ (numb u.request-id.upd))]
          ['result' s+(crip (trip (scot %tas -.res.upd)))]
          :-  'revision'
          ?-  -.res.upd
            %saved      (numb revision.res.upd)
            %no-change  (numb revision.res.upd)
            %conflict   (numb current.res.upd)
            %too-large  ~
            %denied     ~
            %no-such-note  ~
          ==
          :-  'limit'
          ?:(?=(%too-large -.res.upd) (numb limit.res.upd) ~)
      ==
    ::
        %document-peek
      %+  frond  'document-peek'
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.upd))]
          ['ok' b+ok.upd]
          ['body' s+body.upd]
          ['revision' (numb revision.upd)]
          ['name' s+name.upd]
      ==
    ::
        %document-history
      %+  frond  'document-history'
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.upd))]
          ['versions' (numb versions.stats.upd)]
          ['bytes' (numb bytes.stats.upd)]
          :-  'entries'
          :-  %a
          %+  turn  versions.upd
          |=  v=document-version:noltbook
          %-  pairs
          :~  ['revision' (numb revision.v)]
              ['body' s+body.v]
              ['savedBy' s+(scot %p saved-by.v)]
              ['savedAt' s+(scot %da saved-at.v)]
          ==
      ==
    ::
        %note-host-status
      %+  frond  'note-host-status'
      %-  pairs
      :~  ['id' s+(crip (trip id.upd))]
          ['status' ?~(status.upd ~ s+(crip (trip (scot %tas u.status.upd))))]
      ==
    ::
        %note-state-refreshed
      %+  frond  'note-state-refreshed'
      %-  pairs
      :~  ['rootId' s+(crip (trip root-id.upd))]
          ['notes' a+(turn notes.upd note-to-json)]
          :-  'revs'
          a+(turn revs.upd |=([i=@ta r=@ud] (pairs ~[['id' s+(crip (trip i))] ['rev' (numb r)]])))
      ==
    ::
        %note-lineage-set
      %+  frond  'note-lineage-set'
      %-  pairs
      :~  ['id' s+(crip (trip id.upd))]
          ['forkOrigin' s+(scot %uv fork-origin.upd)]
          ['forkVersion' (numb fork-version.upd)]
          :-  'forkOf'
          ?~  fork-of.upd  ~
          (pairs ~[['host' s+(scot %p host.u.fork-of.upd)] ['nid' s+(crip (trip nid.u.fork-of.upd))]])
          :-  'parentVersion'
          ?~  parent-version.upd  ~
          (numb u.parent-version.upd)
      ==
    ::
        %fork-invite-received
      %+  frond  'fork-invite-received'
      %-  pairs
      :~  ['rootId' s+(crip (trip root-id.upd))]
          ['sourceName' s+source-name.upd]
          ['sourceVersion' (numb source-version.upd)]
          ['forker' s+(scot %p forker.upd)]
      ==
    ::
        %fork-invite-cleared
      (frond 'fork-invite-cleared' (frond 'rootId' s+(crip (trip root-id.upd))))
    ::
        %fork-invite-accepted
      (frond 'fork-invite-accepted' (frond 'rootId' s+(crip (trip root-id.upd))))
    ::
        %headline-updated
      %+  frond  'headline-updated'
      %-  pairs
      :~  ['id' s+(crip (trip id.upd))]
          ['headline' ?~(headline.upd ~ s+u.headline.upd)]
      ==
    ::
        %message-list
      %+  frond  'message-list'
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.upd))]
          ['messages' a+(turn messages.upd |=(m=message:noltbook (msg-list-context m imports.upd)))]
          ['artifacts' a+(turn artifacts.upd art-to-json)]
      ==
    ::
        %new-message
      (frond 'new-message' (msg-json-context msg.upd import.upd))
    ::
    ::  LOCAL FACTS ONLY. msgId is the RAW @da as a string: the millisecond form used
    ::  for display ids is lossy, and a retry must reproduce the id EXACTLY or it will
    ::  miss the host's [author msg-id] dedupe and store a second message.
        %send-pending
      %+  frond  'send-pending'
      %-  pairs
      :~  ['clientId' s+client-id.upd]
          ['msgId' s+(scot %da id.msg.upd)]
          ['message' (msg-to-json msg.upd)]
      ==
    ::
        %send-rejected
      %+  frond  'send-rejected'
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.upd))]
          ['msgId' s+(scot %da msg-id.upd)]
      ==
    ::
    ::  LOCAL FACT ONLY. msgId is the raw @da, the same form as msgIdRaw.
        %dm-delivery
      %+  frond  'dm-delivery'
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.upd))]
          ['msgId' s+(scot %da msg-id.upd)]
          ['ok' b+ok.upd]
      ==
    ::
        %message-edited
      %+  frond  'message-edited'
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.upd))]
          ['message' (msg-to-json msg.upd)]
      ==
    ::
        %message-deleted
      %+  frond  'message-deleted'
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.upd))]
          ['msgId' (numb (da-to-ms msg-id.upd))]
          ['eid' ?~(eid.upd ~ s+(scot %uv u.eid.upd))]
      ==
    ::
        %artifact-created
      (frond 'artifact-created' (art-to-json artifact.upd))
    ::
        %artifact-updated
      (frond 'artifact-updated' (art-to-json artifact.upd))
    ::
        %artifact-deleted
      (frond 'artifact-deleted' (frond 'id' s+(crip (trip id.upd))))
    ::
        %mesh-entry-deleted
      %+  frond  'mesh-entry-deleted'
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.upd))]
          ['eid' ?~(eid.upd ~ s+(scot %uv u.eid.upd))]
          ['aid' ?~(aid.upd ~ s+(crip (trip u.aid.upd)))]
          ['msgId' ?~(msg-id.upd ~ (numb (da-to-ms u.msg-id.upd)))]
      ==
    ::
        %dm-ref-list
      %+  frond  'dm-ref-list'
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.upd))]
          ['refs' a+(turn refs.upd dm-ref-to-json)]
      ==
    ::
        %dm-ref-upserted
      (frond 'dm-ref-upserted' (dm-ref-to-json ref.upd))
    ::
        %dm-ref-deleted
      %+  frond  'dm-ref-deleted'
      %-  pairs
      :~  ['eid' s+(scot %uv eid.upd)]
          ['aid' s+(crip (trip aid.upd))]
          ['noteId' s+(crip (trip note-id.upd))]
      ==
    ::
        %profile-list
      %+  frond  'profile-list'
      a+(turn profiles.upd |=([s=@p p=profile:noltbook] (pairs ~[['ship' s+(scot %p s)] ['profile' (prof-to-json p)]])))
    ::
        %profile-updated
      %+  frond  'profile-updated'
      %-  pairs
      :~  ['ship' s+(scot %p ship.upd)]
          ['profile' (prof-to-json profile.upd)]
      ==
    ::
        %wallet-update
      (frond 'wallet-update' a+(turn transactions.upd tx-to-json))
    ::
        %sponsor-chain
      (frond 'sponsor-chain' a+(turn chain.upd |=(p=@p s+(scot %p p))))
    ::
        %remote-note-list
      %+  frond  'remote-note-list'
      %-  pairs
      :~  ['ship' s+(scot %p ship.upd)]
          ['notes' a+(turn notes.upd note-to-json)]
      ==
    ::
        %pal-list
      %+  frond  'pal-list'
      a+(turn pals.upd |=([s=@p st=pal-status:noltbook] (pairs ~[['ship' s+(scot %p s)] ['status' s+(crip (trip (scot %tas st)))]])))
    ::
        %pal-update
      %+  frond  'pal-update'
      %-  pairs
      :~  ['ship' s+(scot %p ship.upd)]
          ['status' s+(crip (trip (scot %tas status.upd)))]
      ==
    ::
        %pal-removed
      %+  frond  'pal-removed'
      (pairs ~[['ship' s+(scot %p ship.upd)]])
    ::
        %pal-declined-list
      %+  frond  'pal-declined-list'
      a+(turn ships.upd |=(p=@p s+(scot %p p)))
    ::
        %pal-quiet-list
      %+  frond  'pal-quiet-list'
      a+(turn ships.upd |=(p=@p s+(scot %p p)))
    ::
        %pal-declined-updated
      %+  frond  'pal-declined-updated'
      %-  pairs
      :~  ['ship' s+(scot %p ship.upd)]
          ['declined' b+declined.upd]
      ==
    ::
        %contact-list
      %+  frond  'contact-list'
      a+(turn ships.upd |=(p=@p s+(scot %p p)))
    ::
        %dial-update
      (frond 'dial-update' (numb dial.upd))
    ::
        %gossip-message
      %+  frond  'gossip-message'
      %-  pairs
      :~  ['message' (msg-to-json msg.upd)]
          ['hops' (numb hops.upd)]
      ==
    ::
        %gossip-envelope
      %+  frond  'gossip-envelope'
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.upd))]
          ['envelope' (env-to-json env.upd)]
          ['hops' (numb hops.upd)]
      ==
    ::
        %envelope-list
      %+  frond  'envelope-list'
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.upd))]
          ['envelopes' a+(turn envelopes.upd env-to-json)]
      ==
    ::
    ::  'id' is the SAME encoding env-to-json gives an envelope, so a consumer joins
    ::  these rows to that snapshot on 'id'. 'msgIdRaw' is the exact @da for callers
    ::  that need an unambiguous key -- da-to-ms truncates sub-millisecond precision.
        %envelope-hops
      %+  frond  'envelope-hops'
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.upd))]
          :-  'hops'
          :-  %a
          %+  turn  hops.upd
          |=  [mid=@da hp=@ud]
          ^-  ^json
          %-  pairs
          :~  ['id' (numb (da-to-ms mid))]
              ['msgIdRaw' s+(scot %da mid)]
              ['hops' (numb hp)]
          ==
      ==
    ::
        %cover-msg-content
      %+  frond  'cover-msg-content'
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.upd))]
          ['message' (msg-to-json msg.upd)]
      ==
    ::
    ::  LOCAL fact. Keys match how the frontend already tracks a fetch: 'msgId' is
    ::  milliseconds (the same da-to-ms as an envelope's 'id'), 'eid' is the same
    ::  (scot %uv) string as an envelope's meta.eid, 'msgIdRaw' is the exact @da.
        %gossip-msg-unavailable
      %+  frond  'gossip-msg-unavailable'
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.upd))]
          ['msgId' (numb (da-to-ms msg-id.upd))]
          ['msgIdRaw' s+(scot %da msg-id.upd)]
          ['eid' ?~(eid.upd ~ s+(scot %uv u.eid.upd))]
      ==
    ::
        %rumor-message
      %+  frond  'rumor-message'
      %-  pairs
      :~  ['message' (msg-to-json msg.upd)]
      ==
    ::
        %note-redirect
      %+  frond  'note-redirect'
      %-  pairs
      :~  ['oldId' s+(crip (trip old-id.upd))]
          ['newId' s+(crip (trip new-id.upd))]
      ==
    ::
        %note-users-updated
      %+  frond  'note-users-updated'
      %-  pairs
      :~  ['id' s+(crip (trip id.upd))]
          ['type' s+(crip (trip (scot %tas type.upd)))]
          ['users' a+(turn users.upd |=(p=@p s+(scot %p p)))]
          ['removed' a+(turn removed.upd |=(p=@p s+(scot %p p)))]
          ['rev' (numb rev.upd)]
      ==
    ::
        %mention-update
      %+  frond  'mention-update'
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.upd))]
          ['mentions' a+(turn mentions.upd |=([id=@da eid=(unit @uv) author=@p] (pairs ~[['id' (numb (da-to-ms id))] ['eid' ?~(eid ~ s+(scot %uv u.eid))] ['author' s+(scot %p author)]])))]
      ==
    ::
        %attention-update
      %+  frond  'attention-update'
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.upd))]
          ['full' b+full.upd]
          :-  'items'
          :-  %a
          %+  turn  items.upd
          |=  it=attention-item:noltbook
          %-  pairs
          :~  ['kind' s+(scot %tas kind.it)]
              ['targetKind' s+(scot %tas target-kind.it)]
              ['eid' ?~(eid.it ~ s+(scot %uv u.eid.it))]
              ['msgId' ?~(msg-id.it ~ (numb (da-to-ms u.msg-id.it)))]
              ['aid' ?~(aid.it ~ s+(crip (trip u.aid.it)))]
              ['author' s+(scot %p author.it)]
              ['when' (numb (da-to-ms when.it))]
          ==
      ==
    ::
        %build-stamp
      %+  frond  'build-stamp'
      s+stamp.upd
    ::
        %call-snap
      ::  one authoritative record for one note. `call` is null when there is no call,
      ::  and `gen` is present either way so the browser can order it.
      %+  frond  'call-snap'
      (snap-to-json snap.upd)
    ::
        %call-list
      ::  authoritative REPLACEMENT of the whole visible call set
      %+  frond  'call-list'
      a+(turn snaps.upd snap-to-json)
    ::
        %call-mod-snap
      ::  one call's moderation record. `mod` is null when there is none; `rev` orders it.
      %+  frond  'call-mod-snap'
      (mod-snap-to-json snap.upd)
    ::
        %call-mod-list
      ::  authoritative REPLACEMENT of the visible moderation records
      %+  frond  'call-mod-list'
      a+(turn snaps.upd mod-snap-to-json)
    ::
        %call-signal
      %+  frond  'call-signal'
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.upd))]
          ['from' s+(scot %p from.upd)]
          ['sigType' s+sig-type.upd]
          ['payload' s+payload.upd]
      ==
    ::
        %kick-notification
      %+  frond  'kick-notification'
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.upd))]
          ['noteName' s+note-name.upd]
          ['from' s+(scot %p from.upd)]
      ==
    ::
        %blocked-notification
      %+  frond  'blocked-notification'
      %-  pairs
      :~  ['from' s+(scot %p from.upd)]
      ==
    ::
        %unblocked-notification
      %+  frond  'unblocked-notification'
      %-  pairs
      :~  ['from' s+(scot %p from.upd)]
      ==
    ::
        %blocked-by-list
      (frond 'blocked-by-list' a+(turn ships.upd |=(p=@p s+(scot %p p))))
    ::
        %join-requested
      %+  frond  'join-requested'
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.upd))]
          ['host' s+(scot %p host.upd)]
      ==
    ::
        %join-denied
      %+  frond  'join-denied'
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.upd))]
          ['host' s+(scot %p host.upd)]
      ==
    ::
        %join-removed
      %+  frond  'join-removed'
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.upd))]
          ['host' s+(scot %p host.upd)]
      ==
    ::
        %join-request-received
      %+  frond  'join-request-received'
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.upd))]
          ['ship' s+(scot %p ship.upd)]
          ['noteName' s+note-name.upd]
      ==
    ::
        %join-request-list
      %+  frond  'join-request-list'
      a+(turn requests.upd |=([note-id=@ta ship=@p note-name=@t] (pairs ~[['noteId' s+(crip (trip note-id))] ['ship' s+(scot %p ship)] ['noteName' s+note-name]])))
    ::
        %note-deleted-notification
      %+  frond  'note-deleted-notification'
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.upd))]
          ['noteName' s+note-name.upd]
      ==
    ::
        %admins-updated
      %+  frond  'admins-updated'
      %-  pairs
      :~  ['id' s+(crip (trip id.upd))]
          ['admins' a+(turn admins.upd |=(p=@p s+(scot %p p)))]
      ==
    ::
        %muted-updated
      %+  frond  'muted-updated'
      %-  pairs
      :~  ['id' s+(crip (trip id.upd))]
          ['muted' a+(turn muted.upd |=(p=@p s+(scot %p p)))]
      ==
    ::
        %note-pin-updated
      %+  frond  'note-pin-updated'
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.upd))]
          ['pin' (pin-to-json pin.upd)]
      ==
    ::
        %note-active-updated
      %+  frond  'note-active-updated'
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.upd))]
          ['active' (active-to-json active.upd)]
      ==
    ::
        %gossip-active-updated
      %+  frond  'gossip-active-updated'
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.upd))]
          ['active' a+(turn active.upd gossip-active-to-json)]
      ==
    ::
        %artifact-envelope
      %+  frond  'artifact-envelope'
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.upd))]
          ['envelope' (art-env-to-json env.upd)]
          ['hops' (numb hops.upd)]
      ==
    ::
        %artifact-envelope-list
      %+  frond  'artifact-envelope-list'
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.upd))]
          ['envelopes' a+(turn envs.upd art-env-to-json)]
      ==
    ::
        %search-result
      %+  frond  'search-result'
      %-  pairs
      :~  ['reqId' (numb req-id.upd)]
          ['query' s+query.upd]
          ['hits' a+(turn hits.upd search-hit-to-json)]
          ['capped' b+capped.upd]
      ==
    ::
        %api-search-result
      %+  frond  'api-search-result'
      %-  pairs
      :~  ['requestId' (numb request-id.upd)]
          ['query' s+query.upd]
          ['capped' b+capped.upd]
          ['hits' a+(turn hits.upd api-hit-to-json)]
      ==
    ::
        %profile-lookup-result
      %+  frond  'profile-lookup-result'
      %-  pairs
      :~  ['reqId' (numb req-id.upd)]
          ['ship' s+(scot %p ship.upd)]
          ['status' s+(crip (trip (scot %tas status.upd)))]
      ==
    ::
        %notification-acks
      %+  frond  'notification-acks'
      :-  %a
      %+  turn  acks.upd
      |=  ack=durable-notification-ack:noltbook
      %-  pairs
      :~  ['kind' s+(crip (trip (scot %tas kind.ack)))]
          ['noteId' s+(crip (trip note-id.ack))]
      ==
    ::
        %app-notifications-updated
      %+  frond  'app-notifications-updated'
      :-  %a
      (turn notifications.upd app-notif-json)
    ::
        %note-activity
      %+  frond  'note-activity'
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.upd))]
          ['activity' (numb (da-to-ms activity.upd))]
      ==
    ::
        %note-activity-list
      %+  frond  'note-activity-list'
      :-  %a
      %+  turn  activities.upd
      |=  [note-id=@ta activity=@da]
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id))]
          ['activity' (numb (da-to-ms activity))]
      ==
    ::
        %note-sidebar-signal
      %+  frond  'note-sidebar-signal'
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.upd))]
          ['author' s+(scot %p author.upd)]
          ['preview' ?~(preview.upd ~ s+u.preview.upd)]
          ['kind' s+(crip (trip (scot %tas kind.upd)))]
          ['time' (numb (da-to-ms time.upd))]
      ==
    ::
        %note-read
      %+  frond  'note-read'
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.upd))]
          ['read' (numb (da-to-ms read.upd))]
      ==
    ::
        %note-read-list
      %+  frond  'note-read-list'
      :-  %a
      %+  turn  reads.upd
      |=  [note-id=@ta read=@da]
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id))]
          ['read' (numb (da-to-ms read))]
      ==
    ::
    ::  Phase B: durable UNREAD activity (separate from recency note-activity).
        %note-unread-activity
      %+  frond  'note-unread-activity'
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.upd))]
          ['activity' (numb (da-to-ms activity.upd))]
      ==
    ::
        %note-unread-activity-list
      %+  frond  'note-unread-activity-list'
      :-  %a
      %+  turn  activities.upd
      |=  [note-id=@ta activity=@da]
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id))]
          ['activity' (numb (da-to-ms activity))]
      ==
    ==
    ++  app-notif-json
      |=  n=app-notification:noltbook
      ^-  ^json
      %-  pairs
      :~  ['desk' s+(scot %tas desk.n)]
          ['appTitle' ?~(app-title.n ~ s+u.app-title.n)]
          ['publisher' ?~(publisher.n ~ s+(scot %p u.publisher.n))]
          ['id' s+id.n]
          ['title' s+title.n]
          ['body' ?~(body.n ~ s+u.body.n)]
          ['href' ?~(href.n ~ s+u.href.n)]
          ['noteId' ?~(note-id.n ~ s+(crip (trip u.note-id.n)))]
          ['artifactId' ?~(artifact-id.n ~ s+(crip (trip u.artifact-id.n)))]
          ['level' s+(scot %tas level.n)]
          ['createdAt' (numb (da-to-ms created-at.n))]
          ['updatedAt' (numb (da-to-ms updated-at.n))]
          ['expiresAt' ?~(expires-at.n ~ (numb (da-to-ms u.expires-at.n)))]
      ==
    ++  snap-to-json
      |=  sn=call-snapshot:noltbook
      ::  ^json, not json: this core has its own ++json arm, which shadows the mold
      ^-  ^json
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.sn))]
          ['gen' (numb gen.sn)]
          ['call' ?~(call.sn ~ (call-to-json u.call.sn))]
      ==
    ++  call-to-json
      |=  c=call-info:noltbook
      %-  pairs
      :~  ['callId' s+(crip (trip call-id.c))]
          ['noteId' s+(crip (trip note-id.c))]
          ['startedBy' s+(scot %p started-by.c)]
          ['started' (numb (da-to-ms started.c))]
          ['participants' a+(turn ~(tap in participants.c) |=(p=@p s+(scot %p p)))]
          ['status' s+(crip (trip (scot %tas status.c)))]
          ::  host-authored and fixed for the life of the call. The browser
          ::  reads it from the authoritative snapshot and never infers it.
          ['transport' s+(crip (trip (scot %tas transport.c)))]
      ==
    ++  mod-snap-to-json
      |=  ms=call-mod-snap:noltbook
      ^-  ^json
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.ms))]
          ['rev' (numb rev.ms)]
          ['mod' ?~(mod.ms ~ (call-mod-to-json u.mod.ms))]
      ==
    ++  call-mod-to-json
      |=  m=call-mod:noltbook
      ^-  ^json
      =/  rec=^json
        ?~  recording.m  ~
        %-  pairs
        :~  ['by' s+(scot %p by.u.recording.m)]
            ['since' (numb (da-to-ms since.u.recording.m))]
        ==
      %-  pairs
      :~  ['callId' s+(crip (trip call-id.m))]
          ['admins' a+(turn ~(tap in admins.m) |=(p=@p s+(scot %p p)))]
          ['muted' a+(turn ~(tap in muted.m) |=(p=@p s+(scot %p p)))]
          ['booted' a+(turn ~(tap in booted.m) |=(p=@p s+(scot %p p)))]
          ['recording' rec]
      ==
    ::
    ++  da-to-ms
      |=  t=@da
      ^-  @ud
      (div (sub t ~1970.1.1) (div ~s1 1.000))
    ::
    ++  search-hit-to-json
      |=  h=search-msg-hit:noltbook
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.h))]
          ['msgId' (numb (da-to-ms msg-id.h))]
          ['eid' ?~(eid.h ~ s+(scot %uv u.eid.h))]
          ['author' s+(scot %p author.h)]
          ['timestamp' (numb (da-to-ms timestamp.h))]
          ['preview' s+preview.h]
      ==
    ::  API hit encoder: msgId as the @da STRING (matching /api/notes), unlike the
    ::  sidebar encoder which emits a ms-number. timestamp stays a ms-number.
    ++  api-hit-to-json
      |=  h=search-msg-hit:noltbook
      %-  pairs
      :~  ['noteId' s+(crip (trip note-id.h))]
          ['msgId' s+(scot %da msg-id.h)]
          ['eid' ?~(eid.h ~ s+(scot %uv u.eid.h))]
          ['author' s+(scot %p author.h)]
          ['timestamp' (numb (da-to-ms timestamp.h))]
          ['preview' s+preview.h]
      ==
    ::
    ::  note pin update payload; null when cleared. Live-only fact — the target's
    ::  resolved message/artifact fields are read via the API, not carried here.
    ++  pin-to-json
      |=  pin=(unit note-pin:noltbook)
      ?~  pin  ~
      %-  pairs
      :~  ['target' s+(scot %uv target.u.pin)]
          ['kind' s+(crip (trip (scot %tas kind.u.pin)))]
          ['pinnedBy' s+(scot %p pinned-by.u.pin)]
          ['pinnedAt' (numb (da-to-ms pinned-at.u.pin))]
      ==
    ::  note "active" status update payload; null when cleared/expired.
    ++  active-to-json
      |=  active=(unit note-active:noltbook)
      ?~  active  ~
      %-  pairs
      :~  ['desk' s+(scot %tas desk.u.active)]
          ['title' ?~(title.u.active ~ s+u.title.u.active)]
          ['publisher' ?~(publisher.u.active ~ s+(scot %p u.publisher.u.active))]
          ['label' s+label.u.active]
          ['count' ?~(count.u.active ~ (numb u.count.u.active))]
          ['setBy' s+(scot %p set-by.u.active)]
          ['updatedAt' (numb (da-to-ms updated-at.u.active))]
          ['expiresAt' (numb (da-to-ms expires-at.u.active))]
      ==
    ::  one member's row on a gossip note. expiresAt is null on other members' rows:
    ::  they have no local deadline and stay until that member says it stopped.
    ++  gossip-active-to-json
      |=  a=note-active:noltbook
      %-  pairs
      :~  ['desk' s+(scot %tas desk.a)]
          ['title' ?~(title.a ~ s+u.title.a)]
          ['publisher' ?~(publisher.a ~ s+(scot %p u.publisher.a))]
          ['label' s+label.a]
          ['count' ?~(count.a ~ (numb u.count.a))]
          ['setBy' s+(scot %p set-by.a)]
          ['updatedAt' (numb (da-to-ms updated-at.a))]
          ['expiresAt' ?:(=(*@da expires-at.a) ~ (numb (da-to-ms expires-at.a)))]
      ==
    ::
    ++  note-to-json
      |=  n=note:noltbook
      %-  pairs
      :~  ['id' s+(crip (trip id.n))]
          ['name' s+name.n]
          ['type' s+(crip (trip (scot %tas type.n)))]
          ['creator' s+(scot %p creator.n)]
          ['users' a+(turn ~(tap in users.n) |=(p=@p s+(scot %p p)))]
          ['children' a+(turn children.n |=(c=@ta s+(crip (trip c))))]
          ['parent' ?~(parent.n ~ s+(crip (trip u.parent.n)))]
          ['lastAuthor' ?~(last-author.n ~ s+(scot %p u.last-author.n))]
          ['lastPreview' ?~(last-preview.n ~ s+u.last-preview.n)]
          ['visibility' s+(crip (trip (scot %tas visibility.n)))]
          ['iconUrl' ?~(icon-url.n ~ s+u.icon-url.n)]
          ['writable' b+writable.n]
          ['removed' a+(turn ~(tap in removed.n) |=(p=@p s+(scot %p p)))]
          ['headline' ?~(headline.n ~ s+u.headline.n)]
      ==
    ++  note-json-local
      |=  [n=note:noltbook import-only=?]
      ^-  ^json
      =/  base=^json  (note-to-json n)
      ?.  ?=([%o *] base)  base
      [%o (~(put by p.base) 'localImport' b+import-only)]
    ::
    ++  msg-to-json
      |=  m=message:noltbook
      %-  pairs
      :~  ['id' (numb (da-to-ms id.m))]
          ::  msgIdRaw: the EXACT @da, additively. 'id' above is milliseconds and stays
          ::  the field display, ordering, replies and every existing consumer use --
          ::  but it is lossy for an id minted from now.bowl, so exact correlation
          ::  (optimistic-post reconciliation) compares this instead.
          ['msgIdRaw' s+(scot %da id.m)]
          ['noteId' s+(crip (trip note-id.m))]
          ['author' s+(scot %p author.m)]
          ['text' s+text.m]
          ['timestamp' (numb (da-to-ms timestamp.m))]
          ['replyTo' ?~(reply-to.m ~ (numb (da-to-ms u.reply-to.m)))]
          ['edited' b+edited.m]
          ['meta' ?~(meta.m ~ (meta-to-json u.meta.m))]
      ==
    ::  Browser-safe import provenance. external-id is deliberately not exposed.
    ++  import-to-json
      |=  di=(unit dm-import:noltbook)
      ^-  ^json
      ?~  di  ~
      =/  app-json=^json
        %-  pairs
        :~  ['desk' s+(scot %tas desk.importer.u.di)]
            ['title' ?~(title.importer.u.di ~ s+u.title.importer.u.di)]
            ['publisher' ?~(publisher.importer.u.di ~ s+(scot %p u.publisher.importer.u.di))]
            ['ship' s+(scot %p ship.importer.u.di)]
        ==
      %-  pairs
      :~  ['app' app-json]
          ['source' s+(scot %tas source.u.di)]
          ['sentAt' (numb (da-to-ms sent-at.u.di))]
          ['receivedAt' (numb (da-to-ms received-at.u.di))]
          ['removedAt' ?~(removed-at.u.di ~ (numb (da-to-ms u.removed-at.u.di)))]
      ==
    ::  msg-json-context: a message object with an added 'import' field. Additive —
    ::  never wraps/changes the message object shape.
    ++  msg-json-context
      |=  [m=message:noltbook di=(unit dm-import:noltbook)]
      ^-  ^json
      =/  base=^json  (msg-to-json m)
      ?.  ?=([%o *] base)  base
      [%o (~(put by p.base) 'import' (import-to-json di))]
    ++  msg-list-context
      |=  [m=message:noltbook imap=(map @uv dm-import:noltbook)]
      ^-  ^json
      =/  di=(unit dm-import:noltbook)  ?~(meta.m ~ (~(get by imap) eid.u.meta.m))
      (msg-json-context m di)
    ::
    ++  meta-to-json
      |=  m=entry-meta:noltbook
      %-  pairs
      :~  ['eid' s+(scot %uv eid.m)]
          ['seq' (numb seq.m)]
          ['rev' (numb rev.m)]
          ['created' (numb (da-to-ms created.m))]
          ['updated' (numb (da-to-ms updated.m))]
          ['replyToEid' ?~(reply-to-eid.m ~ s+(scot %uv u.reply-to-eid.m))]
      ==
    ::
    ++  env-to-json
      |=  e=envelope:noltbook
      %-  pairs
      :~  ['id' (numb (da-to-ms msg-id.e))]
          ['author' s+(scot %p author.e)]
          ['timestamp' (numb (da-to-ms timestamp.e))]
          ['replyTo' ?~(reply-to.e ~ (numb (da-to-ms u.reply-to.e)))]
          ['contentHash' s+(scot %uv content-hash.e)]
          ['meta' ?~(meta.e ~ (meta-to-json u.meta.e))]
      ==
    ::
    ++  art-to-json
      |=  a=artifact:noltbook
      %-  pairs
      :~  ['id' s+(crip (trip id.a))]
          ['name' s+name.a]
          ['type' s+(crip (trip (scot %tas type.a)))]
          ['creator' s+(scot %p creator.a)]
          ['noteId' s+(crip (trip note-id.a))]
          ['versions' a+(turn versions.a ver-to-json)]
          ['meta' ?~(meta.a ~ (meta-to-json u.meta.a))]
      ==
    ::
    ++  art-env-to-json
      |=  e=artifact-envelope:noltbook
      %-  pairs
      :~  ['aid' s+(crip (trip aid.e))]
          ['author' s+(scot %p author.e)]
          ['noteId' s+(crip (trip note-id.e))]
          ['name' s+name.e]
          ['mime' s+mime.e]
          ['kind' s+kind.e]
          ['size' (numb size.e)]
          ['contentHash' s+(scot %uv content-hash.e)]
          ['timestamp' (numb (da-to-ms timestamp.e))]
          ['meta' ?~(meta.e ~ (meta-to-json u.meta.e))]
      ==
    ::
    ++  dm-file-meta-to-json
      |=  m=dm-file-meta:noltbook
      %-  pairs
      :~  ['mime' s+mime.m]
          ['kind' s+kind.m]
          ['size' (numb size.m)]
      ==
    ::
    ++  dm-ref-to-json
      |=  r=dm-artifact-ref:noltbook
      %-  pairs
      :~  ['eid' s+(scot %uv eid.r)]
          ['aid' s+(crip (trip aid.r))]
          ['creator' s+(scot %p creator.r)]
          ['noteId' s+(crip (trip note-id.r))]
          ['type' s+(crip (trip (scot %tas type.r)))]
          ['name' s+name.r]
          ['rev' (numb rev.r)]
          ['contentHash' ?~(content-hash.r ~ s+(scot %uv u.content-hash.r))]
          ['fileMeta' ?~(file-meta.r ~ (dm-file-meta-to-json u.file-meta.r))]
          ['created' (numb (da-to-ms created.r))]
          ['updated' (numb (da-to-ms updated.r))]
          ['replyToEid' ?~(reply-to-eid.r ~ s+(scot %uv u.reply-to-eid.r))]
      ==
    ::
    ++  ver-to-json
      |=  v=artifact-version:noltbook
      %-  pairs
      :~  ['version' (numb version.v)]
          ['content' s+content.v]
          ['editor' s+(scot %p editor.v)]
          ['timestamp' (numb (da-to-ms timestamp.v))]
      ==
    ::
    ++  prof-to-json
      |=  p=profile:noltbook
      %-  pairs
      :~  ['displayName' ?~(display-name.p ~ s+u.display-name.p)]
          :-  'avatar'
          ?~  avatar.p  ~
          =/  type-str=@t
            ?:  =(%urbit type.u.avatar.p)    'urbit'
            ?:  =(%s3 type.u.avatar.p)       's3'
            ?:  =(%ipfs type.u.avatar.p)     'ipfs'
            'external'
          (pairs ~[['type' s+type-str] ['url' s+url.u.avatar.p]])
          ['walletAddress' ?~(wallet-address.p ~ s+u.wallet-address.p)]
          ['azimuthAddress' ?~(azimuth-address.p ~ s+u.azimuth-address.p)]
      ==
    ::
    ++  tx-to-json
      |=  t=transaction:noltbook
      %-  pairs
      :~  ['type' s+(crip (trip (scot %tas type.t)))]
          ['counterparty' s+counterparty.t]
          ['amount' (numb amount.t)]
          ['txHash' s+tx-hash.t]
          ['timestamp' (numb (da-to-ms timestamp.t))]
      ==
    --
  --
++  grad  %noun
--
