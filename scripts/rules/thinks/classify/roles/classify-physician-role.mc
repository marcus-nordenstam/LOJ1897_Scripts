(think classify-physician-role
  (rng-stream behaviour)
  (belief {@self class-situation ?}
    (effects (mint-band {@self role} (competent-in medicine)
               physician-role 0.5))))
