; ----------------------------------------------------------------------------
; FORCE-ENTRY ?door - break a locked door: it swings open and stays broken, unlocked and ajar.
; Does NOT move the actor inside - it only breaches the way, and the go-to that wanted him through
; crosses it. A permanent, perceivable change (a forced door stays broken).
; ----------------------------------------------------------------------------

(action {@self FORCE-ENTRY ?door}:?FORCE-ENTRY
  (flags happening)
  (motor body-motor)
  (track-skill-level illicit)
  (tar ^door) (duration (seconds 2 min))
  (effects
    (check (spatial @self can-reach ?door /env))
    (articulate ?door 1.0 @self)
    (set-attr ?door integrity broken)
    (set-attr ?door lock-status unlocked)
    (set-attr ?door opening-status ajar)
    (set-outcome ?FORCE-ENTRY /succ)))
