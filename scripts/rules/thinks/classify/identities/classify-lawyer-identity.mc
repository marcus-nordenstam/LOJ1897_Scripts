(think classify-lawyer-identity
  (rng-stream behaviour)
  (belief {@self class-situation ?}
    (effects (mint-band {@self role} (competent-in [k law])
               [k lawyer-role] 0.5))))
