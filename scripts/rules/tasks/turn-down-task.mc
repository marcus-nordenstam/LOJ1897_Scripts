; ----------------------------------------------------------------------------
; turn-down ?partner ?msg - @self declines the talk ?partner opened, or the thing ?partner offers him
; (funcs/exchange.mc), ?msg a refusal or a retort: his answer, turned-down, goes on the record of him
; (set-answer), and ?partner's hail or give fails on it. Presented he first says ?msg, once, to the opening it answers. A busy refusal leaves the
; two as a talk broken off does (busy-reason, funcs/talk.mc). Proposed as the one answer to a hail
; (drivers/answer-hail-driver.mc). A few words, it PAUSES what he has going
; rather than ending it, and he stands until they are said: a man walking off would be out of hearing.
; ----------------------------------------------------------------------------

(task {@self turn-down ?partner ?msg}:?turn-down
  (try-again-after 10 min)
  (belief-timeout 15 min)
  (flags uninterruptable pausing)
  (holds legs-motor)
  (exclusive-group verbal-act)
  (tar @excl ^human)
  (aux ?)
  ; The hail or offer it answers gone before his refusal is on his mouth, there is nothing left to turn down.
  (failure-cond (and (unsubstantial (hail-talk ?partner @self)) (unsubstantial (offer-of ?partner @self))
                     (unsubstantial (any {@self SAY ? ?partner}))))
  (and
    (sequence
      (stage
        (belief (is-belief (answered-line ?partner)))
        (effects
          (bind ?refusal (as-reply-to ?msg (answered-line ?partner)))
          (maintain-intent {@self intent {@self SAY ?refusal ?partner}})))
      (stage
        (effects
          (set-answer ?partner turned-down)
          (set-outcome ?turn-down /succ))))))
