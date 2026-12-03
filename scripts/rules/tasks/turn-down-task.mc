; ----------------------------------------------------------------------------
; turn-down ?partner ?msg - @self declines the talk ?partner opened, ?msg a refusal or a retort: his
; answer, turned-down, goes on the talk's record of him (set-hail-state, funcs/talk.mc), and ?partner's hail
; fails on it. Presented he first says ?msg, once, to the opening it answers. Turned down because
; he was busy, ?partner is owed a hail of his own (owe-hail-back, funcs/talk.mc). Proposed, with
; taking the hail up, as one of the answers to a hail (drivers/answer-hail-driver.mc). A few words
; said over his shoulder, it PAUSES what he has going rather than ending it.
; ----------------------------------------------------------------------------

(task {@self turn-down ?partner ?msg}:?turn-down
  (belief-timeout 15 min)
  (flags uninterruptable)
  (flags pausing)
  (exclusive-group verbal-act)
  (category reply)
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
          (owe-hail-back ?partner ?msg ?turn-down)
          (set-outcome ?turn-down /succ))))))

; (owe-hail-back ?hailer ?msg ?turn-down) - @self, having turned ?hailer's hail down with ?msg by
; ?turn-down, owes him a hail of his own when ?msg was a busy man's refusal and he owes none yet.
(define-func owe-hail-back (?hailer ?msg ?turn-down)
  (if (and (matches ?msg (formulaic ? refusal ?..))
           (busy-refusal (nth k-formulaic-key-field ?msg))
           (none {@self obligation {@self hail ?hailer} ?hailer}))
      (then (begin-belief {@self obligation {@self hail ?hailer} ?hailer /caused_by ?turn-down}))))
