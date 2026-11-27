; ----------------------------------------------------------------------------
; hail-obligation - a man who owes another a hail, having turned his down while busy
; (owe-hail-back, funcs/talk.mc), seeks him out and hails him once nothing he has going outbids it -
; the hail's own preconditions walk him to where the man would hear and see him: its utility is what
; taking his hail up had (hail-utility), so whatever was keener then is keener still while it
; lasts, and the hail waits for its end rather than for a clock. A hail of his that fails is not made
; again until what admitted it has changed: his gate falls and holds anew.
; ----------------------------------------------------------------------------

(driver hail-obligation-driver
  (role ?hailer {@self obligation {@self hail ?hailer} ?hailer}:?owed
    (bind (hail-utility ?hailer) ?utility)
    (declare-utility (utility-band ?utility) (utility-value ?utility))
    (when (and (not (in-same-talk @self ?hailer))
               (hailable ?hailer)))
    (effects (maintain-proposal {@self hail ?hailer} /caused_by ?owed /quit-trying-on-fail))))
