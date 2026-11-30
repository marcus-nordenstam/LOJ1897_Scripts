(define-macro sadist-role-min ()        0.65)

(think classify-sadist-role
  (rng-stream behaviour)
  (belief {@self sadism ?sadism}
              {@self class-situation ?}
    (effects
      (mint-band {@self role}
        (>= ?sadism (sadist-role-min))
        [k sadist-role] 0.5))))
