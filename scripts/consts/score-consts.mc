; ----------------------------------------------------------------------------
; score-consts.mc - the motive scores' constants.
; ----------------------------------------------------------------------------

; --- Layer 0: numeric / belief primitives -----------------------------------




; --- Layer 1: single-quantity readings ---------------------------------------






; The warmth at or below which the self detests someone.
(define-const k-detest-warmth-max -2.0)





; --- Layer 1: named trait tails (who is CAPABLE of what) --------------------



; --- Layer 2: the propensity product -----------------------------------------

; The global crime-rate throttle every aggressive-category (chance ...) multiplies by: the run
; config's crime-scale key where it names one (a gauntlet sets 1), else this corpus default.
(define-const k-crime-scale-default 0.1)
(define-macro crime-scale ()
  (run-crime-scale k-crime-scale-default))



; --- Layer 3: betrayal blame (betrayal-kill.mc) ------------------------------







