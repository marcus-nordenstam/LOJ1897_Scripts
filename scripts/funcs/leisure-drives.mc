; The leisure drives advance with the body at each charge, by the minutes his own acts spent in each
; (construed-act ..) category since the last one (construed-minutes).


(define-func leisure-mult (?swing-sum)
  (clamp (+ 1.0 ?swing-sum) k-leisure-rate-mult-min k-leisure-rate-mult-max))

(define-func sociability (?enthusiasm ?withdrawal)
  (clamp (- (+ 1.0 (delib-ctr ?enthusiasm k-drive-trait-swing))
            (delib-ctr ?withdrawal k-drive-trait-swing))
         0.0 k-sociability-max))

; His warmth toward the others in his talk through its neutral point, (1 + warmth) / 2.
(define-func company-warmth ()
  (bind (what-talk @self) ?talk)
  (bind 0.0 ?sum)
  (bind 0.0 ?count)
  (if (substantial ?talk)
      (then
        (for-each ?participant (talk-participants ?talk)
          (if (neq ?participant @self)
              (then (bind (+ ?sum (* 0.5 (+ 1.0 (stance ?participant warmth)))) ?sum)
                    (bind (+ ?count 1.0) ?count))))))
  (cond (case (> ?count 0.0) (/ ?sum ?count))
        (else 0.5)))

; Above zero company relieves the hunger; below zero each social hour wears him toward crowded.
(define-func company-relief (?was ?hours ?warmth ?sociability)
  (bind (* k-social-relief-per-hour ?warmth) ?relief-rate)
  (bind (* k-social-relief-per-hour (- k-sociability-max ?sociability) (- 1.0 ?warmth)) ?wear-rate)
  (bind (* ?hours ?relief-rate) ?relief)
  (clamp (cond (case (<= ?was 0.0) (- ?was (* ?hours ?wear-rate)))
               (case (< ?relief ?was) (- ?was ?relief))
               (else (- 0.0 (* (- ?hours (/ ?was ?relief-rate)) ?wear-rate))))
         -1.0 1.0))

(define-func emit-leisure-bands (?strain ?tedium ?social-hunger)
  (mint-band {@self ease} ?strain [k frayed] k-frayed-min [k strained] k-strained-min [k at-ease] -1)
  (mint-band {@self stimulation} ?tedium [k restless] k-restless-min [k bored] k-bored-min [k engaged] -1)
  (mint-band {@self company} ?social-hunger [k isolated] k-isolated-min [k lonely] k-lonely-min
             [k companionable] (flip {@self company [k crowded]} k-companionable-recovered-min k-companionable-min)
             [k crowded] -2))

(define-func run-leisure-drives (?hours ?act)
  (eq ?act SLEEP): ?asleep
  (min ?hours (/ (construed-minutes [k toil-act]) k-minutes-per-hour)): ?toil
  (min ?hours (/ (construed-minutes [k rest-act]) k-minutes-per-hour)): ?rest
  (min ?hours (/ (construed-minutes [k play-act]) k-minutes-per-hour)): ?play
  (min ?hours (/ (construed-minutes [k social-act]) k-minutes-per-hour)): ?social
  (min ?hours (/ (construed-minutes [k sensual-act]) k-minutes-per-hour)): ?sensual
  (min ?hours (/ (construed-minutes [k devotion-act]) k-minutes-per-hour)): ?devotion
  (min ?hours (/ (construed-minutes [k exertion-act]) k-minutes-per-hour)): ?exertion
  ; Leisure of several kinds at once (a meal is sensual and social) eases him once: never for more
  ; than the span.
  (min ?hours (+ ?play ?sensual ?social ?devotion ?exertion)): ?leisure
  (cond (case (none {@self stress ?}) 0.0)
        (else (any {@self stress ?}).target)): ?stress

  (* ?toil k-strain-toil-per-hour (+ 1.0 (* k-strain-stress-gain ?stress))
     (leisure-mult (* k-leisure-trait-swing (+ (- (attr @self volatility) 0.5) (- (attr @self withdrawal) 0.5))))): ?wear
  (* (- 1.0 (* 0.5 ?stress))
     (+ (* ?rest k-strain-rest-per-hour)
        (* ?leisure k-strain-ease-per-hour))): ?ease
  (clamp (- (+ (attr @self strain) ?wear) ?ease) 0.0 1.0): ?strain

  (* ?hours k-tedium-per-waking-hour
     (leisure-mult (* k-leisure-trait-swing (+ (- (attr @self openness) 0.5) (- (attr @self enthusiasm) 0.5)
                                              (- 0.5 (attr @self industriousness)))))): ?dull
  (+ (* ?play k-tedium-play-relief-per-hour)
     (* ?social k-tedium-social-relief-per-hour)
     (* ?devotion k-tedium-devotion-relief-per-hour)): ?stir
  (clamp (+ (attr @self tedium) (flip ?asleep (- 0.0 (* ?hours k-tedium-sleep-relief-per-hour)) (- ?dull ?stir))) 0.0 1.0): ?tedium

  ; His hours in company relieve or crowd him, then his hours alone recover him from crowding or
  ; make him hungrier for company.
  (attr @self social-hunger): ?was
  (max 0.0 (- ?hours ?social)): ?alone
  (flip (> ?social 0.0)
        (company-relief ?was ?social (company-warmth) (sociability (attr @self enthusiasm) (attr @self withdrawal)))
        ?was): ?in-company
  (cond (case ?asleep ?was)
        (case (< ?in-company 0.0) (min 0.0 (+ ?in-company (* ?alone k-solitude-recovery-per-hour
                                                          (leisure-mult (* k-leisure-trait-swing
                                                                           (- (attr @self withdrawal) (attr @self enthusiasm))))))))
        (else (min 1.0 (+ ?in-company (* ?alone k-social-hunger-per-waking-hour
                                        (leisure-mult (* k-leisure-trait-swing (- (attr @self enthusiasm) 0.5)))))))): ?social-hunger

  (set-attr @self strain ?strain)
  (set-attr @self tedium ?tedium)
  (set-attr @self social-hunger ?social-hunger)
  (emit-leisure-bands ?strain ?tedium ?social-hunger))

; A night's sleep takes most of his crowding away: an introvert wakes still carrying more of it.
(define-func /sleep restore-company ()
  (attr @self social-hunger): ?was
  (clamp (* k-sleep-crowding-kept
            (- k-sociability-max (sociability (attr @self enthusiasm) (attr @self withdrawal))))
         0.0 1.0): ?kept
  (flip (< ?was 0.0) (* ?was ?kept) ?was): ?rested
  (set-attr @self social-hunger ?rested)
  (emit-leisure-bands (attr @self strain) (attr @self tedium) ?rested))

(define-func morning-leisure-drives ()
  (set-attr @self strain 0.0)
  (set-attr @self tedium 0.0)
  (set-attr @self social-hunger 0.0)
  (emit-leisure-bands 0.0 0.0 0.0))
