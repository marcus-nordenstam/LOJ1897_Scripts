; talk-invariant I2 - a line said to a man or a talk is said by a participant there. A broadcast is said
; to nobody and needs no talk, and the hail's own lines - its opening, the take-up's response, the
; turn-down's refusal - are how a talk starts.

(audit audit-no-say-outside-talk
  (belief {@self SAY ?msg ?audience}:?SAY
    (when (and (substantial ?audience)
               (not (participant-with ?audience))
               (not (hail-own-line ?SAY))
               (not (left-talk-since ?SAY ?audience))))
    (effects
      (debug-print "talk-invariant I2 NO-SAY-OUTSIDE-TALK: @self said ?msg to ?audience, not a participant of a talk with it")
      (expect @false "talk-invariant I2 NO-SAY-OUTSIDE-TALK: a man said a line to a man or a talk he is not a participant of"))))
