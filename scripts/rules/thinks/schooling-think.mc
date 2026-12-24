; --- leave-primary: every primary pupil finishes at ~11 ----------------------
(think leave-primary
  (cooldown 1 m try-once)
  (rng-stream behaviour)

  ; Deterministic: @self, a primary pupil who has reached the leaving age, takes
  ; the basic-schooling credential (graduate-from-study mints its school-grades
  ; and ends the study). The credential then gates secondary
  ; enrollment; a non-continuer becomes apprenticeship-eligible. Monthly firing is
  ; idempotent - the first fire ends the study, so later months no-op. age -> (when).
  (belief {@self age ?age}
              {@self study primary-school-curriculum}

    (when (>= ?age 11))

    (effects
      (graduate-from-study)
      )))

; --- leave-secondary: a secondary pupil finishes at ~17 ----------------------
(think leave-secondary
  (cooldown 1 m try-once)
  (rng-stream behaviour)

  (belief {@self age ?age}
              {@self study secondary-school-curriculum}

    (when (>= ?age 17))

    (effects
      (graduate-from-study)
      )))

; --- graduate-university: a degree is taken at ~22 ---------------------------
(think graduate-university
  (cooldown 1 m try-once)
  (rng-stream behaviour)

  ; Any ongoing study at 22+ is a university degree (primary / secondary pupils
  ; are <18 and have already left). graduate-from-study mints the subject credential
  ; {@self school-grades <subject> <grade>} and an interest in the subject.
  (belief {@self age ?age}
              {@self study ?}

    (when (>= ?age 22))

    (effects
      (graduate-from-study)
      )))

(define-const k-school-band-low-edge 0.4)

(define-const k-school-band-high-edge 0.6)

; A trait value's band for the school-grades-table table: 0 low, 1 middle, 2 high.
(define-func school-band (?value)
  (cond (case (< ?value k-school-band-low-edge) 0)
        (case (> ?value k-school-band-high-edge) 2)
        (else 1)))

; The school-grades-table tier a studied curriculum belongs to: primary, secondary, or a university
; discipline (any academic field).
(define-func school-tier (?curriculum)
  (cond (case (is-a ?curriculum primary-school-curriculum) primary-school-curriculum)
        (case (is-a ?curriculum secondary-school-curriculum) secondary-school-curriculum)
        (else academic-field)))

; The letter grade @self leaves ?curriculum with, rolled against the school-grades-table row for its
; tier and his industriousness and intellect bands.
(define-func school-grade (?curriculum)
  (bind (school-band (pick (any /most-substantial {@self industriousness ?industriousness}) /(substantial-pick ?industriousness))) ?sg-industry)
  (bind (school-band (pick (any /most-substantial {@self intellect ?intellect}) /(substantial-pick ?intellect))) ?sg-intellect)
  (table-match school-grades-table tier (school-tier ?curriculum) industry ?sg-industry intellect ?sg-intellect
               a ?sg-a b ?sg-b c ?sg-c d ?sg-d f ?sg-f)
  (bind (random-int 1 (+ ?sg-a ?sg-b ?sg-c ?sg-d ?sg-f)) ?sg-roll)
  (cond (case (<= ?sg-roll ?sg-a) A)
        (case (<= ?sg-roll (+ ?sg-a ?sg-b)) B)
        (case (<= ?sg-roll (+ ?sg-a ?sg-b ?sg-c)) C)
        (case (<= ?sg-roll (+ ?sg-a ?sg-b ?sg-c ?sg-d)) D)
        (else F)))

; graduate-from-study - end each ongoing {@self study <curriculum>} (unforgettable, so the
; schooling years survive as history) and mint the {@self school-grades <curriculum> <grade>}
; credential. A university discipline also kindles a standing interest. No-op when not enrolled.
(define-func graduate-from-study ()
  (for-each ?study (every {@self study ?})
    (bind ?study.target ?curriculum)
    (if (is-kind ?curriculum)
        (then
          (end-belief {@self study ?curriculum} /(salience unforgettable))
          (begin-belief {@self school-grades ?curriculum (school-grade ?curriculum)})
          (if (= (school-tier ?curriculum) academic-field)
              (then (begin-belief {@self interest ?curriculum})))))))
