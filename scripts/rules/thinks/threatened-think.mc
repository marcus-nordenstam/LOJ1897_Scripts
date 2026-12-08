; ----------------------------------------------------------------------------
; threatened - a man stands in fear of another while that man holds a threat over him: terms told him
; ({?maker terms @self (consequence <condition> <outcome> <deadline>)}) whose outcome is a loss to
; him (terms-loss, funcs/terms.mc). He fears the maker as heavily as he reckons the loss, and is angry
; at him for the freedom taken; both are held, caused by the threat, while it stands, and close when
; it ends (reflexes/threat-ended-reflex.mc).
; ----------------------------------------------------------------------------

; The loss, in utility, a threat must weigh for its fear to be felt at full.
(define-const k-threat-full-fear-utility 150.0)

(define-const k-coerced-anger-weight 0.6)

(think threatened
  (role ?maker {?maker isa [k human], condition [k alive]}
               {?maker terms @self ?}:?threat
    (when (> (terms-loss (nth 2 ?threat.auxiliary) ?maker) 0.0))
    (effects
      (feel [k fear] ?maker (/ (terms-weight ?maker (nth 2 ?threat.auxiliary)) k-threat-full-fear-utility)
            @true 0.0 @nothing ?threat @nothing)
      (feel [k anger] ?maker k-coerced-anger-weight @true 0.0 @nothing ?threat @nothing))))
