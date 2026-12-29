; ----------------------------------------------------------------------------
; spatial.mc - where a thing rests and what a mind has seen of a premises, as content.
;
; A journey has no geometry in it: every leg walks to a SPOT, and the spot's anchor names the
; space he lands in. No rule holds a point.
; ----------------------------------------------------------------------------


; ?x is inside ?place, a building or a unit of one.
(define-func within-place (?x ?place)
  (or (spatial ?x building ?place)
      (spatial ?x unit ?place)))

; ?man is in his own home.
(define-func at-home (?man)
  (substantial (any {?man home ?} (where (within-place ?man @o.target)))))

; The building or unit a search for something in ?space walks: ?space itself when it is one, else
; the unit holding it, else the building; @nothing out of doors or for nothing. A unit, not its
; building: the rooms of a rowhouse's other units are reached only through the street.
(define-func place-holding (?space)
  (cond (case (unsubstantial ?space) @nothing)
        (case (or (is-a ?space building) (is-a ?space unit)) ?space)
        (case (substantial (tolerate (spatial ?space unit)): ?ph-unit) ?ph-unit)
        (else (tolerate (spatial ?space building)))))

; @self has lived or worked in ?place, so he has seen every room of it, and the halls and stairs its
; building's units share, which are his way in and out.
(define-func observe-rooms-of (?place)
  (for-each ?room (spatial ?place rooms /env)
    (observe ?room))
  (for-each ?room (spatial (spatial ?place building /env) rooms /env)
    (if (unsubstantial (tolerate (spatial ?room unit /env)))
        (then (observe ?room)))))

; @self may go into ?room, a room or an area: it is no private space (a back office, a study, behind the
; counter), or it lies where he lives or works.
(define-func free-to-enter (?room)
  (or (not (has-flag ?room private-space))
      (lives-or-works-in (place-holding ?room))))

; The area of ?space he knows that @self is not free to enter - behind the counter, in a shop he does not
; keep - which no spot he stands on is in; @nothing when none.
(define-func closed-area (?space)
  (bind ?closed @nothing)
  (for-each ?area (spatial ?space parts area)
    (if (not (free-to-enter ?area)) (then (bind ?closed ?area) (break))))
  ?closed)

; The room ?place is, or lies in when it is an area of one.
(define-func room-of (?place)
  (flip (and (is-object ?place) (is-a ?place area)) (spatial ?place space) ?place))

; ?here and ?there are one place: the same, or parts of one room.
(define-func same-place (?here ?there)
  (eq (room-of ?here) (room-of ?there)))

; ?place, a building or a unit, is @self's home, holds it, or is where he works.
(define-func lives-or-works-in (?place)
  (bind ?lives (substantial (any {@self home ?} (where (or (eq @o.target ?place) (within-place @o.target ?place))))))
  (or ?lives (works-at ?place)))

; ?place is one premises - one home, one shop: a unit, or a building holding no unit he knows.
; A wander or a search never spans units: each unit is a household of its own.
(define-func one-premises (?place)
  (or (is-a ?place unit)
      (and (is-a ?place building)
           (empty (spatial ?place parts unit)))))

; ?x is inside ?space: a room, or a building or a unit of one; for an exterior space, out of
; doors in it - a man in a house in the town stands in the house, not in the town's open ground.
(define-func within-space (?x ?space)
  (tolerate (spatial ?x space)): ?here
  (cond (case (not (is-a ?space exterior-space))
              (or (spatial ?x space ?space) (within-place ?x ?space)))
        (case (unsubstantial ?here) @false)
        (else (and (is-a ?here exterior-space) (spatial ?x space ?space)))))

; The space on @self's side of ?passage, where he stands to work it.
(define-func passage-near-side (?passage)
  (spatial ?passage before (spatial @self space)))

; ?door leads out of the home ?home, or out of the building it is in.
(define-func door-of-home (?door ?home)
  (or (in-list (spatial ?home exits) ?door)
      (in-list (spatial (spatial ?home building) exits) ?door)))

; ?who lives in ?home, as @self believes.
(define-func lives-in (?who ?home)
  (substantial (any {?who home ?home})))

; @self stands in the room on his side of ?passage, as he believes it: where a cross of it begins.
(define-func in-near-room (?passage)
  (passage-near-side ?passage): ?near
  (and (substantial ?near) (eq ?near (spatial @self space))))

; @self stands in a space of kind ?kind, as he believes it.
(define-func stands-in-room (?kind)
  (tolerate (spatial @self space)): ?here
  (and (substantial ?here) (is-a ?here ?kind)))

; ?place is struck off the search ?find: wandered through without what it sought, or never got into.
(define-func premises-searched (?place ?find)
  (or (substantial (any {@self wander ?place /succ /(caused-by ?find)}))
      (substantial (any {@self enter-building ?place /fail /(caused-by ?find)}))))

