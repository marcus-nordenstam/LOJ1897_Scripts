; ----------------------------------------------------------------------------
; BREAK-WINDOW ?win - smash a window: it stays where it stands, broken - a permanent passable
; gap, so the leaf is not swung and its opening-status is left as it was. Like FORCE-ENTRY it
; only breaches the way; the go-to that wanted him through crosses it.
; ----------------------------------------------------------------------------

(action {@self BREAK-WINDOW ?win}:?BREAK-WINDOW
  (within-reach)
  (salient)
  (salient-after 2 h)
  (salient-around 100 1 h)
  (motor body-motor)
  (track-skill-level [k illicit])
  (tar [k window] @object) (duration (seconds 1 min))
  (effects
    (check (spatial @self can-reach ?win /env))
    (set-attr ?win integrity [k broken])
    (set-outcome ?BREAK-WINDOW /succ)))
