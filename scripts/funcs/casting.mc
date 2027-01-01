; ----------------------------------------------------------------------------
; casting - how a story is told of the town as it stands. It makes nobody and nothing: its people are townspeople in
; their own homes, its ways, lamps and buildings the level's. It says what it needs (story-needs ..), takes one of
; each at random (cast-from-town ..), and is told only when the town had them all (story-supplied); short of one, the
; world does not begin, and everything short is listed at once.
; ----------------------------------------------------------------------------

; (townspeople ?gender) - every living soul of ?gender in the town but the player.
(define-func (townspeople ?gender)
  (bind ?found [])
  (for-each ?tp-one (env-entities human)
    (if (and (eq (attr ?tp-one gender) ?gender) (eq (attr ?tp-one game-role) nonplayer)
             (not (= (attr ?tp-one condition) dead)))
        (then (bind ?found (concat ?found ?tp-one)))))
  ?found)

; (those-of-another-home ?people ?man) - those of ?people who are not in the unit ?man is in: as the town is
; made, everyone is at home.
(define-func (those-of-another-home ?people ?man)
  (bind ?found [])
  (if (substantial ?man)
      (then
        (for-each ?toh-one ?people
          (if (neq (home-of ?toh-one) (home-of ?man))
              (then (bind ?found (concat ?found ?toh-one)))))))
  ?found)

; (home-of ?man) - the unit ?man lives in, asked while he is still at home.
(define-func (home-of ?man)
  (spatial ?man unit /env): ?ho-home
  (check (substantial ?ho-home))
  ?ho-home)

; (job-of ?man) - the kind of the job ?man holds, or @nothing.
(define-func (job-of ?man)
  (enter-mind ?man)
  (bind ?jo-job @nothing)
  (any /most-substantial {@self job ?jo-held=@nothing})
  (if (substantial ?jo-held) (then (bind ?jo-job (kind ?jo-held))))
  (exit-mind)
  ?jo-job)

; (ways-met-by ?least) - every way at least ?least others meet.
(define-func (ways-met-by ?least)
  (bind ?found [])
  (for-each ?wmb-way (env-entities way)
    (if (>= (count (ways-joined-to ?wmb-way)) ?least)
        (then (bind ?found (concat ?found ?wmb-way)))))
  ?found)

; How near a way a street lamp stands to light it.
(define-const k-lights-way-m 8.0)

; (lamps-along ?way) - the street lamps that light ?way.
(define-func (lamps-along ?way)
  (bind ?found [])
  (for-each ?la-lamp (env-entities street-light)
    (if (< (distance ?la-lamp ?way) k-lights-way-m)
        (then (bind ?found (concat ?found ?la-lamp)))))
  ?found)

; (nearest-of ?things ?place) - the one of ?things nearest ?place, or @nothing.
(define-func (nearest-of ?things ?place)
  (bind ?best @nothing)
  (bind ?least 0.0)
  (for-each ?no-each ?things
    (distance ?no-each ?place): ?no-off
    (if (or (unsubstantial ?best) (< ?no-off ?least))
        (then (bind ?best ?no-each) (bind ?least ?no-off))))
  ?best)

; (nearest-to-both ?things ?one ?other) - the one of ?things whose way to ?one and to ?other together is the least.
(define-func (nearest-to-both ?things ?one ?other)
  (bind ?best @nothing)
  (bind ?least 0.0)
  (for-each ?ntb-each ?things
    (bind ?ntb-off (+ (distance ?ntb-each ?one) (distance ?ntb-each ?other)))
    (if (or (unsubstantial ?best) (< ?ntb-off ?least))
        (then (bind ?best ?ntb-each) (bind ?least ?ntb-off))))
  ?best)

; WHAT A STORY NEEDS IS THINGS, never kinds of room: a drawer, a bed, a window, in whatever room it is. The kind of
; room, or of furniture, only says which of several it would rather have, and no town is refused for lacking it.

; (preferably ?things ?kind) - those of ?things that are of ?kind, or all of them when none is.
(define-func (preferably ?things ?kind)
  (bind ?found [])
  (for-each ?pr-each ?things
    (if (is-a ?pr-each ?kind) (then (bind ?found (concat ?found ?pr-each)))))
  (flip (empty ?found) ?things ?found))

; (preferably-in ?things ?kind) - those of ?things in a room of ?kind, or that are part of a piece of furniture of
; ?kind, or all of them when none is.
(define-func (preferably-in ?things ?kind)
  (bind ?found [])
  (for-each ?pi-each ?things
    (spatial ?pi-each space /env): ?pi-room
    (spatial ?pi-each parent /env): ?pi-whole
    (if (or (and (substantial ?pi-room) (is-a ?pi-room ?kind)) (and (substantial ?pi-whole) (is-a ?pi-whole ?kind)))
        (then (bind ?found (concat ?found ?pi-each)))))
  (flip (empty ?found) ?things ?found))

; (knows-job ?man ?job) - @self knows ?man, his own of him, by his job of the kind ?job, when he has one.
(define-func (knows-job ?man ?job)
  (if (substantial ?job) (then (begin-belief {?man job (o /invent ?job)}))))
