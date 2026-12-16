; deserving-poor: poor/destitute + reputable.
(think classify-deserving-poor
  (rng-stream behaviour)
  (belief {@self economic-situation ?}
    (effects
      (mint-band {@self prototype}
        (* (clamp (+ (prob {@self economic-situation poor})
                     (prob {@self economic-situation destitute})) 0.0 1.0)
           (clamp (+ (prob {@self repute exemplary})
                     (prob {@self repute respectable})) 0.0 1.0))
        deserving-poor 0.5))))
