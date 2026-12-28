; ----------------------------------------------------------------------------
; stock-larder ?kitchen - the cook's household provisioning, STOPGAPPED: he goes to his own
; kitchen and STOCK-LARDER conjures the basket the shopping errand (tasks/provision-task.mc)
; would have bought. Proposed by want-provisions-driver (drivers/provisioning-driver.mc).
; Deleted with actions/STOCK-LARDER.mc when shopping works.
; ----------------------------------------------------------------------------


(task {@self stock-larder ?kitchen}:?stock-larder
  (try-again-after 1 h)
  (belief-timeout 1 h)
  (tar ?)
  (and
    (try
      (belief (not (spatial @self space ?kitchen))
        (effects (maintain-proposal {@self enter-room ?kitchen}))))
    (try
      (belief (spatial @self space ?kitchen)
        (belief (provision-basket ?kitchen): ?basket
                (> ?basket 0))
        (bind ?spot (claim (rest-spot ?kitchen pile) pile))
        (when (substantial ?spot))
        (effects (maintain-proposal {@self STOCK-LARDER ?spot ?basket}))))
    (try
      (belief (spatial @self space ?kitchen)
        (belief (<= (provision-basket ?kitchen) 0))
        (effects (set-outcome ?stock-larder /succ))))
    (try
      (belief (spatial @self space ?kitchen)
        (belief (unsubstantial (rest-spot ?kitchen pile)))
        (effects (set-outcome ?stock-larder /fail))))
    (try
      (belief {@self STOCK-LARDER ? ? /succ /(caused-by ?stock-larder)}
        (effects (set-outcome ?stock-larder /succ))))))
