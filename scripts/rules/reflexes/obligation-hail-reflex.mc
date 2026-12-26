; ----------------------------------------------------------------------------
; obligation-hail - a man who said a busy line naming his business owes a hail of his own to the man
; whose hail he turned down, and, breaking off a talk, to each man of it he leaves alone with more to
; say or whose line to him he leaves unanswered (owe-hail-back, funcs/talk.mc, pursued by
; drivers/hail-obligation-driver.mc) - while the business he named still runs as he says it: one already
; done leaves him nothing to come back from. A line he says to him in a talk they share, by either man's hail,
; discharges it, and so does the man turning his hail down: he came back, and what he owed is paid.
; ----------------------------------------------------------------------------

(reflex {@self SAY ?msg ?audience /succ}:?SAY
  (belief (is-content-relation (named-business ?msg)) (business-runs (named-business ?msg) ?SAY))
  (effects (owe-hail-back ?SAY ?audience)))

(reflex {@self SAY ? ?hailer /succ}
  (lint-waive reflex-duplicate-pattern)
  (belief {@self obligation {@self hail ?hailer} ?hailer} (in-same-talk @self ?hailer))
  (effects (end-belief {@self obligation {@self hail ?hailer} ?hailer})))

(reflex {?hailer SAY ?msg @self /succ}
  (lint-waive reflex-duplicate-pattern)
  (belief {@self obligation {@self hail ?hailer} ?hailer} (turns-down-hail-of-mine ?msg))
  (effects (end-belief {@self obligation {@self hail ?hailer} ?hailer})))
