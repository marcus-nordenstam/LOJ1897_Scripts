; ----------------------------------------------------------------------------
; wander ?place - tour every room of ?place, a unit or a building, one room at a time, from
; inside it; a building's are the rooms no unit of it holds, its shared halls and stairs, never the
; homes and shops off them: its precondition is that he stands inside ?place, which enter-building achieves.
; He tours only the rooms he is free to enter: a private room only where he lives or works.
; Standing in a room shows him the doorways out of it, so the rooms he knows grow as he goes: he walks into one he has not toured, and the tour is done when every room of ?place he
; knows has been toured. Every room is reachable from every other, so a tour that has run out of
; known rooms has seen them all.
;
; The tally is private: a room is marked toured, keyed by this wander, on the room itself, once
; the walk this wander sent him on to it has ended - arrived, or failed. Marks are per distinct
; room, so passing back through a toured room counts for nothing, and the room he starts in is
; toured by a walk that arrives at once. A mark names the wander that made it, so the next
; wander reads an old mark as untoured and writes over it.
; ----------------------------------------------------------------------------

; ?room is one he tours in ?place: no unit's within it, and free for him to enter.
(define-func (on-tour ?place ?room)
  (and (eq (place-holding ?room) ?place) (free-to-enter ?room)))

; Every room of ?place that @self knows and is free to enter has been toured by ?wander.
(define-func (toured-all ?place ?wander)
  (bind ?untoured @nothing)
  (for-each ?room (spatial ?place rooms)
    (if (and (bb-none ?room bbk-toured ?wander) (on-tour ?place ?room))
      (then
        (bind ?untoured ?room)
        (break))))
  (unsubstantial ?untoured))

(task {@self wander ?place}:?wander
  (belief-timeout 1 h)
  (tar @excl ^building|^unit)
  (preconditions (inside ?place))
  (init
    (check (within-place @self ?place)))
  (and
    ; A room he knows and has not toured: he walks into it.
    (try
      (role ?room (spatial ?place rooms)
                  (bb-none ?room bbk-toured ?wander)
                  -{@self enter-room ?room /succ /(caused-by ?wander)}
                  -{@self enter-room ?room /fail /(caused-by ?wander)}
                  (on-tour ?place ?room)
                  (select (score (near @self ?room)) (policy roulette unknown-first))
        (effects (maintain-proposal {@self enter-room ?room} /tolerate-fail))))
    ; The walk arrived: the room is toured.
    (try
      (role ?room (spatial ?place rooms)
                  {@self enter-room ?room /succ /(caused-by ?wander)}
                  (bb-none ?room bbk-toured ?wander)
        (effects (bb-write ?room bbk-toured ?wander))))
    ; The walk failed: the room is toured as far as it ever will be.
    (try
      (role ?room (spatial ?place rooms)
                  {@self enter-room ?room /fail /(caused-by ?wander)}
                  (bb-none ?room bbk-toured ?wander)
        (effects (bb-write ?room bbk-toured ?wander))))
    (try
      (belief (toured-all ?place ?wander))
      (effects (set-outcome ?wander /succ)))))
