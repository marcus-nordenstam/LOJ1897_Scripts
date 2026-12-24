; ----------------------------------------------------------------------------
; The size of furniture that has no asset of its own: width, height and depth halved, in metres, height
; up. A seat's footprint is what it seats: a man sits on a spot within it ((find-spot @self /(seat-of X))),
; so a chair or a stool seats one and a couch or a bench as many as its width holds. An asset made for
; one of these kinds replaces its line here.
; ----------------------------------------------------------------------------

(define-bounds chair (radii 0.25 0.45 0.25))
(define-bounds stool (radii 0.2 0.35 0.2))
(define-bounds armchair (radii 0.45 0.5 0.45))
(define-bounds couch (radii 1.0 0.45 0.45))
(define-bounds bench (radii 0.9 0.25 0.2))

; Furniture, fittings and housewares that stand in a room and seat no one.
(define-bounds kitchen-table (radii 0.6 0.38 0.45))
(define-bounds dining-table (radii 1.0 0.38 0.5))
(define-bounds upright-piano (radii 0.75 0.65 0.3))
(define-bounds wardrobe (radii 0.6 0.95 0.3))
(define-bounds chest (radii 0.45 0.25 0.25))
(define-bounds crate (radii 0.3 0.25 0.25))
(define-bounds writing-bureau (radii 0.5 0.55 0.25))
(define-bounds bookshelf (radii 0.45 0.9 0.15))
(define-bounds sideboard (radii 0.8 0.45 0.25))
(define-bounds display-cabinet (radii 0.45 0.9 0.2))
(define-bounds smoking-cabinet (radii 0.25 0.3 0.15))
(define-bounds hat-stand (radii 0.25 0.9 0.25))
(define-bounds umbrella-stand (radii 0.12 0.3 0.12))
(define-bounds bell-pull (radii 0.04 0.6 0.01))
(define-bounds sewing-machine (radii 0.25 0.4 0.2))
(define-bounds drying-rack (radii 0.5 0.6 0.2))
(define-bounds fireplace (radii 0.75 0.6 0.25))
(define-bounds chandelier (radii 0.4 0.35 0.4))
(define-bounds stove (radii 0.4 0.45 0.3))
(define-bounds wash-basin (radii 0.25 0.1 0.2))
(define-bounds washtub (radii 0.35 0.2 0.35))
(define-bounds coal-scuttle (radii 0.2 0.2 0.15))
(define-bounds wall-clock (radii 0.2 0.3 0.06))
(define-bounds grandfather-clock (radii 0.25 1.0 0.15))
