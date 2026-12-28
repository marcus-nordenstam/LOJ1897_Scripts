; ----------------------------------------------------------------------------
; Paying a man, pursued. An intent to pay ?payee what the description ?amount says ({@self intent
; {@self pay ?payee <a-coin-pile ..>}}) - terms complied with, or a promise carried out - is pursued
; by paying him while he carries the coins: the pay's give says the payment to him, in the talk they
; are in, or as the opening of the hail that walks him up to the man and finds him first when he does
; not know where he is (tasks/give-task.mc, drivers/say-driver.mc). A pay that came to nothing - he
; was not found, or turned the money down - he tries again when the pay may be tried again (tasks/pay-task.mc). The pay concluding /succ
; ends the intent.
; ----------------------------------------------------------------------------

(driver {@self intent {@self pay ?payee ?amount}}:?intent
  (effects (maintain-proposal {@self pay ?payee ?amount}
             /(feasible (>= (carrying-cash-pile-count @self) (described-count ?amount))))))
