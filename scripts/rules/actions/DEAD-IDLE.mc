; DEAD-IDLE - the act, its motor and how it looks. Its BODY is still the C++ handler
;   registered under this label; it becomes (init ..) / (effects ..) / (cease ..)
;   when this action is scripted (docs/plans/action_unification_plan.md).

(action {@self DEAD-IDLE ?target}
  (duration procedural)
  (motor legs-motor)
  (flags internal)
  (tar @excl)
  (presentation
    (anim-male "stabbed-in-back-death")
    (anim-female "female-death")
    (anim-flags reset)
    (state dead)
    (preroll 0.0) (in 0.2) (out 0.0)))
