; ----------------------------------------------------------------------------
; aka-refuted - the belief that two objects are one man ends once @self holds what excludes it
; (identity plan R15, R21, R27): a value both are held to have refutes it; @self sees both at once; or
; one is held dead and @self sees the other alive. Any other alibi is reasoning of its own.
; One activation per man @self holds such beliefs about, however many men he may be.
; ----------------------------------------------------------------------------

(think aka-refuted
  (role ?object {?object aka ? /maybe}
    (when (poll (holds-excluded-aka ?object)))
    (effects
      (for-each ?aka (every {?object aka ? /maybe})
        (if (aka-excluded ?object ?aka.target)
            (then (end-belief ?aka)))))))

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
