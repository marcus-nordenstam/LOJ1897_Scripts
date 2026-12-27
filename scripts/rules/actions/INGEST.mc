; ----------------------------------------------------------------------------
; INGEST - a draught or a mouthful of ?thing goes down.
; What it takes from the vessel is not built (Merlin docs/plans/action_unification_plan.md section 6).
; ----------------------------------------------------------------------------

(action {@self INGEST ?thing}:?INGEST
  (motor mouth-motor)
  (tar @excl)
  (duration 0)
  (presentation
    (preroll 0) (in 0) (out 0))

  (effects
    (set-outcome ?INGEST /succ)))
