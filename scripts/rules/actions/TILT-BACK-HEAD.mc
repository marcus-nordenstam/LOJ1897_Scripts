; TILT-BACK-HEAD - the act, its motor and how it looks. Its BODY is still the C++ handler
;   registered under this label; it becomes (init ..) / (effects ..) / (cease ..)
;   when this action is scripted (docs/plans/action_unification_plan.md).

(action {@self TILT-BACK-HEAD ?target}
  (flags loop-anim reset-anim)
  (belief-timeout 1 min)
  (duration procedural)
  (motor head-motor)
  (tar @excl)
  (presentation
    (anim "right-drink")
    (preroll 0.0) (in 0.3) (out 0.7)))
