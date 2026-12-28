; ----------------------------------------------------------------------------
; attend ?occ - the DOING of occasion attendance (a task, not a goal): go to the
; venue and stay through the window. Shared by host and guest alike - co-presence
; at the venue IS the attendance every other attendee (and the detective trail)
; reads. The desire that RAISES this task - an invitation held / an occasion
; organized whose held-on date has come (drivers/attend-driver.mc), or a household's
; meal at its table (drivers/household-table-driver.mc) - is its proposer's; a wedding
; principal's extra vow duty is its own task (wed-task.mc). A meal is held at its home's
; table, the kitchen (occasion-place). Its running requirement (at-place, funcs/preconditions.mc) is the
; attendance: it takes him there, and holds him within the premises while it runs; his own acts under
; it never break it, and any other top-task that would take him away must outbid the attending. It
; concludes once the occurrence it was begun for is over, or, at a meal at a table he lingers at after
; eating (thinks/linger-think.mc), once his lingering is done.
; ----------------------------------------------------------------------------

(task {@self attend ?occ}:?attend
  (try-again-after 1 h)
  (belief-timeout 3 h)
  (construed-act social-act)
  (tar ^occasion)
  (success-cond (lingered-out ?occ))
  (running-requirements (at-place (occasion-place-of ?occ)))
  (try
    (role ?occ {?occ held-on ?held-on}
      (when (occasion-over ?held-on ?attend))
      (effects (set-outcome ?attend /succ)))))

; (lingered-out ?occ) - ?occ is a meal at a table @self lingered at (thinks/linger-think.mc) and lingers
; at no more: his time at it is up, so attending it is done.
(define-func lingered-out (?occ)
  (and (is-table-meal ?occ) (unsubstantial (any {@self take-part ?occ diner}))))

; (occasion-place-of ?occ) - where ?occ is held (occasion-place), its venue read off it.
(define-func occasion-place-of (?occ)
  (bind ?venue (any /most-substantial {?occ venue ?}))
  (flip (is-belief ?venue) (occasion-place ?occ ?venue.target) @nothing))

; (occurrence-end-hour ?held-on) - the hour after the last minute of the occurrence of ?held-on on now,
; or next: a one-off occasion's hours, or the meal of a weekly one.
(define-func occurrence-end-hour (?held-on)
  (+ (hour (next-end ?held-on (time seconds))) 1))

; (occasion-over ?held-on ?attend) - the occurrence of ?held-on that ?attend, running, was begun for
; has ended.
(define-func occasion-over (?held-on ?attend)
  (> (time seconds) (next-end ?held-on (- (time seconds) (elapsed /seconds ?attend)))))

; (occasion-place ?occ ?venue) - where ?occ, held at ?venue, is held: a meal at its venue's table, the
; kitchen, when the venue has one; a meal held at a table, the room the table stands in; anything else
; anywhere in the venue.
(define-func occasion-place (?occ ?venue)
  (bind ?op-table (flip (is-a ?occ meal) (spatial ?venue room kitchen) @nothing))
  (cond (case (substantial ?op-table) ?op-table)
        (case (is-a ?venue table) (tolerate (spatial ?venue space)))
        (else ?venue)))

; (at-occasion-place ?who ?place) - ?who is at ?place as @self knows: within it, a building or unit, or
; in it, a room.
(define-func at-occasion-place (?who ?place)
  (and (substantial ?place) (or (within-place ?who ?place) (spatial ?who space ?place))))
