; ----------------------------------------------------------------------------
; family-by-stepchild (reflex) - a step-parent @self holds is a spouse in the family his
; step-child was born into (funcs/family.mc).
; ----------------------------------------------------------------------------

(reflex {?step stepchild ?child}
  (when (dirty-born))
  (effects (step-families ?child ?step)))
