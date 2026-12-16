(think classify-soldier-role
  (rng-stream behaviour)
  (belief {@self class-situation ?}
    (effects (mint-band {@self role} (competent-in martial)
               soldier-role 0.5))))
