; ----------------------------------------------------------------------------
; say-obligation - a man who owes another a line - news that man must hear from him - means to say it
; to him; the say driver seeks him out and hails him (drivers/say-driver.mc), and urgent news is the
; hail's very opening (hail-opening, funcs/talk.mc). Telling him what it says discharges it
; (reflexes/obligation-say-reflex.mc), however it was said.
; ----------------------------------------------------------------------------

(driver say-obligation-driver
  (role ?listener {@self obligation {@self SAY ?msg ?listener} ?listener}:?owed
    (declare-utility obligation)
    (effects (maintain-intent {@self intent {@self SAY ?msg ?listener}} /caused_by ?owed))))
