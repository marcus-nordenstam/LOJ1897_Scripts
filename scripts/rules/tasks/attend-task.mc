; ----------------------------------------------------------------------------
; attend ?occ - the DOING of occasion attendance (a task, not a goal): go to the
; venue and stay through the window. Shared by host and guest alike - co-presence
; at the venue IS the attendance every other attendee (and the detective trail)
; reads. The desire that RAISES this task - an invitation held / an occasion
; organized whose held-on date has come - lives in attend_think.mc; a wedding
; principal's extra vow duty is its own task (wed-task.mc). The physical work
; routes through go and the DWELL action, and the task concludes once the hours are over.
;
; ?occ is read straight off the task head; the venue + presence gate are roles
; (change-driven), and only the intra-day timing rides (when).
; ----------------------------------------------------------------------------

(task {@self attend ?occ}:?attend
  (belief-timeout 3 h)
  (category occasion)
  (hosts social reply occasion enter-talk)
  (construed-act social-act)
  (tar [k occasion] @object)
  (and
    ; ALARM: think again when the window opens.
    (try
      (role ?occ {?occ held-on ?held-on}
        (effects (set-occasion-alarm (held-on-start-hour ?held-on)))))

    ; GO: I know the venue and I am not there yet -> head to it (in the window).
    (try
      (role ?occ {?occ held-on ?held-on}
        (role ?venue {?occ venue ?venue}
          (belief (not (within-place @self ?venue))
            (when (due ?held-on (attend-prep-lead) 0))
            (effects (maintain-proposal {@self enter-building ?venue}))))))

    ; STAY: I am at the venue in the window -> dwell to its end. The stay IS the attendance.
    (try
      (role ?occ {?occ held-on ?held-on}
        (role ?venue {?occ venue ?venue}
          (belief (within-place @self ?venue)
            (when (due ?held-on (attend-prep-lead) 0))
            (effects (maintain-proposal {@self DWELL ?venue (held-on-end-hour ?held-on)}))))))

    ; OVER, having stayed: attended.
    (try
      (role ?occ {?occ held-on ?held-on}
        (role ?venue {?occ venue ?venue}
                     {@self DWELL ?venue ? /succ /caused_by ?attend /ever}
          (when (held-over ?held-on))
          (effects (set-outcome ?attend /succ)))))

    ; OVER, never having stayed: missed it.
    (try
      (role ?occ {?occ held-on ?held-on}
        (role ?venue {?occ venue ?venue}
                     -{@self DWELL ?venue ? /succ /caused_by ?attend /ever}
          (when (held-over ?held-on))
          (effects (set-outcome ?attend /fail)))))))
