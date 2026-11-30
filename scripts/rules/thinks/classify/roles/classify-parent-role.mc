; parent: holds a child belief.
(think classify-parent-role
  (rng-stream behaviour)
  (belief {@self class-situation ?}
    (effects (mint-band {@self role} (prob {@self child ?}) [k parent-role] 0.5))))
