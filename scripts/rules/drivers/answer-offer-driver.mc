; ----------------------------------------------------------------------------
; answer-offer (driver). An offer - a thing ?giver holds out to @self in a talk they are both in, its
; record on the board of the exchange it is made in (funcs/exchange.mc) - is ALWAYS answered, as a hail
; is (drivers/answer-hail-driver.mc), once the two talk: an offer a hail's opening made is answered after
; the hail is. Taking it is never unbeatable: it competes with what he is doing
; at its real price, which a reason sets high (takes-by-reason: it came with the hail he took up, which
; stated it, or he holds ?giver owes him the money; receive-reason-utility). A refusal is a decision made
; and bids unbeatable: the line offered it to buy his silence and he is honest, "Keep your money"; he is
; averse to ?giver, "Keep it". Else taking it is weighed at what it is to him (offer-utility); outbid, he
; turns it down at once naming what outbid it (drivers/busy-decline-offer-driver.mc). Taking is
; tasks/receive-task.mc, turning down tasks/turn-down-task.mc, and once begun either finishes.
; ----------------------------------------------------------------------------

(driver answer-offer-driver
  (role ?exchange (bb-public-every ?exchange bbk-offer @self)
    (role ?giver (bb-public-read-rec ?exchange bbk-offer @self giver)
      (when (and (offered-by ?giver) (in-same-talk @self ?giver)))
      (preemptive-or
        (try
          (when (takes-by-reason ?giver))
          (bind (receive-reason-utility ?giver) ?reason)
          (declare-utility (utility-band ?reason) (utility-value ?reason))
          (effects (maintain-proposal {@self receive ?giver} /quit-trying-on-fail [/activity (what-exchange ?giver)])))
        (try
          (when (and (hush-offered ?giver) (honest)))
          (declare-utility unbeatable)
          (effects (maintain-proposal {@self turn-down ?giver (formulaic [k hush-offer-refusal])} /quit-trying-on-fail)))
        (try
          (when (averse-hailer ?giver))
          (declare-utility unbeatable)
          (effects (maintain-proposal {@self turn-down ?giver (formulaic [k averse-offer-refusal])} /quit-trying-on-fail)))
        (try
          (bind (offer-utility ?giver) ?utility)
          (declare-utility (utility-band ?utility) (utility-value ?utility))
          (effects (maintain-proposal {@self receive ?giver} /quit-trying-on-fail [/activity (what-exchange ?giver)])))))))
