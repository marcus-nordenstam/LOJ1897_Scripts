; ----------------------------------------------------------------------------
; work-attendance - the daily WORK-ATTENDANCE drivers, reading the job @self holds (a duty).
; The shift itself is tasks/work-task.mc.
;
; The labour market (employment.mc / business.mc / apprenticeship.mc) mints the
; job beliefs but never moves anyone. day-work proposes the day's work task while
; the job's working hours are on or about to be (current-shift); the work task's own
; running requirement takes him to the workplace and keeps him there (tasks/work-task.mc).
; A missing job / workplace / shift fails the gate (no job, or a day off -> no work).
; Its duty-band value is scaled by industriousness and stress.
; ----------------------------------------------------------------------------

; A MAINTENANCE rung. Its (when) binds ?hours, the working hours on or about to be, as an ONSET
; step: wrapped in (latch-eval ...) it runs at the fire and is SKIPPED on the hold test (which
; restores the fire-time binding). on-shift, read live against the latched hours, owns the cease.

(driver day-work-driver
  (belief {@self industriousness ?industriousness}
    (role ?job {@self job ?job}
    (role ?org {?job org ?org}           ; PRODUCED-RESTRICTED: ?org threaded off ?job (unified)
      (role ?wp {?org workplace ?wp}
        (when (latch-eval (current-shift ?job): ?hours)
              (on-shift ?hours))
        (declare-utility duty (* k-work-drive-value (* (clamp (+ 1.0 (delib-ctr ?industriousness k-drive-trait-swing)) 0.0 2.0)
                                                   (clamp (+ 1.0 (delib-ctrc (any /most-substantial {@self stress ?=0.5}).target (- 0.0 k-drive-mood-swing))) 0.0 2.0))))
        ; SPAWN the day's WORK TASK (tasks/work-task.mc): its performance tries fan the shift
        ; into the held duties' tasks; its (cease ..) concludes it once the shift is over.
        ; MAINTAINED on the shift window alone: arrival is latched at onset, so leaving for an
        ; errand never withdraws the day's work.
        (effects (maintain-proposal {@self work ?wp} /(activity (held-role worker)))))))))

; Routine-drive tilt swings (worship / work). Larger than the crime buckets': a
; drive aspect carries ONE or TWO trait rows, so each needs a wider spread to give
; the diligent-vs-shirker / devout-vs-lax spread off a single trait.
; The in-band VALUE a work shift carries before the disposition tilt.
(define-const k-work-drive-value 600.0)

(define-const k-drive-mood-swing 0.3)
