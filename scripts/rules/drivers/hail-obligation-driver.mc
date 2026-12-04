; ----------------------------------------------------------------------------
; hail-obligation - a man who owes another a hail, having turned his down or left him for what he
; had under way (owe-hail-back, funcs/talk.mc), seeks him out and asks what he wanted of him,
; (formulaic wanted-word), once the business he named is done (owed-for-what-runs, funcs/talk.mc): "when I
; am done with this", never while it still runs. The say driver hails him, the hail walking him up to
; the man first, finding him when he does not know where he is (drivers/say-driver.mc). Its utility is
; what taking his hail up had (hail-utility). Saying it to him discharges what he owes
; (reflexes/obligation-hail.mc).
; ----------------------------------------------------------------------------

(driver hail-obligation-driver
  (role ?hailer {@self obligation {@self hail ?hailer} ?hailer}:?owed
    (bind (hail-utility ?hailer) ?utility)
    (declare-utility (utility-band ?utility) (utility-value ?utility))
    (when (poll (not (owed-for-what-runs ?owed))))
    (effects (maintain-intent {@self intent {@self SAY (formulaic wanted-word) ?hailer}} /caused_by ?owed))))
