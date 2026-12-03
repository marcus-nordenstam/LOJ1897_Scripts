; ----------------------------------------------------------------------------
; christen (action) - @self names ?child: the surname of ?family-name - its father's name, or hers
; when she does not know his - and a first name for its gender from the names of that surname's
; nationality that nobody in the world holds with it yet. It is handed a name, never a man, so it
; never fails for want of reaching him. The
; name is the child's (an attr); what @self comes to believe of it is the proposing task's,
; which reads it off this act's `name`.
; ----------------------------------------------------------------------------

(action {@self CHRISTEN ?child ?family-name}:?CHRISTEN
  (motor mouth-motor)
  (duration 10)
  (effects
    (check (unsubstantial (attr ?child name)))
    (sample-name (attr ?child gender) ?family-name): ?name
    (check (substantial ?name))
    (set-attr ?child name ?name)
    (bb-write ?CHRISTEN bbk-name ?name)
    (set-outcome ?CHRISTEN /succ)))
