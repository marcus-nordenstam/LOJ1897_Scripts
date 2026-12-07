; ----------------------------------------------------------------------------
; acquaintance - what getting to know a man is: asking his name and what he does
; (tasks/get-acquainted-task.mc), and having talked with him once both are known
; (thinks/classify/classify-acquaintance.mc).
; ----------------------------------------------------------------------------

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
              (qs /utterable (any {?other /pres name}).target (any {?other /pres job}).target
                  (any {?other /pres interest}).target))
        (case ?name-unknown (qs /utterable (any {?other /pres name}).target))
        (case ?job-unknown (qs /utterable (any {?other /pres job}).target))
        (else (qs /utterable (any {?other /pres interest}).target))))

; (may-talk-with ?age ?other) - @self, ?age years old, and ?other are both k-talk-min-age or older:
; ?other's age is the years @self holds for him, and while he holds none, anyone he does not see as
; an infant.
(define-func may-talk-with (?age ?other)
  (bind (any {?other age ?}) ?known-age)
  (and (>= ?age k-talk-min-age)
       (or (and (is-belief ?known-age) (>= ?known-age.target k-talk-min-age))
           (and (not (is-belief ?known-age)) (unsubstantial (any {?other age-band [k infant]}))))))
