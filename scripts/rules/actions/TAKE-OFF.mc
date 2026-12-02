; ----------------------------------------------------------------------------
; TAKE-OFF - @self takes ?article off into ?hand: it leaves the things he wears, worn on nothing, and he
; holds it in that hand. PUT-ON undone; what a look reads off him changes with it.
; ----------------------------------------------------------------------------

(action {@self TAKE-OFF ?article ?hand}:?TAKE-OFF
  (within-reach)
  (sided aux left-hand-motor right-hand-motor)
  (duration 0.6)
  (presentation
    (preroll 0.0) (in 0.4) (out 0.4))

  (effects
    (check (spatial @self can-reach ?article /env))
    (check (empty (spatial ?hand grip /env)))
    (remove-attr-item @self wear ?article)
    (set-attr ?article worn-on @nothing)
    (grip-into-hand ?article ?hand)
    (if (presented-lod)
        (then (attach-to-socket ?article @self (side ?hand))))
    (set-outcome ?TAKE-OFF /succ)))
