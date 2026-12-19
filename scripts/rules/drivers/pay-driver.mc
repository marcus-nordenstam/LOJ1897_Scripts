; ----------------------------------------------------------------------------
; Paying a man, pursued. An intent to pay ?payee what the description ?amount says ({@self intent
; {@self pay ?payee <a-coin-pile ..>}}) - terms complied with, or a promise carried out - is pursued
; by paying him while he carries the coins: the pay's give says the payment to him, in the talk they
; are in, or as the opening of the hail that walks him up to the man and finds him first when he does
; not know where he is (tasks/give-task.mc, drivers/say-driver.mc). A pay that came to nothing - he
; was not found, or turned the money down - he tries again an hour later. The pay concluding /succ
; ends the intent.
; ----------------------------------------------------------------------------

; The hours after a pay of his came to nothing before he tries the man again.
(define-const k-pay-call-again-hours 1)

; (pay-call-again-since) - the hour before now, in which a pay that came to nothing keeps him from trying.
(define-func pay-call-again-since ()
  (after (- (time seconds) (seconds k-pay-call-again-hours h))))

(driver {@self intent {@self pay ?payee ?amount}}:?intent
  (when (poll (none {@self pay ?payee ? /fail /(caused-by ?intent) /(during (pay-call-again-since))})))
  (effects (maintain-proposal {@self pay ?payee ?amount} /quit-trying-on-fail
             /(feasible (>= (carrying-cash-pile-count @self) (described-count ?amount))))))
