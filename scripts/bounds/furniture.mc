; ----------------------------------------------------------------------------
; The size of furniture that has no asset of its own: width, height and depth halved, in metres, height
; up. A seat's footprint is what it seats: a man sits on a spot within it ((find-spot @self [/seat_of X])),
; so a chair or a stool seats one and a couch or a bench as many as its width holds. An asset made for
; one of these kinds replaces its line here.
; ----------------------------------------------------------------------------

(define-bounds chair (radii 0.25 0.45 0.25))
(define-bounds stool (radii 0.2 0.35 0.2))
(define-bounds armchair (radii 0.45 0.5 0.45))
(define-bounds couch (radii 1.0 0.45 0.45))
(define-bounds bench (radii 0.9 0.25 0.2))
