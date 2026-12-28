; ----------------------------------------------------------------------------
; say-obligation - a man who owes another a line - news that man must hear from him - means to say it
; to him; the say driver seeks him out and hails him (drivers/say-driver.mc), and urgent news is the
; hail's very opening (hail-opening, funcs/talk.mc). Telling him what it says discharges it
; (reflexes/obligation-say-reflex.mc), however it was said. Urgent news is pressing: he puts what he
; was doing down for it and hurries to him (funcs/pace.mc). A man who owes several men a line means to
; say it to each of them, urgent news first, and tells whichever he meets.
; ----------------------------------------------------------------------------

; How pressing news that will not wait is (urgent-line, funcs/talk.mc).
(define-const k-urgent-news-urgency 4.0)

; The most owed lines he means to say at one time.
(define-const k-owed-lines-pursued 4)

(driver say-obligation-driver
  (for-each-role ?listener {@self obligation {@self SAY ?msg ?listener} ?listener}:?owed
                 (top k-owed-lines-pursued (score (flip (urgent-line ?msg) 1.0 0.0)))
    (declare-utility obligation)
    (declare-urgency (flip (urgent-line ?msg) k-urgent-news-urgency 1.0))
    (effects (maintain-intent {@self intent {@self SAY ?msg ?listener}} /(caused-by ?owed)))))
