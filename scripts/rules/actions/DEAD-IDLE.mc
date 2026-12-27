(action {@self DEAD-IDLE ?target}
  (duration procedural)
  (motor legs-motor)
  (flags internal reset-anim dead-posture)
  (tar @excl)
  (presentation
    (anim-male "stabbed-in-back-death")
    (anim-female "female-death")
    (preroll 0.0) (in 0.2) (out 0.0)))
