; ----------------------------------------------------------------------------
; WORSHIP ?hours - at the service held on the weekly ?hours, from taking his place in the nave until
; the service ends, proposed by attend-church-service. The {@self WORSHIP} act belief IS the service
; memory: days-since-last reads it for the churchgoing pressure and the piety classifiers for the
; gist. The congregation sees him at it while it runs, which is how a neighbour comes to judge his
; piety.
; ----------------------------------------------------------------------------

(action {@self WORSHIP ?hours}:?WORSHIP
  (construed-act devotion-act)
  (motor body-motor)
  (belief-timeout 2 h)
  (duration (until /seconds (next-end ?hours (time seconds))))
  (init (check (stands-in-room [k nave])))
  (effects
    (set-outcome ?WORSHIP /succ)))
