; ----------------------------------------------------------------------------
; draw-shift - one of the authored shifts of ?job-kind (the job week when the kind
; has none), drawn at random. A ledger line is established with its shift, and the offer
; letter quotes it; stamp-shift-hours (funcs/founding.mc) turns it into working-hours beliefs.
; A func, not a macro: its rows and bounds live in its own slots, not the caller's.
; ----------------------------------------------------------------------------

; ----------------------------------------------------------------------------
; on-shift - the working hours ?hours are on, or about to be: the condition the work task
; and the recruit-staff round each run under, read by their (when ..) and inverted in their
; (cease ..). The lead is part of it because a duty is taken up while the man is still at home.
; ----------------------------------------------------------------------------

(define-func (on-shift ?hours)
  (due ?hours k-work-lead-hours 0))

; current-shift - the one of ?job's working hours that is on, or about to be; @false when none
; is, so a (:) bind of it ends the rung.
(define-func (current-shift ?job)
  (bind ?cs-hours @nothing)
  (for-each ?wh (every {?job working-hours ?})
    (bind ?cs-each ?wh.target)
    (if (on-shift ?cs-each)
        (then (bind ?cs-hours ?cs-each))))
  (flip (substantial ?cs-hours) ?cs-hours @false))

; (on-shift ?hours): the hours before a shift starts a man sets out for work.
(define-const k-work-lead-hours 2.0)

; (job-shift ?org ?wp ?hours) - the shift worked for ?org at its workplace ?wp in the hours ?hours: one for
; every man who works them (ontology/concepts.mon), held at the workplace's building or unit, its venue.
(define-func (job-shift ?org ?wp ?hours)
  (o shift {@o org ?org} {@o held-on ?hours}): ?shift
  (bind ?venue (place-holding ?wp))
  (if (and (substantial ?venue) (unsubstantial (venue-of ?shift)))
      (then (begin-belief {?shift venue ?venue})))
  ?shift)
