; ----------------------------------------------------------------------------
; acquaint-tried (reflex) - @self holds for k-acquaint-retry-days that he set out to get to know a man,
; however it ended (awaiting-acquaintance, acquaint-failed-today; drivers/get-acquainted-driver.mc).
; ----------------------------------------------------------------------------

(reflex {@self get-acquainted ?other /past}:?get-acquainted
  (on ended)
  (effects (bb-maintain ?other bbk-acquaint-tried ?get-acquainted (seconds k-acquaint-retry-days d))))
