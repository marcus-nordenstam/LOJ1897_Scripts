(think classify-physician-role
  (rng-stream behaviour)
  (belief {@self class-situation ?}
    (effects (mint-band {@self role} (competent-in [k medicine])
               [k physician-role] 0.5))))
