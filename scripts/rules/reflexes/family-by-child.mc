; ----------------------------------------------------------------------------
; family-by-child (reflex) - a child @self holds a parent's is born into that parent's family
; (funcs/family.mc).
; ----------------------------------------------------------------------------

(reflex {?parent child|son|daughter ?child}
  (when (dirty-born))
  (effects (parent-families ?child ?parent)))
