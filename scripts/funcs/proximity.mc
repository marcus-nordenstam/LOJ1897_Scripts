; A proximity's condition (near-enough) is what an act needs, its goal (stands) where a go-to under it
; ends: for talk-distance a line needs earshot, while the walk ends face to face - with him, never
; through a wall - within reach.
(define-func near-enough (?proximity ?dest)
  (cond (case (eq ?proximity talk-distance) (in-earshot ?dest speech))
        (else (stands ?proximity ?dest))))

(define-func stands (?proximity ?dest)
  (cond (case (eq ?proximity on-spot) (overlaps ?dest @self))
        (case (eq ?proximity talk-distance)
          (and (spatial @self co-located ?dest /env) (spatial @self can-reach ?dest /env)))
        (else (spatial @self can-reach ?dest /env))))
