; The condition of held terms, the first arg of their consequence.
(define-func terms-condition (?terms)
  (nth 1 ?terms.auxiliary))

; Standing terms have no deadline: time never lapses them and carrying them out never spends them.
(define-func standing-terms (?terms)
  (eq (nth 3 ?terms.auxiliary) @ongoing))

; The first of ?meeting, the beliefs a presence condition found, that the outcome has not yet
; answered, @fail when none.
(define-func unanswered-met (?meeting ?outcome)
  (bind @fail ?unanswered)
  (for-each ?met ?meeting
    (if (and (unsubstantial ?unanswered) (none {@self intent ?outcome /succ /caused_by ?met /ever}))
        (then (bind ?met ?unanswered))))
  ?unanswered)
