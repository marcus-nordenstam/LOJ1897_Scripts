; spouse: married.
(think classify-spouse-identity
  (rng-stream behaviour)
  (belief {@self class-situation ?}
    (effects (mint-band {@self role} (prob {@self spouse ?}) [k spouse-role] 0.5))))
