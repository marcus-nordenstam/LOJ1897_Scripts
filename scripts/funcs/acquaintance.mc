; ----------------------------------------------------------------------------
; acquaintance - what getting to know a man is: asking his name and what he does
; (tasks/get-acquainted-task.mc), and having talked with him once both are known
; (thinks/classify/classify-acquaintance.mc).
; ----------------------------------------------------------------------------

; (job-known ?other) - @self knows what ?other does: the job he holds, or that he holds none.
(define-func job-known (?other)
  (or (substantial (any {?other job ?}))
      (substantial (any {?other /not job ?}))))

; (knows-name-and-job ?other) - @self knows ?other's name and what he does.
(define-func knows-name-and-job (?other)
  (and (substantial (any {?other name ?})) (job-known ?other)))

; (acquaint-inquiry ?other ?all) - the question @self asks ?other to get to know him: his name while
; it is unknown, else what he does; with ?all, every one of the two still unknown, in one line.
(define-func acquaint-inquiry (?other ?all)
  (bind (unsubstantial (any {?other name ?})) ?name-unknown)
  (bind (not (job-known ?other)) ?job-unknown)
  (cond (case (and ?all ?name-unknown ?job-unknown)
              (qs /utterable [] (any {?other /pres name}).target (any {?other /pres job}).target))
        (case ?name-unknown (qs /utterable [] (any {?other /pres name}).target))
        (else (qs /utterable [] (any {?other /pres job}).target))))

; (may-talk-with ?age ?other) - @self, ?age years old, and ?other are each of an age to talk with the
; other (talk-age-with). ?other's age is the years @self holds for him, else where the band he sees
; him in starts; a man whose age he knows nothing of is taken to be of age.
(define-func may-talk-with (?age ?other)
  (bind (any {?other age ?}) ?known-age)
  (bind (any {?other age-band ?}) ?seen-band)
  (bind (cond (case (is-belief ?known-age) ?known-age.target)
              (case (is-belief ?seen-band) (from-age ?seen-band.target))
              (else k-talk-age))
        ?other-age)
  (and (talk-age-with ?age (substantial (any {?other age-band [k juvenile|adolescent]})))
       (talk-age-with ?other-age (substantial (any {@self age-band [k juvenile|adolescent]})))))

; (talk-age-with ?years ?with-child) - a man ?years old is of an age to talk: from k-talk-age with
; anyone, and from k-child-talk-age with a child (?with-child).
(define-func talk-age-with (?years ?with-child)
  (or (>= ?years k-talk-age)
      (and (>= ?years k-child-talk-age) ?with-child)))
