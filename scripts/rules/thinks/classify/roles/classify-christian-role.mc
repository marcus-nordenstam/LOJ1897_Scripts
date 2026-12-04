(think classify-christian-role
  (rng-stream behaviour)
  (belief {@self class-situation ?}
    (effects
      (mint-band {@self role} (prob {@self member-of ^church-org})
        [k christian-role] 0.5))))
