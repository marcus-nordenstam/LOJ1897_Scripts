; ----------------------------------------------------------------------------
; CLOSE ?thing - OPEN's mirror: the part slides or swings back to its shut pose, and it
; reads shut only when it arrives there - a half-shut door is still a passable gap.
; ----------------------------------------------------------------------------


(action {@self CLOSE ?thing}:?CLOSE
  (within-reach)
  (motor right-hand-motor)
  (tar [k physical-object] @object @excl)
  (duration k-open-seconds)
  (cap-outcome succ)
  (presentation
    (anim right_hand_grip)
    (preroll 0.0) (in 0.2) (out 0.2))

  (init
    (check (spatial @self can-reach ?thing /env)))

  (effects
    (bind (max 0.0 (- (attr ?thing open-amount) (/ (act-dt) k-open-seconds))) ?amount)
    (articulate ?thing ?amount)
    (if (<= ?amount 0.0)
        (then
          (set-attr ?thing opening-status [k shut])
          (set-outcome ?CLOSE /succ)))))
