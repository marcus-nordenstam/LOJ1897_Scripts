; ----------------------------------------------------------------------------
; Exposing a man: telling his liaison to someone he keeps it from. There is no exposing him to himself,
; nor to one who knows it already - with nobody left to tell, there is nothing to threaten him with.
; ----------------------------------------------------------------------------

; (exposure-hearer ?affair) - whom @self would tell ?affair, a liaison of another's: a living man or
; woman it is kept from (concealed-from) and @self does not take to know it, neither the lover nor
; @self, the wronged spouse before any other; @nothing when there is none.
(define-func (exposure-hearer ?affair)
  (bind ?hearer @nothing)
  (for-each ?kept (concealed-from ?affair)
    (if (and (neq ?kept @self) (neq ?kept ?affair.target)
             (unsubstantial (any <dead ?kept>))
             (not (told-already ?affair ?kept))
             (or (unsubstantial ?hearer) (substantial (any {?affair.subject spouse ?kept}))))
        (then (bind ?hearer ?kept))))
  ?hearer)

; (can-expose ?affair) - @self could expose a man for ?affair, a liaison of his: the lover was never his
; spouse, is neither @self nor @self's own spouse, and somebody is left to be told of it.
(define-func (can-expose ?affair)
  (and (neq ?affair.target @self)
       (none <ever-spouse ?affair.subject ?affair.target>)
       (none {@self spouse ?affair.target})
       (substantial (exposure-hearer ?affair))))

; (exposable-affair ?victim) - a liaison of ?victim's @self could expose him for (can-expose); @nothing
; for a dead man, for @self's own spouse, and when there is none.
(define-func (exposable-affair ?victim)
  (cond
    (case (substantial (any <dead ?victim>)) @nothing)
    (case (substantial (any {@self spouse ?victim})) @nothing)
    (else (any <ever-lover ?victim ? (where (can-expose @o))>:@o))))
