; ----------------------------------------------------------------------------
; human-shape - how big a human is and the shape of his face, body and hands, dealt once, when he
; is made. The size comes first and the shape is dealt to it (deal-shape), exactly as tall and
; heavy; height and girth are the words others see the size by. A child takes after his parents
; in size.
; ----------------------------------------------------------------------------

; The grown size of the town, by sex: centimetres, and the weight index in kilograms per square
; metre; the short, the tall, the thin and the fat are those beyond these.
(define-table size-odds
  (fields gender height-mean height-sigma short-below tall-from
          index-mean index-sigma thin-below fat-from)
  (record male   170.0 6.5 163.5 176.5 23.0 3.0 19.8 24.7)
  (record female 158.0 6.0 152.0 164.0 23.0 3.0 19.8 24.7))

(define-table ancestry-dist
  (fields value weight)
  (record european 1))

; How far from the mean of his sex a size may lie, in sigmas.
(define-const k-most-size-deviation 2.5)

; What is left to chance of a child's size, in sigmas: with k-trait-heritability from each parent
; the town stays as varied as it was.
(define-const k-child-size-sigma 0.9)

(define-const k-cm-per-metre 100.0)

(define-func weight-index (?cm ?kg)
  (/ ?kg (* (/ ?cm k-cm-per-metre) (/ ?cm k-cm-per-metre))))

(define-func weight-of-index (?cm ?index)
  (* ?index (/ ?cm k-cm-per-metre) (/ ?cm k-cm-per-metre)))

; How far from the mean of his sex a human is made, in sigmas: a parentless one by chance, a child
; after both his parents.
(define-func deal-size-deviation (?has-parents ?of-mother ?of-father)
  (clamp (flip ?has-parents
               (+ (* k-trait-heritability (+ ?of-mother ?of-father))
                  (sample-gaussian 0.0 k-child-size-sigma))
               (sample-gaussian 0.0 1.0))
         (- 0.0 k-most-size-deviation) k-most-size-deviation))

; How far ?h's height lies from the mean of his sex, in sigmas.
(define-func height-deviation (?h)
  (bind ?deviation 0.0)
  (for-each-row size-odds /(gender ?g) /(height-mean ?mean) /(height-sigma ?sigma)
    (if (eq ?g (attr ?h gender))
      (then (bind ?deviation (/ (- (attr ?h height-cm) ?mean) ?sigma)))))
  ?deviation)

; How far ?h's weight index lies from the mean of his sex, in sigmas.
(define-func index-deviation (?h)
  (bind ?deviation 0.0)
  (for-each-row size-odds /(gender ?g) /(index-mean ?mean) /(index-sigma ?sigma)
    (if (eq ?g (attr ?h gender))
      (then (bind ?deviation (/ (- (weight-index (attr ?h height-cm) (attr ?h weight-kg)) ?mean)
                                ?sigma)))))
  ?deviation)

; The words others see the size of ?h by.
(define-func name-size (?h)
  (attr ?h height-cm): ?cm
  (weight-index ?cm (attr ?h weight-kg)): ?index
  (for-each-row size-odds
      /(gender ?g) /(short-below ?short) /(tall-from ?tall) /(thin-below ?thin) /(fat-from ?fat)
    (if (eq ?g (attr ?h gender))
      (then
        (set-attr ?h height
          (cond (case (< ?cm ?short) short) (case (>= ?cm ?tall) tall) (else medium-height)))
        (set-attr ?h girth
          (cond (case (< ?index ?thin) thin) (case (>= ?index ?fat) fat) (else medium-girth)))))))

(define-func seed-size (?h ?gender ?mother ?father)
  (tolerate (and (substantial ?mother) (substantial ?father))): ?has-parents
  (deal-size-deviation ?has-parents
    (flip ?has-parents (height-deviation ?mother) 0.0)
    (flip ?has-parents (height-deviation ?father) 0.0)): ?taller
  (deal-size-deviation ?has-parents
    (flip ?has-parents (index-deviation ?mother) 0.0)
    (flip ?has-parents (index-deviation ?father) 0.0)): ?fuller
  (for-each-row size-odds
      /(gender ?g) /(height-mean ?hm) /(height-sigma ?hs) /(index-mean ?im) /(index-sigma ?is)
    (if (eq ?g ?gender)
      (then
        (+ ?hm (* ?taller ?hs)): ?cm
        (set-attr ?h height-cm ?cm)
        (set-attr ?h weight-kg (weight-of-index ?cm (+ ?im (* ?fuller ?is))))))))

; How old a face of ?years looks, 0 its youngest to 1 its oldest.
(define-func face-oldness (?years)
  (bind ?oldness 0.0)
  (for-each-row face-years /(young-until ?young) /(aging ?aging)
    (bind ?oldness (clamp (/ (- /float ?years ?young) ?aging) 0.0 1.0)))
  ?oldness)

; Gives ?h, whose sex, ancestry, size and birth-date are set, the body they make.
(define-func embody (?h)
  (rng-stream shape)
  (name-size ?h)
  (deal-shape ?h face-shape body-shape hand-shape (attr ?h gender) (attr ?h ancestry)
              (attr ?h height-cm) (attr ?h weight-kg)
              (face-oldness (age (attr ?h birth-date)))))

(define-func seed-build (?h ?gender ?mother ?father)
  (rng-stream shape)
  (set-attr ?h ancestry
    (inherit-trait ancestry @nothing (table-sample-weighted ancestry-dist value weight)
                   ?mother ?father))
  (seed-size ?h ?gender ?mother ?father))
