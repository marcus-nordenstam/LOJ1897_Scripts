; ----------------------------------------------------------------------------
; invent-alias (action) - @self makes up a name to go by: a first name for his gender and a surname of
; ?class, from the names of a nationality drawn as the town's are, that nobody in the world holds. The
; name is no one's attr; the proposing task reads it off this act's `alias`.
; ----------------------------------------------------------------------------

(action {@self INVENT-ALIAS ?class}:?INVENT-ALIAS
  (motor mind-motor)
  (duration 10)
  (effects
    (sample-name (attr @self gender) (table-sample-weighted nationality_dist value weight) ?class): ?alias
    (check (substantial ?alias))
    (bb-write ?INVENT-ALIAS bbk-alias ?alias)
    (set-outcome ?INVENT-ALIAS /succ)))
