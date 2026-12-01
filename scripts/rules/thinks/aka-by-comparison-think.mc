; ----------------------------------------------------------------------------
; aka-by-comparison - a man @self holds no face for, against every man the one comparison cannot tell
; from him (identity plan R21): none of the values both are held to have refutes it, and enough agree.
; Three make it maybe that they are one man; four or more make it likely, but only when he alone fits -
; of several, each stays maybe. Once a day, over every such man at once: the comparison reads every man
; of his kind.
; ----------------------------------------------------------------------------


(think aka-by-comparison
  (cooldown 1 d try-once)
  (role ?object [k human] -{?object face ?}
    (when (neq ?object @self))
    (effects
      (bind (identity-candidates ?object k-aka-agreements-maybe) ?candidates)
      (bind (= (count ?candidates) 1) ?alone)
      (for-each ?man ?candidates
        (if (and (none {?object aka ?man /maybe}) (none {?man aka ?object /maybe}))
            (then
              (if (and ?alone (>= (identity-test ?object ?man) k-aka-agreements-likely))
                  (then (begin-belief {?object aka ?man /likely}))
                  (else (begin-belief {?object aka ?man /maybe})))))))))

; Agreements that make it maybe that two objects are one man.
(define-const k-aka-agreements-maybe 3)

; Agreements that make it likely, when he alone fits.
(define-const k-aka-agreements-likely 4)
