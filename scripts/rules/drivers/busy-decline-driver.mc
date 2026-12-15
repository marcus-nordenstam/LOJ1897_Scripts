; ----------------------------------------------------------------------------
; busy-decline (driver). A hail he would take up for what it is worth to him (drivers/answer-hail-driver.mc)
; that task selection puts below something he is doing, he turns down at once: what outbid taking it up
; is his reason, named in his refusal ("I must ..", under-way), and he owes the hailer a hail of his own
; (tasks/turn-down-task.mc). The refusal is a few words said over his shoulder (flags pausing), so the
; act that outbid the take-up goes on. The decision is made, so the refusal bids unbeatable. A hail he
; has a reason to take up (answers-by-reason) is declined the same way when something keener outbids
; even that - a woman in labour turns her husband down - and one outbid by a word of his own - a line, a
; hail, an answer - waits for it: he answers once he has said it.
; ----------------------------------------------------------------------------

(driver busy-decline-driver
  (role ?talk (bb-public-every ?talk bbk-hail @self)
    (role ?speaker (bb-public-read-rec ?talk bbk-hail @self hailer)
      (bind (outbids {@self take-up ?speaker}) ?away)
      (when (and (hailed-in ?talk) (may-answer ?speaker) (substantial ?away)
                 (not (in-exclusive-group ?away verbal-act))))
      (declare-utility unbeatable)
      (effects
        (bind (under-way ?away) ?reason)
        (maintain-proposal {@self turn-down ?speaker (formulaic [k excused-refusal] ?reason)} /quit-trying-on-fail)))))