; He knows a room of kind ?kind in ?place, a building or a unit.
(define-func is-room-known (?kind ?place)
  (bind ?known @false)
  (for-each ?room (spatial ?place rooms)
    (if (is-a ?room ?kind)
      (then
        (bind ?known @true)
        (break))))
  ?known)

; The house he has seen at ?x's address: its household's unit, else the premises' building, or
; @nothing.
(define-func what-seen-house (?x)
  (bind ?house @nothing)
  (if (any {?x address}): ?address
    (then (bind ?house (seen-premises-at (address-household ?address.target)))
          (if (unsubstantial ?house)
            (then (bind ?house (seen-premises-at (address-premises ?address.target)))))))
  ?house)

; Where a thing set down "at ?dest" comes to rest: a free spot where the whole thing fits, on
; the floor of a space or on top of anything else. @fail while no spot is free - the asking rung
; polls until one is. A search: the rung that sets the thing down claims it, (claim .. ?item).
(define-func rest-spot (?dest ?item)
  (if (is-a ?dest space)
      (then (find-spot ?item /(on-floor-of ?dest)))
      (else (find-spot ?item /(on-top-of ?dest)))))

; The better of ?best and the free spot on top of ?surface where ?item fits: the one nearer @self.
(define-func nearer-top-spot (?item ?surface ?best)
  (find-spot ?item /(on-top-of ?surface)): ?spot
  (cond (case (not (is-spot ?spot)) ?best)
        (case (not (is-spot ?best)) ?spot)
        (case (< (distance ?spot @self) (distance ?best @self)) ?spot)
        (else ?best)))

; The free spot nearest @self on any table-top he knows in ?room - a table, a counter or a desk.
; @fail when none has room.
(define-func table-top-spot (?item ?room)
  (bind ?best @fail)
  (for-each ?surface (spatial ?room contents furniture)
    (if (or (is-a ?surface table) (is-a ?surface counter) (is-a ?surface writing-desk))
        (then (bind ?best (nearer-top-spot ?item ?surface ?best)))))
  ?best)

; Where @self sets ?item down in ?room: the free table-top spot nearest him, else the free floor
; nearest him when no table-top has room.
(define-func set-down-spot (?item ?room)
  (table-top-spot ?item ?room): ?top
  (if (is-spot ?top)
      (then ?top)
      (else (find-spot ?item /(on-floor-of ?room) /(at-or-near @self)))))

; Where @self stands within reach of a thing or a spot: the free floor spot of its space nearest
; it from which he reaches it; @fail while every such stance is taken.
(define-func what-stand-spot-in-reach (?ent)
  (spatial ?ent space): ?space
  (find-spot @self /(on-floor-of ?space) /(near ?ent) /(at-or-near @self)
                       /(can-reach ?ent) /(outside (closed-area ?space))): ?spot
  (check (or (not (is-spot ?spot)) (= (spatial ?spot space) ?space)))
  ?spot)

; There is a stance within reach of ?ent, though others may hold every one: it can be stood at,
; crowd or no crowd.
(define-func stand-spot-in-reach-exists (?ent)
  (spatial ?ent space): ?space
  (is-spot (find-spot @self /(on-floor-of ?space) /(near ?ent) /(at-or-near @self)
                      /(can-reach ?ent) /(outside (closed-area ?space)) /unclaimed)))

; ----------------------------------------------------------------------------
; seen-premises-at ?address - the building or unit @self has PERCEIVED at that address, or
; @nothing. The negative twin of the role that joins a house to an address: a role can
; join on a value, but a NEGATIVE role reads the per-mind cache alone and has no binding
; env to join with - so "no house I have seen stands there" is asked as a walk.
; ----------------------------------------------------------------------------

(define-func seen-premises-at (?address)
  (bind ?found @nothing)
  (for-each ?address-of-premises (every {? address ?address})
    (bind ?p ?address-of-premises.subject)
    (if (and (or (is-a ?p building) (is-a ?p unit))
             (observed ?p))
      (then
        (bind ?found ?p)
        (break))))
  ?found)

; A dest go-to can reach: a spot, a thing he has placed, one he believes in some space, or one
; whose address he knows.
(define-func go-reachable (?dest)
  (cond (case (is-spot ?dest) @true)
        (else (or (perceived ?dest)
                  (substantial (tolerate (spatial ?dest space)))
                  (substantial (any {?dest address}))))))

; A spot is placed by its own coordinates; anything else only once @self sees it standing in the
; space he stands in, since finding where to stand by it is looking over the floor around it - a man
; seen through a doorway stands on a floor @self does not see.
(define-func go-in-sight (?dest)
  (flip (is-spot ?dest)
        @true
        (and (visible ?dest) (within-space @self (tolerate (spatial ?dest space))))))

; (bare-host ?host) - ?host, in the world, hides no compartment yet: one hidden compartment a host
; (rules/actions/MAKE-CACHE.mc).
(define-func bare-host (?host)
  (empty (spatial ?host parts hiding-spot-compartment /env)))
