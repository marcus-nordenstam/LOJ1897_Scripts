; talk-invariant F5 - a line is said only to a man who hears it: judged as it ends, by where the two
; stand in the world, against the reach of the voice it was said in.

(define-func voice-reach (?msg)
  (flip (eq (voice-sound ?msg) [k shout]) k-shouting-distance k-speech-earshot))

(define-func world-gap (?other)
  (distance (spatial @self bounds /env) (spatial ?other bounds /env)))

(audit audit-line-out-of-earshot
  (lint-waive say-search)
  (lint-waive env-read-outside-action)
  (on-end {@self SAY ?msg ?audience}:?SAY)
  (when (and (is-object ?audience)
             (is-a ?audience [k human])
             (> (world-gap ?audience) (voice-reach ?msg))))
  (effects
    (bind (world-gap ?audience) ?metres)
    (debug-print "talk-invariant F5 LINE-OUT-OF-EARSHOT: @self said ?msg to ?audience ?metres m away")
    (expect @false "talk-invariant F5 LINE-OUT-OF-EARSHOT: a man said a line to one who could not hear it")))
