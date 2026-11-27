; talk-invariant I5 - one verbal act at a time: never a hail beside a SAY it did not want said. Two
; hails, a hail beside a take-up or a turn-down (exclusive-group verbal-act) and two SAYs (one mouth)
; the engine never runs together.

(audit audit-one-verbal-act
  (belief {@self hail ?partner}:?hail {@self SAY ?msg ?audience}:?SAY
    (when (not (hail-own-line ?SAY)))
    (effects
      (debug-print "talk-invariant I5 ONE-VERBAL-ACT: @self hails ?partner and says ?msg to ?audience")
      (expect @false "talk-invariant I5 ONE-VERBAL-ACT: a hail beside a SAY it did not want said"))))
