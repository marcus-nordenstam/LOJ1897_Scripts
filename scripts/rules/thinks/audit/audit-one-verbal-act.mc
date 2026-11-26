; talk-invariant I5 - one verbal act at a time: never two hails, two SAYs, a hail beside a SAY it did
; not want said, or a hail beside an answer to another's hail.

(audit audit-one-verbal-act
  (and
    (try
      (belief {@self hail ?partner}:?hail
        (when (> (count (every {@self hail ? /pres})) 1))
        (effects
          (debug-print "talk-invariant I5 ONE-VERBAL-ACT: @self hails ?partner beside another hail")
          (expect @false "talk-invariant I5 ONE-VERBAL-ACT: two hails at once"))))
    (try
      (belief {@self SAY ?msg ?audience}:?SAY
        (when (> (count (every {@self SAY ? ? /pres})) 1))
        (effects
          (debug-print "talk-invariant I5 ONE-VERBAL-ACT: @self says ?msg to ?audience beside another SAY")
          (expect @false "talk-invariant I5 ONE-VERBAL-ACT: two SAYs at once"))))
    (try
      (belief {@self hail ?partner}:?hail {@self SAY ?msg ?audience}:?SAY
        (when (not (hail-own-line ?SAY)))
        (effects
          (debug-print "talk-invariant I5 ONE-VERBAL-ACT: @self hails ?partner and says ?msg to ?audience")
          (expect @false "talk-invariant I5 ONE-VERBAL-ACT: a hail beside a SAY it did not want said"))))
    (try
      (belief {@self hail ?partner}:?hail {@self take-up ?hailer}
        (effects
          (debug-print "talk-invariant I5 ONE-VERBAL-ACT: @self hails ?partner and takes up ?hailer")
          (expect @false "talk-invariant I5 ONE-VERBAL-ACT: a hail beside a take-up"))))
    (try
      (belief {@self hail ?partner}:?hail {@self turn-down ?hailer ?}
        (effects
          (debug-print "talk-invariant I5 ONE-VERBAL-ACT: @self hails ?partner and turns down ?hailer")
          (expect @false "talk-invariant I5 ONE-VERBAL-ACT: a hail beside a turn-down"))))))
