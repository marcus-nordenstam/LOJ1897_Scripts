; An offer's record ends with the give: its giver clears it as the give ends (tasks/give-task.mc), so
; past the settle grace a record still naming him, with no give of his running, never ends.

(audit audit-offer-record-outlives
  (on-end {@self give ? ?recipient}:?give)
  (after-seconds k-talk-settle-grace-s)
  (bind (bb-any (offer-since ?give) bbk-exchange) ?exchange)
  (when (and (substantial ?exchange)
             (eq (bb-public-read-rec ?exchange bbk-offer ?recipient /giver) @self)
             (unsubstantial (any {@self give ? ?recipient /pres}))))
  (effects
    (debug-print "OFFER-RECORD-OUTLIVES: @self's give to ?recipient ended, yet its offer record stands in ?exchange")
    (expect @false "OFFER-RECORD-OUTLIVES: an offer's record stood after the give ended")))
