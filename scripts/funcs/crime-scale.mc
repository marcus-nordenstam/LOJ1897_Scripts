; ----------------------------------------------------------------------------
; crime-scale.mc - the global crime-rate throttle every aggressive-category (chance ..) multiplies
; by: the run config's crime-scale key where it names one (a gauntlet sets 1), else the corpus
; default.
; ----------------------------------------------------------------------------

(define-func /inline crime-scale ()
  (run-crime-scale k-crime-scale-default))
