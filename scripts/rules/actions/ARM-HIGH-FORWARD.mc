; ?target only names the side: (side ?x), or [k left] / [k right].

(action {@self ARM-HIGH-FORWARD ?target}
  (flags loop-anim reset-anim)
  (belief-timeout 1 min)
  (duration procedural)
  (sided target left-arm-motor right-arm-motor)
  (tar @excl)
  (presentation
    (anim-left "left-lantern-hold")
    (anim-right "right-lantern-hold")
    (preroll 0.0) (in 1) (out 1)))
