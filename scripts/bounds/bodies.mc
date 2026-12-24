; ----------------------------------------------------------------------------
; The size of every body part no rig gives one: width, height and depth halved, in metres, height up. A
; rig that composes the part places and sizes it; a body part minted for a rig that does not stands at
; this size. An asset made for one of these kinds replaces its line here.
; ----------------------------------------------------------------------------

(define-bounds back (radii 0.18 0.25 0.05))
(define-bounds neck (radii 0.06 0.06 0.06))
(define-bounds right-arm (radii 0.05 0.35 0.05))
(define-bounds left-arm (radii 0.05 0.35 0.05))
(define-bounds legs (radii 0.15 0.45 0.1))
(define-bounds feet (radii 0.15 0.05 0.13))
(define-bounds nose (radii 0.015 0.025 0.015))
