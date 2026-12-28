; ----------------------------------------------------------------------------
; knock ?door ?housemate - @self, locked out, knocks at ?door and waits for ?housemate to open it. Done
; when it is locked no more; nobody coming while he waits, he has no way forward and gives it up.
; ----------------------------------------------------------------------------

(task {@self knock ?door ?housemate}:?knock
  (try-again-after 1 h)
  (belief-timeout 15 min)
  (tar ^door)
  (aux ^human)
  (success-cond (not (barred-locked ?door)))
  (sequence
    (stage
      (bind ?before (claim (passage-stance ?door)))
      (effects
        (if (not (spatial @self can-reach ?door /env))
            (then (maintain-proposal {@self go-to ?before on-spot})))))
    (stage
      (belief (spatial @self can-reach ?door /env))
      (effects (maintain-proposal {@self KNOCK ?door})))
    (stage
      (wait-on ?housemate let-in k-knock-answer-minutes min)
      (belief (not (barred-locked ?door)))
      (effects (set-outcome ?knock /succ)))))
