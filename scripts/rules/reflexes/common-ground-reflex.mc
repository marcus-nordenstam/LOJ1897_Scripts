; ----------------------------------------------------------------------------
; common-ground (reflex) - learning that a man shares an interest of @self's warms @self to him,
; the shared interest the cause of the stance it moves.
; ----------------------------------------------------------------------------

(reflex {?other interest ?domain /ever}:?interest
  (on born)
  (answer half-hourly)
  (belief (neq ?other @self) {@self interest ?domain})
  (effects (feel-stance ?other warmth k-shared-interest-warmth ?interest)))

; The warmth @self feels toward a man on learning they share an interest.
(define-const k-shared-interest-warmth 0.4)
