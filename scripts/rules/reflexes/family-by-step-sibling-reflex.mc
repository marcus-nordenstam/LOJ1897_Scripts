; ----------------------------------------------------------------------------
; family-by-step-sibling (reflex) - step-siblings @self holds are children in one family, their
; parents' marriage having made it one (funcs/family.mc).
; ----------------------------------------------------------------------------

(reflex {?sibling step-sibling ?other}
  (on born)
  (effects (sibling-families ?sibling ?other @true)))
