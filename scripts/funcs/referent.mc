; WHICH OBJECT A NAME OR AN ADDRESS MEANS to @self (Merlin docs/plans/resolver_plan.md, section 3): the
; engine gathers the objects he holds by it, at the kinds of the field it stands in, and asks here. Neither
; the one who says it nor the one it is said to is the third person it means; one known only from lines
; stands aside while anyone else answers to it. A name only one man the talk mentioned goes by means him,
; however many more @self holds by it ("Walter", the talk having named Walter Pike; Marcus 2026-12-10). Of
; several, each tier picks one or none: the one the talk mentioned, else another talk of the speaker's; the one bonded to the speaker; the one standing where
; @self stands; the ones named exactly so; @self himself; the one man several are. None left: a question
; means nothing, a statement a new one - the fragment the talk left of the name when it named one.

; (referent ?said ?candidates ?asserts ?speaker ?addressee ?discourse ?line) - the object the name or
; address ?said means of the ?candidates @self holds by it, said in the line ?line (?asserts: a statement).
(define-func /resolve (referent ?said ?candidates ?asserts ?speaker ?addressee ?discourse ?line)
  (bind ?named @nothing)
  (bind ?talk (cond (case (is-object ?discourse) ?discourse)
                    (case (is-object ?speaker) (shared-talk ?speaker))
                    (else @nothing)))
  (if (and (is-object ?talk) (not (is-address ?said)))
      (then (bind ?named (referent-named-in ?said ?talk ?speaker ?addressee))))
  (cond (case (is-object ?named) (referent-bound ?named ?said ?asserts ?speaker ?discourse ?line))
        (else (referent-held ?said ?candidates ?asserts ?speaker ?addressee ?discourse ?line))))

; (referent-held ?said ?candidates ?asserts ?speaker ?addressee ?discourse ?line) - what ?said means of the
; ?candidates @self holds by it, tier by tier, when the talk names no one man by it.
(define-func (referent-held ?said ?candidates ?asserts ?speaker ?addressee ?discourse ?line)
  (bind ?left (referent-standing ?candidates ?speaker ?addressee))
  (bind ?contested (> (count ?left) 1))
  (bind ?meant @nothing)
  (bind ?cleared @false)
  (bind ?circle @false)
  (bind ?mine @false)
  (if ?contested
      (then
        (bind ?discussed (referent-discussed ?left ?speaker ?discourse))
        (cond (case (= (count ?discussed) 1) (bind ?meant (head ?discussed)))
              (case (> (count ?discussed) 1) (bind ?cleared @true))
              (else
                (bind ?bonded (referent-bonded ?left ?speaker))
                (cond (case (= (count ?bonded) 1) (bind ?meant (head ?bonded)))
                      (case (> (count ?bonded) 1) (bind ?cleared @true) (bind ?circle @true)))))))
  (if ?cleared (then (bind ?left [])))
  (if (and ?contested (not ?cleared) (unsubstantial ?meant))
      (then
        (bind ?present (referent-present ?left))
        (cond (case (= (count ?present) 1) (bind ?meant (head ?present)))
              (else
                (bind ?left (exactly-named ?left ?said))
                (bind ?exact (count ?left))
                (if (> ?exact 1)
                    (then
                      (bind ?mine (and (in-list ?left @self) (referent-mine ?said)))
                      (if (not ?mine) (then (bind ?meant (reconciliation-survivor-of ?left))))))))))
  (cond (case ?mine @self)
        (case (is-object ?meant) (referent-bound ?meant ?said ?asserts ?speaker ?discourse ?line))
        (case (= (count ?left) 1) (referent-bound (head ?left) ?said ?asserts ?speaker ?discourse ?line))
        (case (not ?asserts) @fail)
        (else (referent-new ?said ?speaker ?discourse ?line ?circle))))

; (referent-standing ?candidates ?speaker ?addressee) - the ?candidates the line can mean: neither whom it is
; said between, and none known only from lines while another answers.
(define-func (referent-standing ?candidates ?speaker ?addressee)
  (bind ?others [])
  (for-each ?candidate ?candidates
    (if (and (neq ?candidate ?speaker) (neq ?candidate ?addressee))
        (then (bind ?others (concat ?others ?candidate)))))
  (bind ?held [])
  (for-each ?candidate ?others
    (if (not (reported ?candidate)) (then (bind ?held (concat ?held ?candidate)))))
  (cond (case (empty ?held) ?others) (else ?held)))

; (referent-named-in ?said ?discourse ?speaker ?addressee) - the one man, neither whom the line is said
; between, the talk ?discourse mentioned who goes by the name ?said, whole or a part of his; @nothing when
; none or several do.
(define-func (referent-named-in ?said ?discourse ?speaker ?addressee)
  (bind ?found [])
  (for-each ?mention (bb-read-keys ?discourse bbk-mention)
    (if (and (is-object ?mention) (neq ?mention ?speaker) (neq ?mention ?addressee))
        (then
          (bind ?held (name ?mention))
          (if (and (substantial ?held) (matches ?held ?said)) (then (bind ?found (concat ?found ?mention)))))))
  (cond (case (= (count ?found) 1) (head ?found)) (else @nothing)))

