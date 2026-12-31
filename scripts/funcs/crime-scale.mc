; ----------------------------------------------------------------------------
; crime-scale.mc - the global crime-rate throttle every aggressive-category (chance ..) multiplies
; by: the run's crime-scale option where it names one (a gauntlet sets 1), else the corpus
; default.
; ----------------------------------------------------------------------------

(define-func /inline crime-scale ()
  (run-crime-scale k-crime-scale-default))

; The crime-scale where the run names none (funcs/crime-scale.mc).
(define-const k-crime-scale-default 0.1)
