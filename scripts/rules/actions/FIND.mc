; ----------------------------------------------------------------------------
; FIND ?thing - @self comes on ?thing where it lies: the find, at the spot it was found at. What a
; man is told of a find ("this knife was found on the cove path") is this act, its finder @unknown
; when nobody said who; the means link reads it (funcs/links.mc). The player's evidence card is
; one; nothing in the town proposes it yet.
; ----------------------------------------------------------------------------

(action {@self FIND ?thing}:?FIND
  (belief-timeout 1 min)
  (duration 0.5)
  (motor eyes-motor)
  (tar @excl [k physical-object] @object)
  (effects
    (set-outcome ?FIND /succ)))
