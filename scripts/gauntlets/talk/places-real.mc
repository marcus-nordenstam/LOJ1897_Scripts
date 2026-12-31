; The places gauntlet (places.mc) under the real clock: a morning, frame by frame at a locked dt,
; presented round the doorway caller, the street pair within the bubble with him.

(include "places.mc")

(define-list gauntlet
  setup places
  seeds 4242
  start "1700-01-19-06"
  end "1700-01-19-12"
  clock real
  fps 10
  validate places-validate-real
  deadline 4)
