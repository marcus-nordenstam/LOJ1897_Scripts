; ----------------------------------------------------------------------------
; draw-shift - one of the authored shifts of ?job-kind (the [k job] week when the kind
; has none), drawn at random. A ledger line is established with its shift, and the offer
; letter quotes it; stamp-shift-hours (funcs/founding.mc) turns it into working-hours beliefs.
; A func, not a macro: its rows and bounds live in its own slots, not the caller's.
; ----------------------------------------------------------------------------

; ----------------------------------------------------------------------------
; on-shift - the working hours ?hours are on, or about to be: the condition the work task
; and the recruit-staff round each run under, read by their (when ..) and inverted in their
; (cease ..). The lead is part of it because a duty is taken up while the man is still at home.
; ----------------------------------------------------------------------------

(define-func on-shift (?hours)
  (due ?hours k-work-lead-hours 0))

; current-shift - the one of ?job's working hours that is on, or about to be; @false when none
; is, so a (:) bind of it ends the rung.
(define-func current-shift (?job)
  (bind @nothing ?cs-hours)
  (for-each ?wh (every {?job working-hours ?})
    (bind ?wh.target ?cs-each)
    (if (on-shift ?cs-each)
        (then (bind ?cs-each ?cs-hours))))
  (flip (substantial ?cs-hours) ?cs-hours @false))

; (on-shift ?hours): the hours before a shift starts a man sets out for work.
(define-const k-work-lead-hours 2.0)
