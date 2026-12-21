; ----------------------------------------------------------------------------
; aka-by-comparison - a man @self holds no face for, against every man the one comparison cannot tell
; from him (identity plan R21): none of the values both are held to have refutes it, and enough agree.
; Three make it maybe that they are one man; four or more make it likely, but only when he alone fits -
; of several, each stays maybe. Once a day, over the k-aka-daily-comparisons such men with the most such
; men not yet linked to them (unlinked-candidates): the comparison reads every man of his kind.
; ----------------------------------------------------------------------------


(think aka-by-comparison
  (cooldown 1 d try-once)
  (for-each-role ?object ^human -{?object face ?} (neq ?object @self)
                 (top k-aka-daily-comparisons (score (unlinked-candidates ?object)))
    (effects
      (bind (identity-candidates ?object k-aka-agreements-maybe) ?candidates)
      (bind (= (count ?candidates) 1) ?alone)
      (for-each ?man ?candidates
        (if (unlinked ?object ?man)
            (then
              (if (and ?alone (>= (identity-test ?object ?man) k-aka-agreements-likely))
                  (then (begin-belief {?object aka ?man /likely}))
                  (else (begin-belief {?object aka ?man /maybe})))))))))

; (unlinked ?object ?man) - @self holds no aka between ?object and ?man, either way round.
(define-func unlinked (?object ?man)
  (and (none {?object aka ?man /maybe}) (none {?man aka ?object /maybe})))

; (unlinked-candidates ?object) - how many of the men the comparison cannot tell from ?object @self has
; not yet linked to him.
(define-func unlinked-candidates (?object)
  (bind 0.0 ?uc-count)
  (for-each ?uc-man (identity-candidates ?object k-aka-agreements-maybe)
    (if (unlinked ?object ?uc-man)
        (then (bind (+ ?uc-count 1.0) ?uc-count))))
  ?uc-count)

; Agreements that make it maybe that two objects are one man.
(define-const k-aka-agreements-maybe 3)

; The most faceless men one day's comparisons take up.
(define-const k-aka-daily-comparisons 8)

; Agreements that make it likely, when he alone fits.
(define-const k-aka-agreements-likely 4)
