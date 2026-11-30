; ----------------------------------------------------------------------------
; looks - a man's hair, facial hair, nose, lameness and gait. His hair's colour is inherited
; (human-traits.mc); its length and style and his nose are dealt at birth, his facial hair when he
; comes of age, and his hair thins with his years (age-looks, at each age stamp); lameness is dealt
; at birth; his gait is derived from the causes of each manner at every age stamp, his first among
; them, and afresh by the acts that move him (derive-gait in WALK's init). Looks are drawn from a
; stream of their own and the features from another, so dealing either changes no other draw in
; the town.
; ----------------------------------------------------------------------------

(include "../macros/physiology-macros.mc")

(define-table facial_hair_dist
  (fields value weight)
  (record [k full-beard]    3)
  (record [k moustache]     3)
  (record [k side-whiskers] 2)
  (record [k clean-shaven]  2))

(define-table facial_hair_style_dist
  (fields value weight)
  (record [k trimmed] 3)
  (record [k bushy]   2)
  (record [k waxed]   1))

(define-table hair_length_dist
  (fields value male female)
  (record [k cropped]         3 0)
  (record [k collar-length]   1 0)
  (record [k shoulder-length] 0 1)
  (record [k waist-length]    0 3))

(define-table hair_style_dist
  (fields value male female)
  (record [k parted]       4 0)
  (record [k slicked-back] 2 0)
  (record [k tousled]      1 0)
  (record [k pinned-up]    0 4)
  (record [k braided]      0 1)
  (record [k curled]       0 1))

(define-table nose_shape_dist
  (fields value weight)
  (record [k aquiline]     1)
  (record [k snub]         1)
  (record [k broad-nosed]  1)
  (record [k bulbous]      1)
  (record [k crooked-nose] 1))

(define-macro notable_nose_chance () 0.25)

; Each year from middle age a full head may begin to thin, and thinning hair go.
(define-macro balding_chance_per_year () 0.03)
(define-macro bald_chance_per_year () 0.05)

(define-macro born_lame_chance () 0.02)
(define-macro born_lame_least () 0.4)

; The lameness at which he limps.
(define-macro limping_lameness () 0.3)

; How much hair a year older: full may begin to thin, thinning may go.
(define-func thinned-hair (?amount)
  (cond (case (and (eq ?amount [k full-head]) (chance (balding_chance_per_year))) [k balding])
        (case (and (eq ?amount [k balding]) (chance (bald_chance_per_year))) [k bald])
        (else ?amount)))

; A man's hair after ?years more of thinning; a woman's keeps.
(define-func thin-hair (?h ?years)
  (rng-stream looks)
  (if (eq (attr ?h gender) [k male])
      (then
        (attr ?h hair): ?hair
        (qualities-value ?hair [k hair-amount]): ?was
        (bind ?was ?amount)
        (repeat (max 0 ?years)
          (bind (thinned-hair ?amount) ?amount))
        (if (not (eq ?amount ?was))
            (then (set-attr ?h hair (refine-qualities ?hair (compose-qualities [k head-hair] ?amount))))))))

; A full head of his hair's colour, cut and dressed as a man's or a woman's, and one nose in four
; worth noting.
(define-func deal-features (?h ?gender)
  (rng-stream features)
  (bind (cond (case (eq ?gender [k male])
                    (compose-qualities [k head-hair] [k full-head]
                                   (table-sample-weighted hair_length_dist value male)
                                   (table-sample-weighted hair_style_dist value male)))
              (else (compose-qualities [k head-hair] [k full-head]
                                   (table-sample-weighted hair_length_dist value female)
                                   (table-sample-weighted hair_style_dist value female))))
        ?dressed)
  (set-attr ?h hair (refine-qualities (attr ?h hair) ?dressed))
  (if (chance (notable_nose_chance))
      (then (set-attr ?h nose (compose-qualities [k nose] (table-sample-weighted nose_shape_dist value weight))))))

; Facial hair of ?kind as he grows it: his head hair's colour, trimmed, bushy or waxed.
(define-func grown-facial-hair (?h ?kind)
  (rng-stream features)
  (cond (case (eq ?kind [k clean-shaven]) (compose-qualities ?kind))
        (else (compose-qualities ?kind (qualities-value (attr ?h hair) [k hair-color])
                             (table-sample-weighted facial_hair_style_dist value weight)))))

; At birth a woman's face is clean and his features are dealt; a man is dealt a lasting lameness rarely.
(define-func seed-looks (?h ?gender)
  (rng-stream looks)
  (deal-features ?h ?gender)
  (if (eq ?gender [k female])
      (then (set-attr ?h facial-hair [q clean-shaven])))
  (if (chance (born_lame_chance))
      (then (set-attr ?h lameness (+ (born_lame_least) (* (- 1.0 (born_lame_least)) (rng-unit)))))))

; His manner of moving now, named for its cause: drink, then a lame leg, then age.
(define-func derive-gait (?h)
  (bind (cond (case (and (has-attr ?h intoxication) (>= (attr ?h intoxication) (staggering_intoxication)))
                    [k drunken-stagger])
              (case (>= (attr ?h lameness) (limping_lameness))
                    [k limping])
              (case (>= (attr ?h age) (from-age [k elderly]))
                    [k shuffling])
              (else [k steady]))
        ?gait)
  (if (not (eq ?gait (attr ?h gait)))
      (then (set-attr ?h gait ?gait))))

; At each age stamp: a man's facial hair is chosen when he comes of age, from middle age his hair
; thins a year at a time, and his gait follows his years.
(define-func age-looks (?h ?years)
  (rng-stream looks)
  (if (and (eq (attr ?h gender) [k male])
           (>= ?years (from-age [k young-adult]))
           (unsubstantial (attr ?h facial-hair)))
      (then (set-attr ?h facial-hair (grown-facial-hair ?h (table-sample-weighted facial_hair_dist value weight)))))
  (if (>= ?years (from-age [k middle-aged]))
      (then (thin-hair ?h 1)))
  (derive-gait ?h))
