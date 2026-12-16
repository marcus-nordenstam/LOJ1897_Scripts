; OPEN-JAW - the act, its motor and how it looks. Its BODY is still the C++ handler
;   registered under this label; it becomes (init ..) / (effects ..) / (cease ..)
;   when this action is scripted (docs/plans/action_unification_plan.md).

(action {@self OPEN-JAW ?target}
  (flags open-jaw-proc)
  (duration 1.0)
  (motor mouth-motor)
  (tar @excl)
  (presentation
    (preroll 0.0) (in 0.6) (out 0.9)))
