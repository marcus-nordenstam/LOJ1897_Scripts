; ----------------------------------------------------------------------------
; KNOCK ?door - rap at a door: everyone in earshot of it hears who knocks, and at which door.
; ----------------------------------------------------------------------------

(action {@self KNOCK ?door}:?KNOCK
  (motor right-hand-motor)
  (tar ^door)
  (xaction ?xknock)
  (duration (seconds 4 s))
  (cap-outcome succ)
  (init
    (check (spatial @self can-reach ?door /env)))
  (cease
    (if (succeeded ?KNOCK)
        (then (deliver-line ?xknock rap @nothing)))))
