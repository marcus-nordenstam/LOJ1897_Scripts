; ----------------------------------------------------------------------------
; make-human - mint ONE fully-specified NPC human housed in ?home, a unit: stand him on a free
; standing spot of one of its rooms (stand-room), sample appearance / traits / name, and seed his
; self-beliefs (home = ?home). Returns the created human; a unit with no spot free in any room is
; an authoring error.
;
;   (make-human ?home ?class ?gender)
;
; The gender is the CALLER's, not a roll made in here: a founder household needs one
; of each, and a rule that rolled its own could not ask for that. A caller with no
; stake in it draws (table-sample-weighted gender_dist value weight) and passes it.
; ----------------------------------------------------------------------------

(include "human-traits.mc")
(include "age.mc")
(include "money.mc")

; (has-standing-spot ?room) - a body made now could stand somewhere on ?room's floor that no other
; body stands on.
(define-func has-standing-spot (?room)
  (is-spot (find-spot [k human] [/on_floor_of ?room] /env)))

; (first-stand-room ?rooms ?circulation) - the first of ?rooms with a free standing spot that is a
; circulation-room (a hall, a stair) when ?circulation, and is not one when not; @nothing when none.
(define-func first-stand-room (?rooms ?circulation)
  (bind @nothing ?room)
  (for-each ?home-room ?rooms
    (if (and (eq (is-a ?home-room [k circulation-room]) ?circulation) (has-standing-spot ?home-room))
        (then (bind ?home-room ?room) (break))))
  ?room)

; (stand-room ?home ?first) - the room a body made now stands in: ?first when it has a free standing
; spot, else the first room of ?home that has one - a room a household stays in before a hall or a
; stair (circulation-room); @nothing when none has. ?first and ?home may each be @nothing.
(define-func stand-room (?home ?first)
  (bind @nothing ?room)
  (if (and (substantial ?first) (has-standing-spot ?first))
      (then (bind ?first ?room)))
  (if (and (unsubstantial ?room) (substantial ?home))
      (then
        (spatial ?home rooms /env): ?home-rooms
        (first-stand-room ?home-rooms @false): ?regular
        (bind (flip (substantial ?regular) ?regular (first-stand-room ?home-rooms @true)) ?room)))
  ?room)

(define-func make-human (?home ?class ?gender)
  (stand-room ?home @nothing): ?room
  (check ?room)
  (if ?room
    (then
      (table-sample-weighted nationality_dist value weight): ?nat
      (create-entity [k human] ?room): ?h
      (check ?h)
      (if ?h
        (then
          (set-attr ?h gender ?gender)
          (set-attr ?h game-role [k nonplayer])
          ; Parentless: both lineage args unsubstantial, so every trait is a fresh
          ; draw on the population distribution (see human-traits.mc).
          (seed-human-genetics ?h ?gender @nothing @nothing)
          (seed-handwriting ?h ?class @nothing)
          (seed-human-vitals ?h)
          (seed-npc-habits ?h)
          (set-attr ?h parentless 1)
          (+ k-founder-age-min (random-int 0 (- k-founder-age-max k-founder-age-min))): ?age
          (set-attr ?h birth-date
            (create-date (- (time year) ?age) (random-int 1 12) (random-int 1 28)))
          (set-attr ?h name (sample-name ?gender ?nat ?class))
          (start-aging ?h)
          (seed-carrying-cash-pile ?h)
          (seed-human-self-beliefs ?h ?class ?nat ?home)
          ?h)))))

; ----------------------------------------------------------------------------
; seed-human-self-beliefs - the mental layer every human starts life holding: who
; he is (class, nationality, the breeding his class seeds) and where he lives.
; Shared by make-human and the GIVE-BIRTH action, which adds the kin beliefs a
; newborn also carries.
; ----------------------------------------------------------------------------

(define-func seed-human-self-beliefs (?h ?class ?nat ?home)
  (enter-mind ?h)
  ; SEE the home before believing anything about it. A belief field is passively
  ; converted into the believer's own realm, so an object the mind has never met
  ; lands as @fail - you cannot hold a belief about a place you have never laid
  ; eyes on. Observing is the sanctioned way to meet one.
  (observe ?home): ?known-home
  ; He has lived there, so every room of it is one he has seen.
  (for-each ?room (spatial ?home rooms /env)
    (observe ?room))
  (begin-belief {@self class-situation ?class})
  (begin-belief {@self nationality ?nat})
  (begin-belief {@self breeding (breeding-for-class ?class)})
  ; The OBSERVED object, not the raw abs one: a place field left to convert itself
  ; passively lands as the home's ADDRESS - the universal place reference - and
  ; an address is a value, not an object. A home is a UNIT, so every reader that
  ; asks the home for its rooms, or mints a belief about it, needs the object.
  (begin-belief {@self home ?known-home})
  (begin-belief {@self interest (random-subkind [k domain])})
  (begin-belief {@self interest (random-subkind [k domain])})
  (begin-belief {@self interest (random-subkind [k domain])})
  (exit-mind))

; ----------------------------------------------------------------------------
; class-for-residence - the class a founder is born into, read off the residence he
; heads. The house IS the class marker in 1700: a manor seats gentry, a townhouse the
; middle, and everything else that people live in (rowhouse / farmhouse / chapel) the
; working class. This is what spreads founders across the class floors the public_orgs
; and cornerstone_businesses tables gate on - a town of nothing but townhouse-dwellers
; can seat neither an upper-class hospital nor a lower-class registry.
; ----------------------------------------------------------------------------

(define-func class-for-residence (?b)
  (switch (kind ?b)
    (on [k manor]     [k upper])
    (on [k townhouse] [k middle])
    (else [k lower])))

; ----------------------------------------------------------------------------
; make-founder-household - one COUPLE per unit, man and woman. Never a
; single: a parish of people living one to a house has no co-presence in it, and
; without co-presence nothing social can start - no conception, no introduction,
; no affair, since every one of those gates on two people being in the same place.
; Both are minted into the same unit (make-human stands them in its first
; room with room for them), so they begin life under one roof.
;
; They are not WED here: each is pledged to the other by seed-founding-matches
; (life-seeds.mc), which the startup func runs once minds are live, and they wed in
; the first window through the corpus's own acts.
; ----------------------------------------------------------------------------

(define-func make-founder-household (?home ?class)
  (make-human ?home ?class [k male]): ?husband
  (make-human ?home ?class [k female]): ?wife
  ?husband)

; ----------------------------------------------------------------------------
; make-human-founder - the world-gen founder population: one household per unit of a
; RESIDENTIAL building, each with the class its residence implies. Commercial
; buildings house nobody, so they are not walked at all. Called ONCE by town-startup.
; ----------------------------------------------------------------------------

; The lineage anchor each origin class seeds. class-situation is re-derived over a
; life from breeding + prestige + wealth; breeding itself never moves.
(define-const k-breeding-upper 0.85)

(define-const k-breeding-middle 0.55)

(define-const k-breeding-lower 0.25)

; The permanent lineage anchor, seeded ONCE from the origin class. class-situation
; is later re-derived from breeding + prestige + wealth, so breeding must not
; itself read class-situation - seeding it from the raw origin class keeps that
; derivation acyclic.
(define-func breeding-for-class (?class)
  (switch (kind ?class)
    (on [k upper]  k-breeding-upper)
    (on [k middle] k-breeding-middle)
    (else k-breeding-lower)))
