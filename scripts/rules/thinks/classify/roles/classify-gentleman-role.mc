(think classify-gentleman-role
  (rng-stream behaviour)
  (belief {@self gender ?gender}
              {@self class-situation ?}
    (effects
      (mint-band {@self role}
        (* (= ?gender male)
           (clamp (+ (prob {@self class-situation middle})
                     (prob {@self class-situation upper})) 0.0 1.0))
        gentleman-role 0.5))))
