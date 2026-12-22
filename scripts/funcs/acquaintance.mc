; ----------------------------------------------------------------------------
; acquaintance - what getting to know a man is: asking his name and what he does
; (tasks/get-acquainted-task.mc), and knowing enough of who he is, seen or told
; (knowing; thinks/classify/classify-acquaintance.mc). A face seen often is familiar, which is not
; knowing him (familiar).
; ----------------------------------------------------------------------------

; (knowing ?other) - how much @self holds of who ?other is: each present state of his that a man
; tells one getting to know him (self-disclosable) at k-knowing-disclosed-weight, each other present
; state at k-knowing-state-weight; his acts count for nothing, since seeing what a man does is
; familiarity's.
(define-func knowing (?other)
  (bind 0 ?states)
  (for-each ?held (every {?other ? ?})
    (if (not (is-act ?held)) (then (bind (+ ?states 1) ?states))))
  (bind (count (every {?other (flag-labels self-disclosable) ?})) ?disclosed)
  (+ (* /float k-knowing-disclosed-weight ?disclosed) (* /float k-knowing-state-weight (- ?states ?disclosed))))

; (familiar ?other) - @self knows ?other's face: he has seen him on k-familiar-days days or more, the
; last within k-familiar-lapse-days.
(define-func familiar (?other)
  (>= (familiarity ?other k-familiar-lapse-days) k-familiar-days))

; (job-known ?other) - @self knows what ?other does: the job he holds, or that he holds none.
(define-func job-known (?other)
  (or (substantial (any {?other job ?}))
      (substantial (any {?other /not job ?}))))

; (interests-asked ?other) - @self has asked ?other what he likes to do and had his answer: an
; interest of his, or that he does not know (adopt-not-knowing, funcs/speech.mc).
(define-func interests-asked (?other)
  (or (substantial (any {?other interest ?}))
      (knows /not ?other {?other interest ?})))

; (knows-name-job-interests ?other) - @self knows ?other's name and what he does, and has asked what
; he likes to do.
(define-func knows-name-job-interests (?other)
  (and (substantial (any {?other name ?})) (job-known ?other) (interests-asked ?other)))

; (acquaint-inquiry ?other ?all) - the question @self asks ?other to get to know him: his name while
; it is unknown, else what he does, else what he likes to do; with ?all, every one of the three still
; unknown, in one line.
(define-func acquaint-inquiry (?other ?all)
  (bind (unsubstantial (any {?other name ?})) ?name-unknown)
  (bind (not (job-known ?other)) ?job-unknown)
  (cond (case (and ?all ?name-unknown ?job-unknown)
              (qs /utterable (any /most-substantial {?other /pres name}).target (any /most-substantial {?other /pres job}).target
                  (any /most-substantial {?other /pres interest}).target))
        (case ?name-unknown (qs /utterable (any /most-substantial {?other /pres name}).target))
        (case ?job-unknown (qs /utterable (any /most-substantial {?other /pres job}).target))
        (else (qs /utterable (any /most-substantial {?other /pres interest}).target))))

; (may-talk-with ?age ?other) - @self, ?age years old, and ?other are both k-talk-min-age or older:
; ?other's age is the years @self holds for him, and while he holds none, anyone he does not see as
; an infant.
(define-func may-talk-with (?age ?other)
  (bind (any /most-substantial {?other age ?}) ?known-age)
  (and (>= ?age k-talk-min-age)
       (or (and (is-belief ?known-age) (>= ?known-age.target k-talk-min-age))
           (and (not (is-belief ?known-age)) (unsubstantial (any <an-infant ?other>))))))
