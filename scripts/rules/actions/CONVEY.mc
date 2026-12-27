; ----------------------------------------------------------------------------
; CONVEY ?corpse (action) - @self lays the body he bears on the floor beside him: in a church, where a priest
; perceives it (tasks/convey-corpse-task.mc), or by a man he introduces it to (tasks/introduce-task.mc).
; The body is moved there from wherever it lies, not carried through the streets.
; ----------------------------------------------------------------------------

(action {@self CONVEY ?corpse}:?CONVEY
  (construed-act toil-act)
  (motor body-motor)
  (duration (seconds 15 min))
  (effects
    (relocate ?corpse (find-spot ?corpse /(on-floor-of (spatial @self space)) /(near @self)))
    (set-outcome ?CONVEY /succ)))
