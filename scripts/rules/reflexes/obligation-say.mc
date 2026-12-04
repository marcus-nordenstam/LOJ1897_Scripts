; ----------------------------------------------------------------------------
; obligation-say - a man who owes another a line (drivers/say-obligation-driver.mc) has discharged it
; once a line of his has told that man everything it says (told-all, funcs/talk.mc), whether it was the
; line itself or a hail that opened with it.
; ----------------------------------------------------------------------------

(reflex {@self SAY ? ?listener /succ}
  (lint-waive reflex-duplicate-pattern)
  (role ?msg {@self obligation {@self SAY ?msg ?listener} ?listener}:?owed
    (when (told-all ?msg ?listener))
    (effects (end-belief ?owed))))
