; ----------------------------------------------------------------------------
; MAKE-DONE-STACK ?working-stack ?where - start a second pile beside the one being
; worked, for the papers already dealt with.
;
; Mint an empty stack entity at ?where and perceive both piles: a pile he minted but never
; looked at is a pile he does not know he has.
; ----------------------------------------------------------------------------

(action {@self MAKE-DONE-STACK ?working-stack ?where}:?MAKE-DONE-STACK
  (motor eyes-motor)
  (tar @excl)
  (duration 0)
  (presentation
    (preroll 0.0) (in 0.0) (out 0.0))

  (init
    (check (substantial ?where)))

  (effects
    (check (spatial @self can-reach ?working-stack /env))
    (create-entity [k stack] ?where): ?done
    (cond
      (case (substantial ?done)
        (observe ?done)
        (observe ?working-stack)
        (set-outcome ?MAKE-DONE-STACK /succ))
      (else (set-outcome ?MAKE-DONE-STACK /fail)))))
