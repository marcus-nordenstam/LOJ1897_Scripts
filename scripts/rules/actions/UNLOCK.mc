; ----------------------------------------------------------------------------
; UNLOCK ?door - turn the lock of a door back, from inside.
; ----------------------------------------------------------------------------

(action {@self UNLOCK ?door}:?UNLOCK
  (motor right-hand-motor)
  (tar ^door)
  (duration (seconds 4 s))
  (cap-outcome succ)
  (init
    (check (spatial @self can-reach ?door /env)))
  (cease
    (if (succeeded ?UNLOCK)
        (then (set-attr ?door lock-status unlocked)))))
