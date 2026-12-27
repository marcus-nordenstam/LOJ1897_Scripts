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
