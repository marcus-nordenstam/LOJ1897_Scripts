; A proximity's condition (near-enough) is what an act needs, its goal (stands) where a go-to under it
; ends: for talk-distance a line needs earshot, while the walk ends face to face, within reach.
(define-func near-enough (?proximity ?dest)
  (cond (case (eq ?proximity [k talk-distance]) (in-earshot ?dest [k speech]))
        (else (stands ?proximity ?dest))))

(define-func stands (?proximity ?dest)
  (cond (case (eq ?proximity [k on-spot]) (overlaps ?dest @self))
        (else (spatial @self can-reach ?dest))))

(define-func proximity-spot (?proximity ?dest)
  (cond (case (eq ?proximity [k on-spot]) ?dest)
        (case (is-a ?dest [k human]) (stand-spot-before ?dest))
        (else (what-stand-spot-in-reach ?dest))))
