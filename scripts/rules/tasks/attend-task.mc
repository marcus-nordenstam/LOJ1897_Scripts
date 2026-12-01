; ----------------------------------------------------------------------------
; attend ?occ - the DOING of occasion attendance (a task, not a goal): go to the
; venue and stay through the window. Shared by host and guest alike - co-presence
; at the venue IS the attendance every other attendee (and the detective trail)
; reads. The desire that RAISES this task - an invitation held / an occasion
; organized whose held-on date has come (drivers/attend-driver.mc), or a household's
; meal at its table (drivers/household-table-driver.mc) - is its proposer's; a wedding
; principal's extra vow duty is its own task (wed-task.mc). A meal is held at its home's
; table, the kitchen (occasion-place). The physical work routes through go and the DWELL
; action, and the task concludes once the occurrence it was begun for is over. It is a
; GATHERING: it holds the body and hosts the talk's acts and the hail beside it.
;
; ?occ is read straight off the task head; the venue + presence gate are roles
; (change-driven), and only the intra-day timing rides (when).
; ----------------------------------------------------------------------------

(task {@self attend ?occ}:?attend
  (belief-timeout 3 h)
  (category occasion)
  (hosts social reply occasion enter-talk hail)
  (construed-act social-act)
  (tar [k occasion] @object)
  (and
    ; GO: I am not where it is held yet -> head there (in the window): into the venue, or into the
    ; room a meal is held in, its table.
    (try
      (role ?occ {?occ held-on ?held-on}
        (role ?venue {?occ venue ?venue}
          (bind (occasion-place ?occ ?venue) ?place)
          (when (due ?held-on k-attend-prep-lead 0)
                (not (is-a ?place [k room]))
                (not (at-occasion-place ?place)))
          (effects (maintain-proposal {@self enter-building ?place})))))
    (try
      (role ?occ {?occ held-on ?held-on}
        (role ?venue {?occ venue ?venue}
          (bind (occasion-place ?occ ?venue) ?place)
          (when (due ?held-on k-attend-prep-lead 0)
                (is-a ?place [k room])
                (not (at-occasion-place ?place)))
          (effects (maintain-proposal {@self enter-room ?place})))))

    ; STAY: I am where it is held in the window -> dwell to its end. The stay IS the attendance.
    (try
      (role ?occ {?occ held-on ?held-on}
        (role ?venue {?occ venue ?venue}
          (bind (occasion-place ?occ ?venue) ?place)
          (when (due ?held-on k-attend-prep-lead 0)
                (at-occasion-place ?place))
          (effects (maintain-proposal {@self DWELL ?place (occurrence-end-hour ?held-on)})))))

    ; OVER, having stayed: attended.
    (try
      (role ?occ {?occ held-on ?held-on}
        (role ?place {@self DWELL ?place ? /succ /caused_by ?attend /ever}
          (when (occasion-over ?held-on ?attend))
          (effects (set-outcome ?attend /succ)))))

    ; OVER, never having stayed: missed it.
    (try
      (role ?occ {?occ held-on ?held-on}
        (belief -{@self DWELL ? ? /succ /caused_by ?attend /ever}
          (when (occasion-over ?held-on ?attend))
          (effects (set-outcome ?attend /fail)))))))

; (occurrence-end-hour ?held-on) - the hour after the last minute of the occurrence of ?held-on on now,
; or next: a one-off occasion's hours, or the meal of a weekly one.
(define-func occurrence-end-hour (?held-on)
  (+ (hour (next-end ?held-on (time seconds))) 1))

; (occasion-over ?held-on ?attend) - the occurrence of ?held-on that ?attend, running, was begun for
; has ended.
(define-func occasion-over (?held-on ?attend)
  (> (time seconds) (next-end ?held-on (- (time seconds) (elapsed /seconds ?attend)))))

; (occasion-place ?occ ?venue) - where ?occ, held at ?venue, is held: a meal at its venue's table, the
; kitchen, when the venue has one; anything else anywhere in the venue.
(define-func occasion-place (?occ ?venue)
  (bind (flip (is-a ?occ [k meal]) (spatial ?venue room [k kitchen]) @nothing) ?op-table)
  (flip (substantial ?op-table) ?op-table ?venue))

; (at-occasion-place ?place) - @self is at ?place: within it, a building or unit, or in it, a room.
(define-func at-occasion-place (?place)
  (or (within-place @self ?place) (spatial @self space ?place)))
