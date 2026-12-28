; ----------------------------------------------------------------------------
; dwell (action) - THE shared stay-put primitive: be at ?place UNTIL the
; hour ?until, for whatever reason the proposing rule holds (a church service,
; a drink at the bar, a rest, heeding a speaker).
; The aux is an ABSOLUTE boundary hour, never a duration: an interrupted
; dwell's surviving proposal re-aims at the SAME boundary on resumption (the
; action recomputes the minutes at each promotion - the stay's physics). The
; proposer's (when) window must fell the bout at its own boundary, so a stale
; ?until never survives into the next block. Hour 24 is the coming midnight.
; ----------------------------------------------------------------------------


; STAYING PUT IS NOT IDLING. A dwell is proposed for a reason - waiting out a service, a
; drink, a speaker's line - so it is part of what its proposer does and rides its utility like
; any other act. Staying at a post is the post's task's own running requirement, never a dwell.
(action {@self DWELL ?place ?until}:?DWELL
  (try-again-after 10 min)
  (flags procedural-locomotion-proc standing-posture)
  (belief-timeout 1 h)
  (motor legs-motor)
  (presentation
    (preroll 0.0) (in inherit) (out inherit))
  (duration (seconds (minutes-until-hour (modulo ?until k-clock-hours)) min))
  (cap-outcome succ))

; The clock hours of a day: (time hour) runs from 0 to one less.
(define-const k-clock-hours 24)
