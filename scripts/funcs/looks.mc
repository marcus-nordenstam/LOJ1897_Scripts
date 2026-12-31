; ----------------------------------------------------------------------------
; looks - a man's hair, facial hair, nose, lameness, stride and gait. His hair's colour is inherited
; (human-traits.mc); its length and style and his nose are dealt at birth, his facial hair when he
; comes of age, and his hair thins with his years (age-looks, at each age stamp); lameness and stride
; are dealt at birth; his gait is derived from the causes of each manner at every age stamp, his first among
; them, and afresh by the acts that move him (derive-gait in WALK's init). Looks are drawn from a
; stream of their own and the features from another, so dealing either changes no other draw in
; the town.
; ----------------------------------------------------------------------------


(define-table facial-hair-dist
  (fields value weight)
  (record full-beard    3)
  (record moustache     3)
  (record side-whiskers 2)
  (record clean-shaven  2))

(define-table facial-hair-style-dist
  (fields value weight)
  (record trimmed 3)
  (record bushy   2)
  (record waxed   1))

(define-table hair-length-dist
  (fields value male female)
  (record cropped         3 0)
  (record collar-length   1 0)
  (record shoulder-length 0 1)
  (record waist-length    0 3))

(define-table hair-style-dist
  (fields value male female)
  (record parted       4 0)
  (record slicked-back 2 0)
  (record tousled      1 0)
  (record pinned-up    0 4)
  (record braided      0 1)
  (record curled       0 1))

(define-table nose-shape-dist
  (fields value weight)
  (record aquiline     1)
  (record snub         1)
  (record broad-nosed  1)
  (record bulbous      1)
  (record crooked-nose 1))

; The lameness at which he limps.
(define-const k-limping-lameness 0.3)

; His manner of moving now, named for its cause: drink, then a lame leg, then age.
(define-func body-gait (?h)
  (cond (case (and (has-attr ?h intoxication) (>= (attr ?h intoxication) k-staggering-intoxication))
              drunken-stagger)
        (case (>= (attr ?h lameness) k-limping-lameness)
              limping)
        (case (>= (attr ?h age) (from-age elderly))
              shuffling)
        (else steady)))

(define-func derive-gait (?h)
  (bind ?gait (body-gait ?h))
  (if (not (eq ?gait (attr ?h gait)))
      (then (set-attr ?h gait ?gait))))

; How fast each manner of moving takes him, as a share of a steady man's pace.
(define-table gait-pace
  (fields gait pace)
  (record steady          1.0)
  (record shuffling       0.75)
  (record limping         0.6)
  (record drunken-stagger 0.7))

; His stride, as a share of the town's: dealt at birth about 1, a woman's a little shorter; no two men
; walk alike.
(define-const k-stride-spread 0.12)

(define-const k-woman-stride 0.95)

(define-func deal-stride (?h ?gender)
  (bind ?base (flip (eq ?gender female) k-woman-stride 1.0))
  (set-attr ?h stride (* ?base (+ 1.0 (* k-stride-spread (- (+ (rng-unit) (rng-unit)) 1.0))))))

; (body-pace ?h) - how fast ?h's body takes him on foot now, as a share of the pace an act declares: his
; stride at the pace his manner of moving allows.
(define-func body-pace (?h)
  (bind ?stride (flip (and (has-attr ?h stride) (substantial (attr ?h stride))) (attr ?h stride) 1.0))
  (bind ?gait (body-gait ?h))
  (bind ?allowed 1.0)
  (for-each-row gait-pace /(gait ?row-gait) /(pace ?row-pace)
    (if (eq ?row-gait ?gait) (then (bind ?allowed ?row-pace))))
  (* ?stride ?allowed))
