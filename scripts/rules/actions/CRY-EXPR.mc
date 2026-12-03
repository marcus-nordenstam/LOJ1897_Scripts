; CRY-EXPR - the act, its motor and how it looks. Its BODY is still the C++ handler
;   registered under this label; it becomes (init ..) / (effects ..) / (cease ..)
;   when this action is scripted (docs/plans/action_unification_plan.md).

(action {@self CRY-EXPR ?target}
  (flags salient)
  (belief-timeout 1 min)
  (duration procedural)
  (motor face-motor)
  (tar @excl)
  (presentation
    (expression Scene_01_CryingLady_X_008.esp)
    (preroll 0.0) (in 0.2) (out 0.2)))
