; ----------------------------------------------------------------------------
; identity - the evidence short of an anchor that a man @self holds no face for is one he knows
; (Merlin docs/knowledge_and_terms.md 4.10): what it is is read here, and the aka thinks believe it.
; ----------------------------------------------------------------------------

; WHAT @self WONDERS OF WHO A MAN IS (R14, R31). Of a man he knows only from lines (reported): his
; name when he has none, "what is his name?" - {?man name ?}; the rest of it when it is part of a name
; and a fuller one would tell apart the men it could be, "Tom who?" - {?man name >[n Tom]}; else who he
; is - the man himself - asked "which Tom?" of a name several men he holds could be, and "who is Tom
; Hale?" of a full name none answers to, of a man held in no bond and no job (what-inquiry,
; funcs/talk.mc). A full name exactly one man he holds answers to tells him, as a bond or a job does. Of a man he knows by his face whose name another's face contests (R12),
; his true name. A man wondered about once is not wondered about again: the ended wonder is the memory
; of it.

; (wondered-ever ?man) - @self wonders, or has wondered, who ?man is.
(define-func wondered-ever (?man)
  (bind ?ever (substantial (any {@self wonder ? /ever} (where (eq (whom-asked @o.target) ?man)))))
  ?ever)

; (held-namesakes ?man) - how many men @self holds, not known from lines alone, ?man's name could be.
(define-func held-namesakes (?man)
  (bind ?count 0)
  (for-each ?other (namesakes ?man)
    (if (not (reported ?other))
        (then (bind ?count (+ ?count 1)))))
  ?count)

; (held-name ?man) - the name @self holds ?man by, or @nothing.
(define-func held-name (?man)
  (bind ?named (any /most-substantial {?man name ?}))
  (flip (is-belief ?named) ?named.target @nothing))

; (names-tell-apart ?man) - every man @self holds, not known from lines alone, that ?man's name could
; be holds a fuller name of his own, no two the same: completing it tells which he is.
(define-func names-tell-apart (?man)
  (bind ?name (held-name ?man))
  (bind ?apart @true)
  (for-each ?other (namesakes ?man)
    (if (not (reported ?other))
        (then
          (bind ?other-name (held-name ?other))
          (bind ?alike 0)
          (for-each ?third (namesakes ?man)
            (if (and (not (reported ?third)) (eq (held-name ?third) ?other-name))
                (then (bind ?alike (+ ?alike 1)))))
          (if (or (unsubstantial ?other-name) (eq ?other-name ?name) (> ?alike 1))
              (then (bind ?apart @false))))))
  ?apart)

; (wonder-identity ?man) - @self, knowing ?man only from lines, wonders what tells who he is.
(define-func wonder-identity (?man)
  (if (and (is-object ?man) (reported ?man) (is-a ?man human) (not (wondered-ever ?man)))
      (then
        (bind ?name (held-name ?man))
        (bind ?full (full-named ?man))
        (bind ?rest (rest-of-name ?man))
        (bind ?held (held-namesakes ?man))
        (cond (case (unsubstantial ?name) (begin-belief {@self wonder {?man name ?}}))
              (case (and (not ?full) (names-tell-apart ?man)) (begin-belief {@self wonder ?rest}))
              (case (or (not ?full) (> ?held 1)) (begin-belief {@self wonder ?man}))
              (case (and (= ?held 0) (not (placed-socially ?man))) (begin-belief {@self wonder ?man}))))))

; (told-of-only ?man) - @self knows the man ?man only from what he was told of him: never seen, and held in
; no job or bond (placed-socially) - "Thomas Baker", a name a line gave him.
(define-func told-of-only (?man)
  (and (is-object ?man) (reported ?man) (not (placed-socially ?man))))

; (placed-socially ?man) - @self holds ?man in a job, or in a bond beyond the acquaintance hearing of
; him gave @self (absorb-heard-fact, funcs/speech.mc).
(define-func placed-socially (?man)
  (or (substantial (any {?man job|relationship ?}))
      (substantial (any {? relationship ?man} (where (not (and (eq @o.subject @self) (eq @o.label acquaintance))))))))

; (answer-identity ?SAY ?man ?talk) - the answer ?SAY to what @self asked of who ?man is, taken as
; what tells him apart or introduces him (adopt-identity; a statement of him was adopted on hearing):
; the question is answered, however that then settles him, unless the answer was "I don't know".
(define-func answer-identity (?SAY ?man ?talk)
  (bind ?out (adopt-identity ?SAY ?man ?talk))
  (if (not (matches ?SAY.target (msg @unknown)))
      (then
        (for-each ?wonder (every {@self wonder ?})
          (if (eq (whom-asked ?wonder.target) ?man)
              (then (end-belief ?wonder))))))
  ?out)
