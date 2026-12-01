; ----------------------------------------------------------------------------
; dwell (action) - THE shared stay-put primitive: be at ?place UNTIL the
; hour ?until, for whatever reason the proposing think holds (an occasion
; window, idling at home, manning a post between duties, waiting on a meal).
; The aux is an ABSOLUTE boundary hour, never a duration: an interrupted
; dwell's surviving proposal re-aims at the SAME boundary on resumption (the
; action recomputes the minutes at each promotion - the stay's physics). The
; proposer's (when) window must fell the bout at its own boundary, so a stale
; ?until never survives into the next block. Hour 24 is the coming midnight.
; ----------------------------------------------------------------------------


; STAYING PUT IS NOT IDLING. A dwell is proposed for a reason - manning a post between
; duties, waiting out an occasion - so it stays in its proposer's band and competes there
; like any other act; a post-stay sits at the band's floor (fallback), below every duty.
(action {@self DWELL ?place ?until}:?DWELL
  (belief-timeout 1 h)
  (motor legs-motor)
  (duration (seconds (minutes-until-hour (modulo ?until k-clock-hours)) min))
  (cap-outcome succ))

; The clock hours of a day: (time hour) runs from 0 to one less.
(define-const k-clock-hours 24)
