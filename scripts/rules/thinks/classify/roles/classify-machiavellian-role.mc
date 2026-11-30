(define-macro machiavellian-role-min () 0.65)

(think classify-machiavellian-role
  (rng-stream behaviour)
  (belief {@self machiavellianism ?machiavellianism}
              {@self class-situation ?}
    (effects
      (mint-band {@self role}
        (>= ?machiavellianism (machiavellian-role-min))
        [k machiavellian-role] 0.5))))
