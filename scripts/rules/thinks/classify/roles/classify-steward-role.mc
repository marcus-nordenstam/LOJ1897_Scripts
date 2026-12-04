(think classify-steward-role
  (rng-stream behaviour)
  (belief {@self class-situation ?}
    (effects
      (mint-band {@self role} (prob {@self job ^steward})
        [k steward-role] 0.5))))
