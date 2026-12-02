; ----------------------------------------------------------------------------
; FORCE-ENTRY ?door - break a locked door: it swings open and stays broken, unlocked and ajar.
; Does NOT move the actor inside - it only breaches the way, and the go-to that wanted him through
; crosses it. A permanent, perceivable change (a forced door stays broken).
; ----------------------------------------------------------------------------

(action {@self FORCE-ENTRY ?door}:?FORCE-ENTRY
  (within-reach)
  (salient)
  (salient-after 2 h)
  (salient-around 100 1 h)
  (motor body-motor)
  (track-skill-level [k illicit])
  (tar [k door] @object) (duration (seconds 2 min))
  (effects
    (check (spatial @self can-reach ?door /env))
    (articulate ?door 1.0)
    (set-attr ?door integrity [k broken])
    (set-attr ?door lock-status [k unlocked])
    (set-attr ?door opening-status [k ajar])
    (set-outcome ?FORCE-ENTRY /succ)))
