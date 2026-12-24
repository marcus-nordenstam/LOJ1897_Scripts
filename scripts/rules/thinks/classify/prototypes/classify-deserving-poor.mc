; deserving-poor: poor/destitute + reputable.
(think classify-deserving-poor
  (rng-stream behaviour)
  (belief {@self economic-situation ?}
    (effects
      (mint-band {@self prototype}
        (* (clamp (+ (prob <poor @self>)
                     (prob <destitute @self>)) 0.0 1.0)
           (clamp (+ (prob <exemplary @self>)
                     (prob <respectable @self>)) 0.0 1.0))
        deserving-poor 0.5))))
