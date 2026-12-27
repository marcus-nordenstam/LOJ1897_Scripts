(action {@self HANG-HEAD ?target}
  (flags loop-anim reset-anim)
  (belief-timeout 1 min)
  (duration procedural)
  (motor head-motor)
  (tar @excl)
  (presentation
    (anim "hang-head")
    (preroll 0.0) (in 0.2) (out 0.2)))
