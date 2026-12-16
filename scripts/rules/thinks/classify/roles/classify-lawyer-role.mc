(think classify-lawyer-role
  (rng-stream behaviour)
  (belief {@self class-situation ?}
    (effects (mint-band {@self role} (competent-in law)
               lawyer-role 0.5))))
