; ----------------------------------------------------------------------------
; aka-by-report - a man @self was told of and holds no face for is, likely, the one man of that name
; the teller stands in a bond with: "Tolliver", said by his mother, is her son Tolliver Testx. Of
; several such, the one standing in every bond the reported man does ("my brother" of a woman with a
; brother and a friend of one name). The two stay two objects; the belief says they are one man
; (identity plan R17, R30). Once a day, over every man held with no face at once: whether he was
; reported at all is read through a func no write keeps current.
; ----------------------------------------------------------------------------

(think aka-by-report
  (cooldown 1 d try-once)
  (role ?object ^human -{?object face|aka ? /maybe}
    (when (is-object (reported-as ?object)))
    (bind (reported-as ?object) ?man)
    (effects (begin-belief {?object aka ?man /likely}))))

; (is-in-circle ?person ?reporter) - @self holds ?person in a bond to ?reporter, either way round.
(define-func is-in-circle (?person ?reporter)
  (or (substantial (any {?reporter relationship ?person}))
      (substantial (any {?person relationship ?reporter}))))

; (reported-as ?object) - the one man @self knows that the man ?object's reporter named could be: the
; only one of that name, or a fuller one, in the reporter's circle; of several there, the only one
; standing in every bond ?object does. @nothing when that is not clear. Asked again once a day.
(define-func /recheck k-aka-report-recheck-seconds reported-as (?object)
  (bind (reporter ?object) ?reporter)
  (bind @nothing ?found)
  (bind 0 ?count)
  (bind @nothing ?alike)
  (bind 0 ?alike-count)
  (if (is-object ?reporter)
      (then
        (for-each ?candidate (namesakes ?object)
          (if (is-in-circle ?candidate ?reporter)
              (then
                (bind ?candidate ?found)
                (bind (+ ?count 1) ?count)
                (if (ties-alike ?object ?candidate)
                    (then
                      (bind ?candidate ?alike)
                      (bind (+ ?alike-count 1) ?alike-count))))))))
  (cond (case (= ?count 1) ?found)
        (case (= ?alike-count 1) ?alike)
        (else @nothing)))

; How long a man the reports left unclear waits before @self weighs them again: a day.
(define-const k-aka-report-recheck-seconds 86400)
