(think classify-merchant-role
  (rng-stream behaviour)
  (belief {@self class-situation ?}
    (effects
      (mint-band {@self role} (prob {@self job ^merchant})
        [k merchant-role] 0.5))))