; (referent-mentioned-in ?talk ?candidates) - the ?candidates the talk ?talk has mentioned.
(define-func (referent-mentioned-in ?talk ?candidates)
  (bind ?found [])
  (for-each ?mention (bb-read-keys ?talk bbk-mention)
    (if (in-list ?candidates ?mention) (then (bind ?found (concat ?found ?mention)))))
  ?found)

; (referent-discussed ?candidates ?speaker ?discourse) - the ?candidates the talk ?discourse mentioned, else
; those the newest other talk ?speaker took part in that mentions any of them mentioned.
(define-func (referent-discussed ?candidates ?speaker ?discourse)
  (bind ?found [])
  (if (is-object ?discourse) (then (bind ?found (referent-mentioned-in ?discourse ?candidates))))
  (if (and (empty ?found) (is-object ?speaker))
      (then
        (for-each ?talk (talks-of ?speaker)
          (if (neq ?talk ?discourse)
              (then
                (bind ?found (referent-mentioned-in ?talk ?candidates))
                (if (not (empty ?found)) (then (break))))))))
  ?found)

; (referent-bonded ?candidates ?speaker) - the ?candidates @self holds ?speaker bonded to.
(define-func (referent-bonded ?candidates ?speaker)
  (bind ?found [])
  (if (is-object ?speaker)
      (then
        (for-each ?other (tied ?speaker)
          (if (in-list ?candidates ?other) (then (bind ?found (concat ?found ?other)))))))
  ?found)

; (referent-present ?candidates) - the ?candidates but @self he holds to stand in the space he stands in.
(define-func (referent-present ?candidates)
  (bind ?here (space-of @self))
  (bind ?found [])
  (if (is-object ?here)
      (then
        (for-each ?candidate ?candidates
          (if (and (neq ?candidate @self) (eq (space-of ?candidate) ?here))
              (then (bind ?found (concat ?found ?candidate)))))))
  ?found)

; (referent-mine ?said) - ?said is @self's own name, or address, exactly.
(define-func (referent-mine ?said)
  (eq (cond (case (is-address ?said) (address @self)) (else (name @self))) ?said))

; (referent-fragment ?said ?discourse ?bound) - the one unperceived man other than ?bound the talk ?discourse
; mentioned by a name ?said completes ("John", then "John Walker"); @nothing when none or several are.
(define-func (referent-fragment ?said ?discourse ?bound)
  (bind ?found [])
  (for-each ?mention (bb-read-keys ?discourse bbk-mention)
    (if (and (is-object ?mention) (neq ?mention ?bound))
        (then
          (bind ?held (name ?mention))
          (if (and (substantial ?held) (neq ?held ?said) (matches ?said ?held) (not (perceived ?mention)))
              (then (bind ?found (concat ?found ?mention)))))))
  (cond (case (= (count ?found) 1) (head ?found)) (else @nothing)))

; (referent-noted ?object ?asserts ?speaker ?line) - ?object, one more line ?line its source when it is known
; only from lines and the line asserts it.
(define-func (referent-noted ?object ?asserts ?speaker ?line)
  (if (and ?asserts (is-object ?speaker) (is-belief ?line) (reported ?object))
      (then (note-report ?object ?line)))
  ?object)

; (referent-bound ?object ?said ?asserts ?speaker ?discourse ?line) - ?object, the one ?said means: a fuller
; name a statement binds completes the fragment of it the talk left, which may then be him.
(define-func (referent-bound ?object ?said ?asserts ?speaker ?discourse ?line)
  (if (and ?asserts (is-object ?discourse) (not (is-address ?said)) (neq ?object @self) (not (reported ?object)))
      (then
        (bind ?fragment (referent-fragment ?said ?discourse ?object))
        (if (and (is-object ?fragment) (is-object (take-name ?fragment ?said)))
            (then (try-reconcile ?fragment)))))
  (referent-noted ?object ?asserts ?speaker ?line))

; (referent-new ?said ?speaker ?discourse ?line ?circle) - what a statement's ?said means when
; nothing held is meant: the fragment of it the talk left, else a new one, reported in the line a speaker
; said, and armed at once when several were in the speaker's own circle.
(define-func (referent-new ?said ?speaker ?discourse ?line ?circle)
  (bind ?fragment @nothing)
  (if (and (is-object ?discourse) (not (is-address ?said)))
      (then (bind ?fragment (referent-fragment ?said ?discourse @nothing))))
  (cond (case (and (is-object ?fragment) (is-object (take-name ?fragment ?said)))
          (referent-noted ?fragment @true ?speaker ?line))
        (else
          (bind ?minted (mint-referent ?said))
          (if (and (is-object ?minted) (is-object ?speaker) (is-belief ?line))
              (then (note-report ?minted ?line)))
          (if (and (is-object ?minted) ?circle) (then (set-reconcilable ?minted @true)))
          ?minted)))
