; ----------------------------------------------------------------------------
; EXPRESS ?shown - @self holds on his face what he shows between lines (face_and_feeling 4.4):
; ?shown the (face <emotion kind> <strength> ..) compose-face-driver gives it (shown-feelings). It
; holds until the driver gives a new face; a line said meanwhile shows its own sentences over it.
; ----------------------------------------------------------------------------

(action {@self EXPRESS ?shown}:?EXPRESS
  (belief-timeout 1 h)
  (flags expressive)
  (motor face-motor)
  (presentation
    (proc-anim express)
    (preroll 0.0) (in 0.5) (out 0.5))
  (duration (seconds 1 h))
  (cap-outcome succ))
