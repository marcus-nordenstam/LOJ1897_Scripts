(think classify-musician-role
  (rng-stream behaviour)
  (belief {@self class-situation ?}
    (effects (mint-band {@self role} (competent-in [k music])
               [k musician-role] 0.5))))
