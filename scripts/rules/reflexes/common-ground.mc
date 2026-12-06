; ----------------------------------------------------------------------------
; common-ground (reflex) - learning that a man shares an interest of @self's warms @self to him,
; the shared interest the cause of the stance it moves.
; ----------------------------------------------------------------------------

(reflex {?other interest ?domain /ever}:?interest
  (when (and (dirty-born) (neq ?other @self) {@self interest ?domain}))
  (effects (feel-stance ?other [k warmth] k-shared-interest-warmth ?interest)))

; The warmth @self feels toward a man on learning they share an interest.
(define-const k-shared-interest-warmth 0.4)
