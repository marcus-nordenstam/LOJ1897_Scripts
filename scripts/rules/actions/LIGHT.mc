; ----------------------------------------------------------------------------
; LIGHT ?lamp - @self lights ?lamp, a lamp within his reach: its flame is alight. A lamplighter's round
; is lamps lit one after another; nothing in the town proposes it yet.
; ----------------------------------------------------------------------------

(action {@self LIGHT ?lamp}:?LIGHT
  (flags happening)
  (motor right-hand-motor)
  (tar @excl [k lighting] @object)
  (duration 3)
  (belief-timeout 1 min)
  (init
    (check (spatial @self can-reach ?lamp /env)))
  (effects
    (set-attr ?lamp light-status [k alight])
    (set-outcome ?LIGHT /succ)))
