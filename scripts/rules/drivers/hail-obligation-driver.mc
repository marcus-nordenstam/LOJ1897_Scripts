; ----------------------------------------------------------------------------
; hail-obligation - a man who owes another a hail, having turned his down while busy
; (owe-hail-back, funcs/talk.mc), seeks him out and asks what he wanted of him, (formulaic []
; wanted-word), once nothing he has going outbids it: the say driver walks him up to the man, finding
; him first when he does not know where he is, and hails him (drivers/say-driver.mc). Its utility is
; what taking his hail up had (hail-utility), so whatever was keener then is keener still while it
; lasts, and the line waits for its end rather than for a clock. Saying it to him discharges what he
; owes (line-said, funcs/speech.mc).
; ----------------------------------------------------------------------------

(driver hail-obligation-driver
  (role ?hailer {@self obligation {@self hail ?hailer} ?hailer}:?owed
    (bind (hail-utility ?hailer) ?utility)
    (declare-utility (utility-band ?utility) (utility-value ?utility))
    (effects (maintain-intent {@self intent {@self SAY (formulaic [] wanted-word) ?hailer}} /caused_by ?owed))))
