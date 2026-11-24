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

; WHAT @self WONDERS OF WHO A MAN IS (R14, R31). Of a man he knows only from lines (reported): his
; name when he has none, "what is his name?" - {?man name ?}; the rest of it when it is part of a name
; and a fuller one would tell apart the men it could be, "Tom who?" - {?man name >[n Tom]}; else, when
; those men are several and no fuller name tells them apart, or a full name several men answer to,
; who he is, "which Tom?" - the man himself. A full name at most one man answers to tells him. Of a
; man he knows by his face whose name another's face contests (R12), his true name. A man wondered
; about once is not wondered about again: the ended wonder is the memory of it.

; (wondered-ever ?man) - @self wonders, or has wondered, who ?man is.
(define-func wondered-ever (?man)
  (bind @false ?ever)
  (for-each ?wonder (every {@self wonder ? /ever})
    (if (eq (whom-asked ?wonder.target) ?man)
        (then (bind @true ?ever) (break))))
  ?ever)

; (held-namesakes ?man) - how many men @self holds, not known from lines alone, ?man's name could be.
(define-func held-namesakes (?man)
  (bind 0 ?count)
  (for-each ?other (namesakes ?man)
    (if (not (reported ?other))
        (then (bind (+ ?count 1) ?count))))
  ?count)

; (name-of ?man) - the name @self holds ?man by, or @nothing.
(define-func name-of (?man)
  (bind (any {?man name ?}) ?named)
  (flip (is-belief ?named) ?named.target @nothing))

; (names-tell-apart ?man) - every man @self holds, not known from lines alone, that ?man's name could
; be holds a fuller name of his own, no two the same: completing it tells which he is.
(define-func names-tell-apart (?man)
  (bind (name-of ?man) ?name)
  (bind @true ?apart)
  (for-each ?other (namesakes ?man)
    (if (not (reported ?other))
        (then
          (bind (name-of ?other) ?other-name)
          (bind 0 ?alike)
          (for-each ?third (namesakes ?man)
            (if (and (not (reported ?third)) (eq (name-of ?third) ?other-name))
                (then (bind (+ ?alike 1) ?alike))))
          (if (or (unsubstantial ?other-name) (eq ?other-name ?name) (> ?alike 1))
              (then (bind @false ?apart))))))
  ?apart)

; (wonder-identity ?man) - @self, knowing ?man only from lines, wonders what tells who he is.
(define-func wonder-identity (?man)
  (if (and (is-object ?man) (reported ?man) (is-a ?man [k human]) (not (wondered-ever ?man)))
      (then
        (bind (name-of ?man) ?name)
        (bind (full-named ?man) ?full)
        (bind (rest-of-name ?man) ?rest)
        (cond (case (unsubstantial ?name) (begin-belief {@self wonder {?man name ?}}))
              (case (and (not ?full) (names-tell-apart ?man)) (begin-belief {@self wonder ?rest}))
              (case (or (not ?full) (> (held-namesakes ?man) 1)) (begin-belief {@self wonder ?man}))))))

; (wonder-true-name ?man) - @self, knowing ?man by his face, holds his name only at maybe: another
; man's face contests it (R12), and he wonders which name is his.
(define-func wonder-true-name (?man)
  (if (and (not (reported ?man)) (not (wondered-ever ?man)))
      (then (begin-belief {@self wonder {?man name ?}}))))

; (identity-settled ?wonder) - what ?wonder asked of who a man is needs no answer now: the man himself
; asked after is known by more than lines - reconciled into one seen - or the name asked for is held.
(define-func identity-settled (?wonder)
  (bind ?wonder.target ?asked)
  (if (is-object ?asked)
      (then (not (reported ?asked)))
      (else (substantial (any ?asked)))))

; (end-settled-wonders) - every wonder @self holds of who a man is that needs no answer now ends. The
; name that answers one may land on the reconciliation-absorbed side, and the wonder then asks of the
; survivor.
(define-func end-settled-wonders ()
  (for-each ?wonder (every {@self wonder ?})
    (if (and (is-object (whom-asked ?wonder.target)) (identity-settled ?wonder))
        (then (end-belief ?wonder)))))

; (answer-identity ?SAY ?man ?talk) - the answer ?SAY to what @self asked of who ?man is, taken as
; what tells him apart (adopt-identity): the question is answered, however that then settles him.
(define-func answer-identity (?SAY ?man ?talk)
  (bind (adopt-identity ?SAY ?man ?talk) ?out)
  (if (or (is-belief ?out) (and (is-list ?out) (not (empty ?out))))
      (then
        (for-each ?wonder (every {@self wonder ?})
          (if (eq (whom-asked ?wonder.target) ?man)
              (then (end-belief ?wonder))))))
  ?out)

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
