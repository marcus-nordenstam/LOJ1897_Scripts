; ----------------------------------------------------------------------------
; particulars (reflex) - a particular met (funcs/particulars.mc): the drink @self took, the dish he
; ate, the book he read, the act the cause; and another man seen drinking what @self holds an
; aversion to (a slight witnessed is reactions-reflex.mc's).
; ----------------------------------------------------------------------------

(reflex {@self DRINK ?fluid /succ}:?DRINK
  (on ended)
  (effects (meet-particular (kind ?fluid) ?DRINK)))

(reflex {@self EAT ?food ?owner /succ}:?EAT
  (on ended)
  (belief (is-kind ?food))
  (effects (meet-particular ?food ?EAT)))

(reflex {@self READ ?doc /succ}:?READ
  (on ended)
  (belief (is-a ?doc book))
  (effects (meet-particular (kind ?doc) ?READ)))

(reflex {?drinker DRINK ?fluid /ever}:?DRINK
  (on born edited)
  (belief (neq ?drinker @self) (is-kind ?fluid))
  (effects (witness-aversion ?drinker ?fluid ?DRINK)))
