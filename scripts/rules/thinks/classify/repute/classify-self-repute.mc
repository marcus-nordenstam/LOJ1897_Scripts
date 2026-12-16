(think classify-self-repute
  ; The fully-banded fuse over the seven repute-fold terms: four conduct bands +
  ; piety + decorum + chastity-scalar (lover count); a band drops when its
  ; evidence is forgotten. class-situation being derived is the eligibility gate,
  ; not a fold input.
  (rng-stream behaviour)

  (belief {@self class-situation ?}

    (effects
      (mint-band {@self repute} (repute-fold @self)
        exemplary    0.80
        respectable  0.60
        questionable 0.40
        disreputable 0.20
        scandalous   -1))))
