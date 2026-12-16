; scholar: a scholarly academic-field, EXCLUDING the two general-schooling tiers -
; a secondary graduate is not a scholar.
(think classify-scholar-role
  (rng-stream behaviour)
  (belief {@self class-situation ?}
    (effects
      (mint-band {@self role}
        (* (competent-in academic-field)
           (- 1.0 (competent-in primary-school-curriculum))
           (- 1.0 (competent-in secondary-school-curriculum)))
        scholar-role 0.5))))
