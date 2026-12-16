; spouse: married.
(think classify-spouse-role
  (rng-stream behaviour)
  (belief {@self class-situation ?}
    (effects (mint-band {@self role} (prob {@self spouse ?}) spouse-role 0.5))))
