; ARM-BURY-FACE - the act, its motor and how it looks. Its BODY is still the C++ handler
;   registered under this label; it becomes (init ..) / (effects ..) / (cease ..)
;   when this action is scripted (docs/plans/action_unification_plan.md).

(action {@self ARM-BURY-FACE ?target}
  (flags loop-anim reset-anim)
  (belief-timeout 1 min)
  (duration procedural)
  (sided target left-arm-motor right-arm-motor)
  (tar @excl)
  (presentation
    (anim-left "left-hand-bury-face")
    (anim-right "right-hand-bury-face")
    (preroll 0.0) (in 0.4) (out 0.4)))
