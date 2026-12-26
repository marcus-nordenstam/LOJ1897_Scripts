(think classify-others-repute
  (answer half-hourly)
  ; Per-observer fuse: re-bands ?other's repute from the conduct band / piety /
  ; decorum / lover beliefs @self holds ABOUT them. class-situation is the gate.
  (rng-stream behaviour)

  (role ?other {?other class-situation ?}

    (effects
      (mint-band-about {?other repute} (repute-fold ?other)
        exemplary    0.80
        respectable  0.60
        questionable 0.40
        disreputable 0.20
        scandalous   -1))))
