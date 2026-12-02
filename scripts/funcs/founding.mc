; fill-post - @self takes a job: his name goes into the vacant line's worker cell, IN
; PLACE. The line must not move - a job IS its line on this ledger, so striking and
; re-appending would hand the advertised job to a different line and the notice would
; never come down. No vacant line of that kind (a head's seat, a job outside the
; establishment) -> nothing to fill, so a line is added, numbered after the last.
; Already on the book for it -> nothing to do (a second signing never duplicates a line).
;
; Signing a man on SPENDS whatever promise stood against the line: the offer has been
; taken up, so the pencil goes and the seat is his outright.
(define-func fill-post (?reg ?job-kind ?level)
  (if (not (table-match (attr ?reg writing) worker (name @self) job ?job-kind))
      (then
        (if (not (table-set ?reg (where worker @nothing job ?job-kind)
                                 worker (name @self) level ?level
                                 hiring-date (time date)
                                 offered @nothing offer-date @nothing))
            (then
              (bind 0 ?fp-line)
              (for-each-row (attr ?reg writing) [/job-id ?fp-seen]
                (bind ?fp-seen ?fp-line))
              (table-add ?reg job-id (+ ?fp-line 1)
                              worker (name @self) job ?job-kind level ?level
                              hiring-date (time date)
                              shift (draw-shift ?job-kind)))))))

; stamp-shift-hours - the working-hours beliefs of ONE authored shift of ?job-kind on ?job
; (the [k job] week when the kind has none), one per row: what a reader of the offer letter
; mints from its shift line, and what the officer holds of the seat he keeps.
(define-func stamp-shift-hours (?job ?job-kind ?ssh-shift)
  (do
    (flip (table-match occupation_shifts job ?job-kind) ?job-kind [k job]): ?ssh-key
    (for-each-row occupation_shifts
        [/job ?ssh-j] [/shift-id ?ssh-sid] [/working-hours ?ssh-hours]
      (if (and (= ?ssh-j ?ssh-key) (= ?ssh-sid ?ssh-shift))
          (then (begin-belief {?job working-hours ?ssh-hours}))))))

(define-func draw-shift (?job-kind)
  (flip (table-match occupation_shifts job ?job-kind) ?job-kind [k job]): ?key
  (bind 0 ?top)
  (for-each-row occupation_shifts [/job ?j] [/shift-id ?sid]
    (if (and (= ?j ?key) (> ?sid ?top))
        (then (bind ?sid ?top))))
  (random-int 0 ?top))
