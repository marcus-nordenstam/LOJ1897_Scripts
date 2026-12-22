; talk-invariant F4 - a hail's record ends with the hail: its hailer clears it as the hail ends
; (tasks/hail-task.mc), so past the settle grace a record still naming him, with no hail of his running, never ends.

(audit audit-hail-record-outlives
  (on-end {@self hail ?partner}:?hail)
  (after-seconds k-talk-settle-grace-s)
  (bind (bb-any ?hail bbk-talk) ?talk)
  (when (and (substantial ?talk)
             (eq (bb-public-read-rec ?talk bbk-hail ?partner /hailer) @self)
             (unsubstantial (any {@self hail ?partner /pres}))))
  (effects
    (debug-print "talk-invariant F4 HAIL-RECORD-OUTLIVES: @self's hail of ?partner ended, yet its record stands in ?talk")
    (expect @false "talk-invariant F4 HAIL-RECORD-OUTLIVES: a hail's record stood after the hail ended")))
