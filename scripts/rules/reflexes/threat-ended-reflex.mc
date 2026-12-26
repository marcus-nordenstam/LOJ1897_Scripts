; ----------------------------------------------------------------------------
; threat-ended - a threat that ends closes what it held open: the fear and the anger @self held of
; its maker over it (thinks/threatened-think.mc).
; ----------------------------------------------------------------------------

(reflex {?coercer terms @self ? /ever}:?threat
  (on ended)
  (effects (close-feelings-caused-by ?threat)))
