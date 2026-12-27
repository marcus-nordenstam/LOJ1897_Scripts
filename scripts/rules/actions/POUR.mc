; ----------------------------------------------------------------------------
; POUR - fluid runs from ?source into ?vessel.
; The fluid itself is not built (Merlin docs/plans/action_unification_plan.md section 6).
; ----------------------------------------------------------------------------

(action {@self POUR ?source ?vessel}:?POUR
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
