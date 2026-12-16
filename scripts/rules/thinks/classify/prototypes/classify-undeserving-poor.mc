; undeserving-poor: poor/destitute + disreputable.
(think classify-undeserving-poor
  (rng-stream behaviour)
  (belief {@self economic-situation ?}
    (effects
      (mint-band {@self prototype}
        (* (clamp (+ (prob {@self economic-situation poor})
                     (prob {@self economic-situation destitute})) 0.0 1.0)
           (clamp (+ (prob {@self repute disreputable})
                     (prob {@self repute scandalous})) 0.0 1.0))
        undeserving-poor 0.5))))
