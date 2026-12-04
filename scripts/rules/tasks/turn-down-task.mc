; ----------------------------------------------------------------------------
; turn-down ?partner ?msg - @self declines the talk ?partner opened, ?msg a refusal or a retort: his
; answer, turned-down, goes on the talk's record of him (set-hail-state, funcs/talk.mc), and ?partner's hail
; fails on it. Presented he first says ?msg, once, to the opening it answers. A busy refusal leaves the
; two as a talk broken off does (busy-reason, funcs/talk.mc). Proposed as the one answer to a hail
; (drivers/answer-hail-driver.mc). A few words said over his shoulder, it PAUSES what he has going
; rather than ending it.
; ----------------------------------------------------------------------------

(task {@self turn-down ?partner ?msg}:?turn-down
  (belief-timeout 15 min)
  (under conversation)
  (flags uninterruptable)
  (flags pausing)
  (exclusive-group verbal-act)
  (tar @excl [k human] @object)
  (aux ?)
  ; The hail it answers gone before his refusal is on his mouth, there is nothing left to turn down.
  (failure-cond (and (unsubstantial (hail-talk ?partner @self)) (unsubstantial (any {@self SAY ? ?partner}))))
  (and
    (sequence
      (stage
        (when (is-belief (hail-line ?partner @self)))
        (effects
          (bind (as-reply-to ?msg (hail-line ?partner @self)) ?refusal)
          (maintain-intent {@self intent {@self SAY ?refusal ?partner}})))
      (stage
        (effects
          (set-hail-state ?partner turned-down)
          (set-outcome ?turn-down /succ))))))
