; ----------------------------------------------------------------------------
; looks - a man's hair, facial hair, nose, lameness, stride and gait. His hair's colour is inherited
; (human-traits.mc); its length and style and his nose are dealt at birth, his facial hair when he
; comes of age, and his hair thins with his years (age-looks, at each age stamp); lameness and stride
; are dealt at birth; his gait is derived from the causes of each manner at every age stamp, his first among
; them, and afresh by the acts that move him (derive-gait in WALK's init). Looks are drawn from a
; stream of their own and the features from another, so dealing either changes no other draw in
; the town.
; ----------------------------------------------------------------------------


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

; The lameness at which he limps.
(define-const k-limping-lameness 0.3)

; His manner of moving now, named for its cause: drink, then a lame leg, then age.
(define-func body-gait (?h)
  (cond (case (and (has-attr ?h intoxication) (>= (attr ?h intoxication) k-staggering-intoxication))
              [k drunken-stagger])
        (case (>= (attr ?h lameness) k-limping-lameness)
              [k limping])
        (case (>= (attr ?h age) (from-age [k elderly]))
              [k shuffling])
        (else [k steady])))

(define-func derive-gait (?h)
  (bind (body-gait ?h) ?gait)
  (if (not (eq ?gait (attr ?h gait)))
      (then (set-attr ?h gait ?gait))))

; How fast each manner of moving takes him, as a share of a steady man's pace.
(define-table gait_pace
  (fields gait pace)
  (record [k steady]          1.0)
  (record [k shuffling]       0.75)
  (record [k limping]         0.6)
  (record [k drunken-stagger] 0.7))

; His stride, as a share of the town's: dealt at birth about 1, a woman's a little shorter; no two men
; walk alike.
(define-const k-stride-spread 0.12)

(define-const k-woman-stride 0.95)

(define-func deal-stride (?h ?gender)
  (bind (flip (eq ?gender [k female]) k-woman-stride 1.0) ?base)
  (set-attr ?h stride (* ?base (+ 1.0 (* k-stride-spread (- (+ (rng-unit) (rng-unit)) 1.0))))))

; (body-pace ?h) - how fast ?h's body takes him on foot now, as a share of the pace an act declares: his
; stride at the pace his manner of moving allows.
(define-func body-pace (?h)
  (bind (flip (has-attr ?h stride) (attr ?h stride) 1.0) ?stride)
  (bind (body-gait ?h) ?gait)
  (bind 1.0 ?allowed)
  (for-each-row gait_pace [/gait ?row-gait] [/pace ?row-pace]
    (if (eq ?row-gait ?gait) (then (bind ?row-pace ?allowed))))
  (* ?stride ?allowed))
