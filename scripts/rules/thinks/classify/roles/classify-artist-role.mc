; artist: a performance art that is NOT music (a musician is not a generic artist).
(think classify-artist-role
  (rng-stream behaviour)
  (belief {@self class-situation ?}
    (effects
      (mint-band {@self role}
        (* (competent-in performance-art) (- 1.0 (competent-in music)))
        artist-role 0.5))))
