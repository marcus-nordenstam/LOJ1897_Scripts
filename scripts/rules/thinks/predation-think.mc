; --- profile seeding (one-shot, precedes the first hunt) --------------------
(think seed-predation-profile
  (answer nightly)
  (cooldown 1 m try-once)
  (rng-stream perpetration)
  (belief {@self psychopathy ?psychopathy}
              {@self sadism ?sadism}
              {@self age-band young-adult|middle-aged|mature|elderly}
              ; Only the hard lethal-disposition tail ever seeds (same floor as the hunt).
              (>= (* 0.5 (+ ?psychopathy ?sadism)) 0.65)
              -{@self hair-fixation ?}
    ; A random adult the predator KNOWS the look of (has perceived his hair and
    ; eyes), sampled by roulette - the victim-type prototype.
    (role ?proto <living-human ?proto>
                 <an-adult ?proto>
                 (!= ?proto @self)
                 {?proto hair ?hair}
                 {?proto eyes ?eyes}
                 (select (score 1) (policy roulette))
      (effects
        ; Copy the perceived look as the type signature (effect, so (target ...) is fine).
        (begin-belief {@self hair-fixation (compose-qualities head-hair (qualities-value ?hair hair-color))})
        (begin-belief {@self eye-fixation ?eyes})))))
