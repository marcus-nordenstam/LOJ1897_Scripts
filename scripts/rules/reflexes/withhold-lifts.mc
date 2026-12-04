; ----------------------------------------------------------------------------
; withhold-lifts (reflex) - a man who would not tell @self something did so at how close they were:
; once @self holds him a friend or closer, or comes to hold him kin or family, what he withheld may be
; asked of him again.
; ----------------------------------------------------------------------------

(reflex {@self (labels-named-under [k friend-ties]) ?who}:?bond
  (when (and (dirty-born) (neq ?who @self)))
  (effects (lift-withheld ?who)))

(reflex {@self (labels-under [k kin-group] [k immediate-family-group]) ?who}:?bond
  (when (and (dirty-born) (neq ?who @self)))
  (effects (lift-withheld ?who)))

; (lift-withheld ?who) - what ?who withheld from @self may be asked of him again.
(define-func lift-withheld (?who)
  (for-each ?withheld (every {?who withhold ? @self})
    (end-belief ?withheld)))
