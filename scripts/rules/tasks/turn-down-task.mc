; ----------------------------------------------------------------------------
; turn-down ?partner ?msg - @self declines the talk ?partner opened, or the thing ?partner offers him
; (funcs/exchange.mc), ?msg a refusal or a retort: his answer, turned-down, goes on the record of him
; (set-answer), and ?partner's hail or give fails on it. Presented he first says ?msg, once, to the opening it answers. A busy refusal leaves the
; two as a talk broken off does (busy-reason, funcs/talk.mc). Proposed as the one answer to a hail
; (drivers/answer-hail-driver.mc). A few words said over his shoulder, it PAUSES what he has going
; rather than ending it.
; ----------------------------------------------------------------------------

(task {@self turn-down ?partner ?msg}:?turn-down
  (belief-timeout 15 min)
  (flags conversation)
  (flags uninterruptable)
  (flags pausing)
  (exclusive-group verbal-act)
  (tar @excl [k human] @object)
  (aux ?)
  ; The hail or offer it answers gone before his refusal is on his mouth, there is nothing left to turn down.
  (failure-cond (and (unsubstantial (hail-talk ?partner @self)) (unsubstantial (offer-of ?partner @self))
                     (unsubstantial (any {@self SAY ? ?partner}))))
  (and
    (sequence
      (stage
        (when (is-belief (answered-line ?partner)))
        (effects
          (bind (as-reply-to ?msg (answered-line ?partner)) ?refusal)
          (maintain-intent {@self intent {@self SAY ?refusal ?partner}})))
      (stage
        (effects
          (set-answer ?partner turned-down)
          (set-outcome ?turn-down /succ))))))
