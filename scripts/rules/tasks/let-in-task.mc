; ----------------------------------------------------------------------------
; let-in ?caller ?door - @self goes to ?door, where ?caller knocks, and unlocks it: he comes in by it.
; ----------------------------------------------------------------------------

(task {@self let-in ?caller ?door}:?let-in
  (try-again-after 10 min)
  (belief-timeout 10 min)
  (tar ^human)
  (aux ^door)
  (success-cond (not (barred-locked ?door)))
  (sequence
    (stage
      (bind ?near (passage-near-side ?door))
      (effects
        (if (not (in-near-room ?door))
            (then (maintain-proposal {@self enter-room ?near})))))
    (stage
      (bind ?before (claim (passage-stance ?door)))
      (effects
        (if (not (spatial @self can-reach ?door /env))
            (then (maintain-proposal {@self go-to ?before on-spot})))))
    (stage
      (belief (spatial @self can-reach ?door /env))
      (effects
        (if (barred-locked ?door)
            (then (maintain-proposal {@self UNLOCK ?door})))))))
