; A proximity's condition (near-enough) is what an act needs, its goal (stands) where a go-to under it
; ends: for talk-distance a line needs earshot, while the walk ends face to face - with him, never
; through a wall - within reach.
(define-func (near-enough ?proximity ?dest)
  (cond (case (eq ?proximity talk-distance) (in-earshot ?dest speech))
        (else (stands ?proximity ?dest))))

; The ONE measure of being there: a WALK ends by it (walk-arrived), and what sent him takes the walk's
; outcome for its own.
(define-func (stands ?proximity ?dest)
  (cond (case (eq ?proximity on-spot) (<= (stand-offset @self ?dest) k-on-spot-m))
        (case (eq ?proximity talk-distance)
          (and (spatial @self co-located ?dest /env) (spatial @self can-reach ?dest /env)))
        (else (spatial @self can-reach ?dest /env))))

; A man stands on a spot when his centre is within this of its point across the floor.
(define-const k-on-spot-m 0.1)
