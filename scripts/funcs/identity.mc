; ----------------------------------------------------------------------------
; identity - the evidence short of an anchor that a man @self holds no face for is one he knows
; (identity plan R17, R30): what it is is read here, and the aka thinks believe it.
; ----------------------------------------------------------------------------

; (in-circle-of ?person ?reporter) - @self holds ?person in a bond to ?reporter, either way round.
(define-func in-circle-of (?person ?reporter)
  (or (substantial (any {?reporter (closeness-labels acquaintance) ?person}))
      (substantial (any {?person (closeness-labels acquaintance) ?reporter}))))

; (aka-excluded ?object ?man) - @self holds what excludes that ?object is ?man: a value both are held to have
; refutes it; @self sees both at once; or one is held dead and @self sees the other.
(define-func aka-excluded (?object ?man)
  (or (identity-refuted ?object ?man)
      (and (in-sight ?object) (in-sight ?man))
      (and (substantial (any {?object condition [k dead]})) (in-sight ?man))
      (and (substantial (any {?man condition [k dead]})) (in-sight ?object))))

; (holds-excluded-aka ?object) - one of the men @self believes ?object may be is excluded.
(define-func holds-excluded-aka (?object)
  (bind @false ?excluded)
  (for-each ?aka (every {?object aka ? /maybe})
    (if (aka-excluded ?object ?aka.target)
        (then (bind @true ?excluded) (break))))
  ?excluded)

; (reported-as ?object) - the one man @self knows that the man ?object's reporter named could be: the
; only one of that name, or a fuller one, in the reporter's circle; of several there, the only one
; standing in every bond ?object does. @nothing when that is not clear.
(define-func reported-as (?object)
  (bind (reporter ?object) ?reporter)
  (bind @nothing ?found)
  (bind 0 ?count)
  (bind @nothing ?alike)
  (bind 0 ?alike-count)
  (if (is-object ?reporter)
      (then
        (for-each ?candidate (namesakes ?object)
          (if (in-circle-of ?candidate ?reporter)
              (then
                (bind ?candidate ?found)
                (bind (+ ?count 1) ?count)
                (if (bonds-alike ?object ?candidate)
                    (then
                      (bind ?candidate ?alike)
                      (bind (+ ?alike-count 1) ?alike-count))))))))
  (cond (case (= ?count 1) ?found)
        (case (= ?alike-count 1) ?alike)
        (else @nothing)))
