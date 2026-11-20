; ----------------------------------------------------------------------------
; looks - a man's hair, facial hair, lameness and gait. Hair and facial hair come with his years
; (age-looks, at each age stamp); lameness is dealt at birth; his gait is set by the acts that
; move him (derive-gait in WALK's init), from the causes of each manner. Looks are drawn from a
; stream of their own, so dealing them changes no other draw in the town.
; ----------------------------------------------------------------------------

(include "../macros/physiology-macros.mc")

(define-table facial_hair_dist
  (fields value weight)
  (record [k full-beard]    3)
  (record [k moustache]     3)
  (record [k side-whiskers] 2)
  (record [k clean-shaven]  2))

; Each year from middle age a full head may begin to thin, and thinning hair go.
(define-macro balding_chance_per_year () 0.03)
(define-macro bald_chance_per_year () 0.05)

(define-macro born_lame_chance () 0.02)
(define-macro born_lame_least () 0.4)

; The lameness at which he limps.
(define-macro limping_lameness () 0.3)

(define-func band-min-age (?band)
  (table-match age_bands band ?band min-age ?min-age)
  ?min-age)

; Hair a year older: full may begin to thin, thinning may go.
(define-func thinned-hair (?hair)
  (cond (case (and (eq ?hair [k full-head]) (chance (balding_chance_per_year))) [k balding])
        (case (and (eq ?hair [k balding]) (chance (bald_chance_per_year))) [k bald])
        (else ?hair)))

; A man's hair after ?years more of thinning; a woman's keeps.
(define-func thin-hair (?h ?years)
  (rng-stream looks)
  (if (eq (attr ?h gender) [k male])
      (then
        (bind (attr ?h hair) ?hair)
        (repeat (max 0 ?years)
          (bind (thinned-hair ?hair) ?hair))
        (if (not (eq ?hair (attr ?h hair)))
            (then (set-attr ?h hair ?hair))))))

; At birth a woman's face is clean and every head full; a man is dealt a lasting lameness rarely.
(define-func seed-looks (?h ?gender)
  (rng-stream looks)
  (set-attr ?h hair [k full-head])
  (if (eq ?gender [k female])
      (then (set-attr ?h facial-hair [k clean-shaven])))
  (if (chance (born_lame_chance))
      (then (set-attr ?h lameness (+ (born_lame_least) (* (- 1.0 (born_lame_least)) (rng-unit)))))))

; At each age stamp: a man's facial hair is chosen when he comes of age, and from middle age his
; hair thins a year at a time.
(define-func age-looks (?h ?years)
  (rng-stream looks)
  (if (and (eq (attr ?h gender) [k male])
           (>= ?years (band-min-age [k young-adult]))
           (unsubstantial (attr ?h facial-hair)))
      (then (set-attr ?h facial-hair (table-sample-weighted facial_hair_dist value weight))))
  (if (>= ?years (band-min-age [k middle-aged]))
      (then (thin-hair ?h 1))))

; His manner of moving now, named for its cause: drink, then a lame leg, then age.
(define-func derive-gait ()
  (bind (cond (case (and (has-attr @self intoxication) (>= (attr @self intoxication) (staggering_intoxication)))
                    [k drunken-stagger])
              (case (>= (attr @self lameness) (limping_lameness))
                    [k limping])
              (case (>= (attr @self age) (band-min-age [k elderly]))
                    [k shuffling])
              (else [k steady]))
        ?gait)
  (if (not (eq ?gait (attr @self gait)))
      (then (set-attr @self gait ?gait))))
