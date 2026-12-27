; ----------------------------------------------------------------------------
; go-to ?dest ?proximity - stand by ?dest as ?proximity has it (funcs/proximity.mc), whoever did the
; moving: a spot, a thing, a person, or a building or unit seen from outside. It never takes him into
; an enclosure - getting in is enter-building's and enter-room's. The rungs are a preemptive-or:
;
; It requires that he knows where ?dest is for as long as it runs (placed): a find achieves that before
; go-to is proposed, and again when he loses it on the way.
;
;   he stands as ?proximity has it, facing it   -> succeed; a man he goes up to he stands before,
;                                                  on the spot his walk took him to
;   he stands there, not facing it              -> TURN-TO it
;   no box for it, believed in a space          -> enter that space, where he will see it;
;                                                  there and still unseen -> fail
;   with the man he goes to, no stance free by him -> fail
;   it stands in a space he is not in           -> enter that space; that failed -> fail
;   out of his sight                            -> WALK toward the box he holds for it, else the
;                                                  space it is in, claiming nothing; walked
;                                                  there, still unseen -> fail
;   otherwise                                   -> WALK to the spot he will stand on; hurried, RUN
;                                                  there, or walk fast if he cannot (funcs/pace.mc),
;                                                  but only while it lies further off than
;                                                  k-go-walk-within-m
; ----------------------------------------------------------------------------


; A destination go-to cannot take: a room or an exterior space, which he goes INTO.
(define-func go-into-space (?dest)
  (flip (is-spot ?dest) @false (and (is-a ?dest space) (not (is-a ?dest unit)))))

; No box for it, seen or remembered: unseen, or a placed thing out of his sight.
(define-func go-boxless (?dest)
  (flip (is-spot ?dest) @false (unsubstantial (tolerate (spatial ?dest bounds)))))

; Where ?dest was believed to be, it is not: he entered the space it was believed in without seeing
; it there, or walked to it and still does not see it.
(define-func go-unplaceable (?dest ?go-to)
  (or (and (go-boxless ?dest)
           (substantial (any {@self enter-room (tolerate (spatial ?dest space)) /succ /(caused-by ?go-to)})))
      (go-walked-blind ?dest ?go-to)))

; Where the next WALK heads for a thing with no spot of its own: its box, seen or remembered.
(define-func go-travel-spot (?dest)
  (tolerate (travel-spot (known-box ?dest))): ?spot
  ?spot)

; ?dest is a man @self is with and has in sight, and no stance is free by him.
(define-func go-no-room (?dest ?proximity)
  (cond (case (is-spot ?dest) @false)
        (case (is-a ?dest human) (and (spatial ?dest co-located @self /env)
                                          (go-in-sight ?dest)
                                          (not (is-spot (proximity-spot ?proximity ?dest)))))
        (else @false)))

; Where he heads for ?dest out of his sight, claiming nothing: the box he holds for a thing, else a
; point in the space it is in - a unit has no floor of its own to head for.
(define-func go-sight-spot (?dest)
  (cond (case (and (not (is-a ?dest space)) (substantial (tolerate (spatial ?dest bounds))))
              (go-travel-spot ?dest))
        (case (substantial (tolerate (spatial ?dest space)): ?gss-space) (travel-spot ?gss-space))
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
             (substantial (any {@self WALK|RUN (go-sight-spot ?dest) /succ /(caused-by ?go-to)})))))

; He stands by ?dest as ?proximity has it and has come up to it: a man he goes up to he
; stands before, where a walk of this go-to's ended - within reach of him on the way, beside or
; behind him, is not yet before him.
(define-func go-arrived (?dest ?proximity ?go-to)
  (and (stands ?proximity ?dest)
       (cond (case (is-spot ?dest) @true)
             (case (not (is-a ?dest human)) @true)
             (else (substantial (any <walked-for @self ? ?go-to>))))))

; A spot nearer him than this, across the floor, he walks to however pressed he is: a few strides
; are no run.
(define-const k-go-walk-within-m 5.0)

