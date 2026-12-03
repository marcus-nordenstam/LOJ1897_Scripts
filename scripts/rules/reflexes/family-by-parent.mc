; ----------------------------------------------------------------------------
; family-by-parent (reflex) - a child @self holds a parent of, or a parent a child of (the one bond
; seen from its other end), is born into that parent's family
; (funcs/family.mc).
; ----------------------------------------------------------------------------

(reflex {?child parent|mother|father ?parent}
  (when (dirty-born))
  (effects (parent-families ?child ?parent)))
