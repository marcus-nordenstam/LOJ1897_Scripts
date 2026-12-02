; ----------------------------------------------------------------------------
; POUR - fluid runs from ?source into ?vessel.
;
; PORTED from the C++ handler (action_unification_plan.md). Its run_func returned success and nothing
; else: "minting the fluid, how much of it there is and which vessel holds it" was
; left to the corpus, and the corpus has no fluid model yet - it arrives with the
; eating and drinking set, whose `amount` attr this waits on (plan section 11).
; ----------------------------------------------------------------------------

(action {@self POUR ?source ?vessel}:?POUR
  (within-reach)
  (motor right-hand-motor)
  (tar @excl)
  (duration 0.8)
  (presentation
    (preroll 0.0) (in 0.4) (out 0.4))

  (init
    (check (substantial ?vessel)))

  (effects
    (check (spatial @self can-reach ?vessel /env))
    (set-outcome ?POUR /succ)))