; ?spot lies far enough off that a pressed man hurries to it, and no walk of ?go-to has told it he
; is closing on it (walk-closing): a man runs no further once he is that near.
(define-func go-far (?go-to ?spot)
  (and (> (stand-offset @self ?spot) k-go-walk-within-m)
       (bb-none ?go-to bbk-closing ?spot)))

; He faces ?dest; a spot, or a thing he stands on, has nothing to face.
(define-func go-faces (?dest ?proximity)
  (cond (case (is-spot ?dest) @true)
        (case (eq ?proximity on-spot) @true)
        (else (is-facing ?dest))))

(task {@self go-to ?dest ?proximity}:?go-to
  (flags happening movement)
  (belief-timeout 1 h)
  (running-requirements (placed ?dest))
  (success-cond (and (go-arrived ?dest ?proximity ?go-to) (go-faces ?dest ?proximity)))
  (failure-cond (or (go-unplaceable ?dest ?go-to) (go-no-room ?dest ?proximity)))
  (init
    (check (or (is-spot ?dest) (is-a ?dest thing)))
    (check (is-a ?proximity proximity))
    (check (not (go-into-space ?dest))))
  (preemptive-or
    (try (role ?space (spatial ?dest space)
           (belief (go-boxless ?dest)
                       -{@self enter-room ?space /fail /(caused-by ?go-to)}
             (effects (maintain-proposal {@self enter-room ?space} /tolerate-fail)))))
    ; It stands in a space he is not in: he goes into that space first, through whatever doors lie
    ; between - a building's or a unit's space is the exterior it stands in.
    (try (role ?space (spatial ?dest space)
           (belief (not (within-space @self ?space))
                       -{@self enter-room ?space /fail /(caused-by ?go-to)}
             (effects (maintain-proposal {@self enter-room ?space} /tolerate-fail)))))
    (try (role ?space (spatial ?dest space)
           (belief (not (within-space @self ?space))
                       {@self enter-room ?space /fail /(caused-by ?go-to)}
             (effects (set-outcome ?go-to /fail)))))
    (try (belief (go-arrived ?dest ?proximity ?go-to))
         (effects (maintain-proposal {@self TURN-TO ?dest})))
    (try (belief (runs-to ?go-to))
         (bind ?spot (go-walk-spot ?dest ?proximity))
         (belief (is-spot ?spot)
                 (go-far ?go-to ?spot))
         (effects (maintain-proposal {@self RUN ?spot k-hurried-run-push})))
    (try (belief (hurried ?go-to))
         (bind ?spot (go-walk-spot ?dest ?proximity))
         (belief (is-spot ?spot)
                 (go-far ?go-to ?spot))
         (effects (maintain-proposal {@self WALK ?spot k-hurried-walk-push})))
    (try (bind ?spot (go-walk-spot ?dest ?proximity))
         (belief (is-spot ?spot))
         (effects (maintain-proposal {@self WALK ?spot})))))

(define-func proximity-spot (?proximity ?dest)
  (cond (case (eq ?proximity on-spot) ?dest)
        (case (is-a ?dest human) (stand-spot-before ?dest))
        (else (what-stand-spot-in-reach ?dest))))

; Where @self stands to face a man: the free floor before his front nearest him, else beside him
; when his front is taken - within reach of him either way.
(define-func stand-spot-before (?person)
  (find-spot @self /(in-front-of ?person) /(near ?person) /(at-or-near @self)
                       /(can-reach ?person)): ?front
  (if (is-spot ?front) (then ?front) (else (what-stand-spot-in-reach ?person))))

; The box @self heads for: the one he sees, else the one he remembers. A structure he never had
; a box for is find-building's.
(define-func known-box (?ent)
  (tolerate (spatial ?ent bounds)): ?seen
  (tolerate (spatial ?ent bounds /most-recent-memory)): ?remembered
  (cond (case (substantial ?seen) ?seen)
        (case (substantial ?remembered) ?remembered)
        (else @nothing)): ?known
  ?known)
