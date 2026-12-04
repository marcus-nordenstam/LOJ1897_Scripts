; ----------------------------------------------------------------------------
; work ?wp - the day's WORK task (a bodyless umbrella, never an action), spawned by
; day-work (drivers/work-attendance-driver.mc) on the shift. Its running requirement (at-place,
; funcs/preconditions.mc) takes him to the workplace and holds him within its premises while it runs;
; its tries fan the shift into the held duties' tasks.
;
; IT IS PART OF HIS SHIFT, the activity of the org's working hours there (a [k shift], made the
; first time he works them, and found again by work-shift, funcs/shifts.mc). Whoever stands in his
; space at a workplace open to the public - a customer at the bar or the counter - takes part in it
; by being there (present-at, funcs/talk.mc): a talk begun by a hail between the two is started
; within it, and never competes with his work.
;
; THE CONDITION THE TASK RUNS UNDER is its own and not any proposer's: while the shift is on
; or about to be. The job, its org and the shift window sit on the SPINE, where every rung
; reads them - the ?job role is CONSTRAINED to the job whose org's workplace IS ?wp (an actor
; holds plural jobs by design). The moment the window stops holding the task stops firing,
; and the (cease ..) is where it says what that meant: the day's work concluded.
;
;   spawn_recruit_staff : while the wage book shows an open staff line, or a notice of the
;                         org's still stands, begin the held recruit-staff duty performance
;                         (one drive at a time). The round concludes every day, so this
;                         re-spawns it each workday for as long as either is true.
; ----------------------------------------------------------------------------

(task {@self work ?wp}:?work
  (belief-timeout 10 h)
  (construed-act toil-act)
  (activity (work-shift ?wp))
  (tar [k structure|org|space] @object)
  (running-requirements (at-place ?wp))
  (role ?job {@self job ?job}
    (role ?org {?job org ?org}
               {?org workplace ?wp}
      (when (latch-eval (current-shift ?job): ?hours)
            (on-shift ?hours))
      (cease (if (not (on-shift ?hours))
                 (then (set-outcome ?work /succ))))
      (and
        (try
          (effects (o [k shift] {@o org ?org} {@o held-on ?hours})))
        (try
          (lock)
          (rng-stream employment)
          (role ?duty-org {@self duty-to ?duty-org recruit-staff}
                     -{?duty-org isa [k household]}
                     {?duty-org record ?}
            ; The BOOK is the headcount - an empty worker cell is an open post - so nothing here
            ; consults a config table the officer has no way of knowing. The standing-notice leg
            ; is what brings him back to take a filled post's advert down.
            (role ?reg {?duty-org employee-register ?reg}
              ; A MAN AT THE COUNTER keeps the book open too: the duty that ended the minute the
              ; last seat filled left the applicants still standing there unanswered, and a man
              ; holding an offer with nobody keeping the book comes back every day (measured).
              (when (or (table-match (attr ?reg writing) worker @nothing)
                             {?duty-org display-ad ?}
                             (> (count (every {? accept-job-offer ?})) 0)))
              (effects
                       (maintain-proposal {@self recruit-staff ?duty-org})))))))))
