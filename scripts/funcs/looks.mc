; ----------------------------------------------------------------------------
; looks - a man's hair, facial hair, nose, lameness and gait. His hair's colour is inherited
; (human-traits.mc); its length and style and his nose are dealt at birth, his facial hair when he
; comes of age, and his hair thins with his years (age-looks, at each age stamp); lameness is dealt
; at birth; his gait is derived from the causes of each manner at every age stamp, his first among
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
(define-func derive-gait (?h)
  (bind (cond (case (and (has-attr ?h intoxication) (>= (attr ?h intoxication) k-staggering-intoxication))
                    [k drunken-stagger])
              (case (>= (attr ?h lameness) k-limping-lameness)
                    [k limping])
              (case (>= (attr ?h age) (from-age [k elderly]))
                    [k shuffling])
              (else [k steady]))
        ?gait)
  (if (not (eq ?gait (attr ?h gait)))
      (then (set-attr ?h gait ?gait))))
