(think classify-lady-role
  (rng-stream behaviour)
  (belief {@self gender ?gender}
              {@self class-situation ?}
    (effects
      (mint-band {@self role}
        (* (= ?gender female)
           (clamp (+ (prob <middle-class @self>)
                     (prob <upper-class @self>)) 0.0 1.0))
        lady-role 0.5))))
