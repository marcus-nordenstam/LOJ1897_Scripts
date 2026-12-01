; ----------------------------------------------------------------------------
; family-by-sibling (reflex) - brothers and sisters @self holds were born into one family, a
; half-sibling into his own when both are held (funcs/family.mc).
; ----------------------------------------------------------------------------

(reflex {?sibling sibling|brother|sister|half-sibling ?other}
  (when (dirty-born))
  (effects (sibling-families ?sibling ?other @false)))
