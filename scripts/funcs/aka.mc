; ----------------------------------------------------------------------------
; aka - that a man @self holds no face for is one he knows (Merlin docs/knowledge_and_terms.md 4.10): by the
; report that named him, as he is named, and by what is held of both, over the night. The two stay two
; objects; the belief says they are one man.
; ----------------------------------------------------------------------------

; review-identities (define-func /sleep) - every man @self holds no face for is weighed against the
; men he knows once a night: what he came to hold since a report may make it clear, and what he holds
; of both may now agree.
(define-func /sleep review-identities ()
  (for-each ?ri-man (objects-lacking human face)
    (link-by-report ?ri-man)
    (link-by-comparison ?ri-man)))

; (link-by-report ?object) - a man @self was told of is, likely, the one man of that name the teller
; stands in a bond with: "Tolliver", said by his mother, is her son Tolliver Testx.
(define-func link-by-report (?object)
  (if (unsubstantial (any {?object face|aka ? /maybe}))
      (then
        (bind ?man (reported-as ?object))
        (if (is-object ?man)
            (then (begin-belief {?object aka ?man /likely}))))))

; (link-by-comparison ?object) - every man the one comparison cannot tell from ?object: none of the
; values both are held to have refutes it, and enough agree. Three make it maybe that they are one man;
; four or more make it likely, but only when he alone fits - of several, each stays maybe.
(define-func link-by-comparison (?object)
  (bind ?candidates (identity-candidates ?object k-aka-agreements-maybe))
  (bind ?alone (= (count ?candidates) 1))
  (for-each ?man ?candidates
    (if (unlinked ?object ?man)
        (then
          (if (and ?alone (>= (identity-test ?object ?man) k-aka-agreements-likely))
              (then (begin-belief {?object aka ?man /likely}))
              (else (begin-belief {?object aka ?man /maybe})))))))

; (is-in-circle ?person ?reporter) - @self holds ?person in a bond to ?reporter, either way round.
(define-func is-in-circle (?person ?reporter)
  (or (substantial (any {?reporter relationship ?person}))
      (substantial (any {?person relationship ?reporter}))))

; (reported-as ?object) - the one man @self knows that the man ?object's reporter named could be: the
; only one of that name, or a fuller one, in the reporter's circle; of several there, the only one
; standing in every bond ?object does. @nothing when that is not clear.
(define-func reported-as (?object)
  (bind ?reporter (reporter ?object))
  (bind ?found @nothing)
  (bind ?count 0)
  (bind ?alike @nothing)
  (bind ?alike-count 0)
  (if (is-object ?reporter)
      (then
        (for-each ?candidate (namesakes ?object)
          (if (is-in-circle ?candidate ?reporter)
              (then
                (bind ?found ?candidate)
                (bind ?count (+ ?count 1))
                (if (ties-alike ?object ?candidate)
                    (then
                      (bind ?alike ?candidate)
                      (bind ?alike-count (+ ?alike-count 1)))))))))
  (cond (case (= ?count 1) ?found)
        (case (= ?alike-count 1) ?alike)
        (else @nothing)))

; (unlinked ?object ?man) - @self holds no aka between ?object and ?man, either way round.
(define-func unlinked (?object ?man)
  (and (none <maybe-aka ?object ?man>) (none <maybe-aka ?man ?object>)))

; Agreements that make it maybe that two objects are one man.
(define-const k-aka-agreements-maybe 3)

; Agreements that make it likely, when he alone fits.
(define-const k-aka-agreements-likely 4)
