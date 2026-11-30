(think classify-steward-identity
  (rng-stream behaviour)
  (belief {@self class-situation ?}
    (effects
      (mint-band {@self role} (prob {@self job [k steward]})
        [k steward-role] 0.5))))
