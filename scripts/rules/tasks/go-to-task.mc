; ----------------------------------------------------------------------------
; go-to ?dest ?proximity - stand by ?dest as ?proximity has it (funcs/proximity.mc), whoever did the
; moving: a spot, a thing, a person, or a building or unit seen from outside. It never takes him into
; an enclosure - getting in is enter-building's and enter-room's. The rungs are a preemptive-or:
;
; It requires that he knows where ?dest is for as long as it runs (placed): a find achieves that before
; go-to is proposed, and again when he loses it on the way.
;
;   he stands as ?proximity has it              -> succeed
;   no box for it, believed in a space          -> enter that space, where he will see it;
;                                                  there and still unseen -> fail
;   with the man he goes to, no stance free by him -> fail
;   it stands in a space he is not in           -> enter that space; that failed -> fail
;   out of his sight                            -> WALK toward the box he holds for it, else the
;                                                  space it is in, claiming nothing; walked
;                                                  there, still unseen -> fail
;   otherwise                                   -> WALK to the spot he will stand on
; ----------------------------------------------------------------------------

(include "../../macros/tunables.mc")

; A destination go-to cannot take: a room or an exterior space, which he goes INTO.
(define-func go-into-space (?dest)
  (flip (is-spot ?dest) @false (and (is-a ?dest [k space]) (not (is-a ?dest [k unit])))))

; No box for it, seen or remembered: unseen, or a placed thing out of his sight.
(define-func go-boxless (?dest)
  (flip (is-spot ?dest) @false (unsubstantial (tolerate (spatial ?dest bounds)))))

; Where ?dest was believed to be, it is not: he entered the space it was believed in without seeing
; it there, or walked to it and still does not see it.
(define-func go-unplaceable (?dest ?go-to)
  (or (and (go-boxless ?dest)
           (substantial (any {@self enter-room (tolerate (spatial ?dest space)) /succ /caused_by ?go-to})))
      (go-walked-blind ?dest ?go-to)))

; A dest go-to can reach: a spot, a thing he has placed, one he believes in some space, or one
; whose address he knows.
(define-func go-reachable (?dest)
  (cond (case (is-spot ?dest) @true)
        (else (or (perceived ?dest)
                  (substantial (tolerate (spatial ?dest space)))
                  (substantial (any {?dest address}))))))

; Where the next WALK heads for a thing with no spot of its own: its box, seen or remembered.
(define-func go-travel-spot (?dest)
  (tolerate (travel-spot (known-box ?dest))): ?spot
  ?spot)

; ?dest is a man @self is with and has in sight, and no stance is free by him.
(define-func go-no-room (?dest ?proximity)
  (cond (case (is-spot ?dest) @false)
        (case (is-a ?dest [k human]) (and (spatial ?dest co-located @self)
                                          (go-in-sight ?dest)
                                          (not (is-spot (proximity-spot ?proximity ?dest)))))
        (else @false)))

; A spot is placed by its own coordinates; anything else only once @self sees it standing in the
; space he stands in, since finding where to stand by it is looking over the floor around it - a man
; seen through a doorway stands on a floor @self does not see.
(define-func go-in-sight (?dest)
  (flip (is-spot ?dest)
        @true
        (and (visible ?dest) (within-space @self (tolerate (spatial ?dest space))))))

; Where he heads for ?dest out of his sight, claiming nothing: the box he holds for a thing, else a
; point in the space it is in - a unit has no floor of its own to head for.
(define-func go-sight-spot (?dest)
  (cond (case (and (not (is-a ?dest [k space])) (substantial (tolerate (spatial ?dest bounds))))
              (go-travel-spot ?dest))
        (case (substantial (tolerate (spatial ?dest space))) (travel-spot (spatial ?dest space)))
        (else @fail)))

; The spot the next WALK heads for: where he will stand by ?dest once he sees it, else toward the
; space it is in.
(define-func go-walk-spot (?dest ?proximity)
  (flip (go-in-sight ?dest) (claim (proximity-spot ?proximity ?dest)) (go-sight-spot ?dest)))

; He walked to where ?dest is for this go-to and still does not see it - the walk go-walk-spot
; heads on when he does not.
(define-func go-walked-blind (?dest ?go-to)
  (flip (go-in-sight ?dest)
        @false
        (and (is-spot (go-sight-spot ?dest))
             (substantial (any {@self WALK (go-sight-spot ?dest) /succ /caused_by ?go-to})))))

(task {@self go-to ?dest ?proximity}:?go-to
  (belief-timeout 1 h)
  (running-requirements (placed ?dest))
  (success-cond (stands ?proximity ?dest))
  (failure-cond (or (go-unplaceable ?dest ?go-to) (go-no-room ?dest ?proximity)))
  (init
    (check (or (is-spot ?dest) (is-a ?dest [k thing])))
    (check (is-a ?proximity [k proximity]))
    (check (not (go-into-space ?dest))))
  (preemptive-or
    (try (role ?space (spatial ?dest space)
           (belief (go-boxless ?dest)
                       -{@self enter-room ?space /fail /caused_by ?go-to}
             (effects (maintain-proposal {@self enter-room ?space} /tolerate-fail)))))
    ; It stands in a space he is not in: he goes into that space first, through whatever doors lie
    ; between - a building's or a unit's space is the exterior it stands in.
    (try (role ?space (spatial ?dest space)
           (belief (not (within-space @self ?space))
                       -{@self enter-room ?space /fail /caused_by ?go-to}
             (effects (maintain-proposal {@self enter-room ?space} /tolerate-fail)))))
    (try (role ?space (spatial ?dest space)
           (belief (not (within-space @self ?space))
                       {@self enter-room ?space /fail /caused_by ?go-to}
             (effects (set-outcome ?go-to /fail)))))
    (try (when (go-walk-spot ?dest ?proximity): ?spot (is-spot ?spot))
         (effects (maintain-proposal {@self WALK ?spot})))))
