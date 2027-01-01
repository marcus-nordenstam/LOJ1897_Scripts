; ----------------------------------------------------------------------------
; make-human-from - mint ONE fully-specified NPC human housed in ?home, a unit: stand him on a free
; standing spot of one of its rooms (stand-room), make him the person ?character says and the rest
; by chance (make-person.mc), and seed his self-beliefs (home = ?home). Returns the created human; a
; unit with no spot free in any room is an authoring error.
;
;   (make-human-from ?home ?character)     ?character a table of the human-tables folder, or its rows
;   (make-human ?home ?class ?gender)      a human of that class and gender, all else by chance
;
; The gender of make-human is the CALLER's: a founder household needs one of each.
; ----------------------------------------------------------------------------

(include "make-person.mc")
(include "choose-outfit.mc")
(include "money.mc")

; (has-standing-spot ?room) - a body made now could stand somewhere on ?room's floor that no other
; body stands on.
(define-func (has-standing-spot ?room)
  (is-spot (find-spot human /(on-floor-of ?room) /env)))

; (first-stand-room ?rooms ?circulation) - the first of ?rooms with a free standing spot that is a
; circulation-room (a hall, a stair) when ?circulation, and is not one when not; @nothing when none.
(define-func (first-stand-room ?rooms ?circulation)
  (bind ?room @nothing)
  (for-each ?home-room ?rooms
    (if (and (eq (is-a ?home-room circulation-room) ?circulation) (has-standing-spot ?home-room))
        (then (bind ?room ?home-room) (break))))
  ?room)

; (stand-room ?home ?first) - the room a body made now stands in: ?first when it has a free standing
; spot, else the first room of ?home that has one - a room a household stays in before a hall or a
; stair (circulation-room); @nothing when none has. ?first and ?home may each be @nothing.
(define-func (stand-room ?home ?first)
  (bind ?room @nothing)
  (if (and (substantial ?first) (has-standing-spot ?first))
      (then (bind ?room ?first)))
  (if (and (unsubstantial ?room) (substantial ?home))
      (then
        (spatial ?home rooms /env): ?home-rooms
        (first-stand-room ?home-rooms @false): ?regular
        (bind ?room (flip (substantial ?regular) ?regular (first-stand-room ?home-rooms @true)))))
  ?room)

(define-func (make-human-from ?home ?character)
  (stand-room ?home @nothing): ?room
  (check ?room)
  (if ?room
    (then
      (given ?character gender (table-sample-weighted gender-dist value weight)): ?gender
      (given ?character nationality (table-sample-weighted nationality-dist value weight)): ?nat
      (bind ?class (given ?character class-situation @nothing))
      (if (unsubstantial ?class)
        (then (bind ?class (class-for-residence (spatial ?home building /env)))))
      (create-entity human ?room): ?h
      (check ?h)
      (if ?h
        (then
          (make-person ?h ?gender ?class ?nat ?character)
          (if (unsubstantial (given ?character wear @nothing))
            (then (dress ?h (choose-outfit ?gender ?class))))
          (set-attr ?h game-role nonplayer)
          (seed-npc-habits ?h)
          (set-attr ?h parentless 1)
          (seed-carrying-cash-pile ?h)
          (seed-human-self-beliefs ?h ?class ?nat ?home)
          ?h)))))

(define-func (make-human ?home ?class ?gender)
  (make-human-from ?home [[attr value] [class-situation ?class] [gender ?gender]]))

; ----------------------------------------------------------------------------
; seed-human-self-beliefs - the mental layer every human starts life holding: who
; he is (class, nationality, the breeding his class seeds) and where he lives.
; Shared by make-human and the GIVE-BIRTH action, which adds the kin beliefs a
; newborn also carries.
; ----------------------------------------------------------------------------

(define-func (seed-human-self-beliefs ?h ?class ?nat ?home)
  (enter-mind ?h)
  ; SEE the home before believing anything about it. A belief field is passively
  ; converted into the believer's own realm, so an object the mind has never met
  ; lands as @fail - you cannot hold a belief about a place you have never laid
  ; eyes on. Observing is the sanctioned way to meet one.
  (observe ?home): ?known-home
  (observe-rooms-of ?home)
  (begin-belief {@self class-situation ?class})
  (begin-belief {@self nationality ?nat})
  (begin-belief {@self breeding (breeding-for-class ?class)})
  ; The OBSERVED object, not the raw abs one: a place field left to convert itself
  ; passively lands as the home's ADDRESS - the universal place reference - and
  ; an address is a value, not an object. A home is a UNIT, so every reader that
  ; asks the home for its rooms, or mints a belief about it, needs the object.
  (begin-belief {@self home ?known-home})
  (begin-belief {@self interest (random-subkind domain)})
  (begin-belief {@self interest (random-subkind domain)})
  (begin-belief {@self interest (random-subkind domain)})
  (exit-mind))

; ----------------------------------------------------------------------------
; class-for-residence - the class a founder is born into, read off the residence he
; heads. The house IS the class marker in 1700: a manor seats gentry, a townhouse the
; middle, and everything else that people live in (duplex / farmhouse / chapel / flat) the
; working class. This is what spreads founders across the class floors the public-orgs
; and cornerstone-businesses tables gate on - a town of nothing but townhouse-dwellers
; can seat neither an upper-class hospital nor a lower-class registry.
; ----------------------------------------------------------------------------

(define-func (class-for-residence ?b)
  (switch (kind ?b)
    (on manor     upper)
    (on townhouse middle)
    (else lower)))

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

(define-func (make-founder-household ?home ?class)
  (make-human ?home ?class male): ?husband
  (make-human ?home ?class female): ?wife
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
(define-func (breeding-for-class ?class)
  (switch (kind ?class)
    (on upper  k-breeding-upper)
    (on middle k-breeding-middle)
    (else k-breeding-lower)))
