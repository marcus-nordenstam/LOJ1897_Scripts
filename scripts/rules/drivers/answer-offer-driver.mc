; ----------------------------------------------------------------------------
; answer-offer (driver). An offer - a thing ?giver holds out to @self in a talk they are both in, its
; record on the board of the exchange it is made in (funcs/exchange.mc) - is ALWAYS answered, as a hail
; is (drivers/answer-hail-driver.mc). Where he has a reason, the reason decides, and the answer bids
; unbeatable; the first that holds:
;   1. the offer came with the hail he took up, which stated it, or he holds ?giver owes him the money:
;      he TAKES it (takes-by-reason);
;   2. the line offered it to buy his silence and he is honest: he turns it down, "Keep your money";
;   3. he is averse to ?giver: he turns it down, "Keep it".
; Else taking it is weighed against what he is doing at what it is to him (offer-utility); outbid, he
; turns it down at once naming what outbid it (drivers/busy-decline-offer-driver.mc). Taking is
; tasks/receive-task.mc, turning down tasks/turn-down-task.mc, and once begun either finishes.
; ----------------------------------------------------------------------------

(driver answer-offer-driver
  (role ?exchange (bb-public-every ?exchange bbk-offer @self)
    (role ?giver (bb-public-read-rec ?exchange bbk-offer @self giver)
      (when (offered-by ?giver))
      (preemptive-or
        (try
          (when (takes-by-reason ?giver))
          (declare-utility unbeatable)
          (effects (maintain-proposal {@self receive ?giver} /quit-trying-on-fail [/activity (what-exchange ?giver)])))
        (try
          (when (and (hush-offer ?giver) (honest)))
          (declare-utility unbeatable)
          (effects (maintain-proposal {@self turn-down ?giver (formulaic offer-refusal hush)} /quit-trying-on-fail)))
        (try
          (when (averse-hailer ?giver))
          (declare-utility unbeatable)
          (effects (maintain-proposal {@self turn-down ?giver (formulaic offer-refusal averse)} /quit-trying-on-fail)))
        (try
          (bind (offer-utility ?giver) ?utility)
          (declare-utility (utility-band ?utility) (utility-value ?utility))
          (effects (maintain-proposal {@self receive ?giver} /quit-trying-on-fail [/activity (what-exchange ?giver)])))))))
