; ----------------------------------------------------------------------------
; obligation-hail - a man who said a busy line naming his business, turning another's hail down or
; breaking off a talk, owes each man he said it to a hail of his own (owe-hail-back, funcs/talk.mc,
; pursued by drivers/hail-obligation-driver.mc). A line he says to him in a talk they share, by either
; man's hail, discharges it.
; ----------------------------------------------------------------------------

(reflex {@self SAY ?msg ?audience /succ}:?SAY
  (when (is-clause (named-business ?msg)))
  (effects (owe-hail-back ?SAY ?audience)))

(reflex {@self SAY ? ?hailer /succ}
  (lint-waive reflex-duplicate-pattern)
  (when {@self obligation {@self hail ?hailer} ?hailer} (in-same-talk @self ?hailer))
  (effects (end-belief {@self obligation {@self hail ?hailer} ?hailer})))
