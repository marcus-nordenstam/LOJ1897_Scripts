; The movement gauntlet (movement.mc) under the real clock: one day, frame by frame at a locked
; dt, presented round the regular - he walks the navmesh, and so does whoever is within the
; bubble's range of him; the rest relocate at their walks' caps.

(include "movement.mc")

(define-list gauntlet
  setup movement
  seeds 4242
  start "1700-01-19-06"
  end "1700-01-19-22"
  clock real
  fps 10
  validate movement-validate
  deadline 13)
