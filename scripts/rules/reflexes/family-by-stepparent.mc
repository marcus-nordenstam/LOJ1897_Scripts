; ----------------------------------------------------------------------------
; family-by-stepparent (reflex) - a step-parent @self holds is a spouse in the family his
; step-child was born into (funcs/family.mc).
; ----------------------------------------------------------------------------

(reflex {?child stepparent|stepmother|stepfather ?step}
  (when (dirty-born))
  (effects (step-families ?child ?step)))
