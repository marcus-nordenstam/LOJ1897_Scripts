; ----------------------------------------------------------------------------
; obligation-say - a man who owes another a line (drivers/say-obligation-driver.mc) has discharged it
; once he takes that man to know everything it says (told-all, funcs/talk.mc): a line of his told him,
; whether it was said to him, to a talk he was in or within his earshot, or a hail that opened with it;
; or a line he heard from that man, or heard said within that man's earshot, said it.
; ----------------------------------------------------------------------------

(reflex {@self SAY ? ? /succ}
  (lint-waive reflex-duplicate-pattern)
  (for-each-role ?listener {@self obligation {@self SAY ?msg ?listener} ?listener}:?owed
                 (top k-owed-lines-settled (score 1.0))
    (belief (told-all ?msg ?listener))
    (effects (end-belief ?owed))))

(reflex {?speaker SAY ? ? /succ}
  (lint-waive reflex-duplicate-pattern)
  (for-each-role ?listener {@self obligation {@self SAY ?msg ?listener} ?listener}:?owed
                 (top k-owed-lines-settled (score 1.0))
    (belief (told-all ?msg ?listener))
    (effects (end-belief ?owed))))

; The most owed lines one line said settles.
(define-const k-owed-lines-settled 8)
