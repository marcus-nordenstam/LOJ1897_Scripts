; talk-invariant F4 - a hail taken up is a talk both men are in: once the man hailed is done taking it
; up and the settle grace has passed, its record standing taken with its hailer not in the talk is a
; hail that never ends.

(audit audit-taken-hail-standing
  (on-end {@self take-up ?hailer}:?take-up)
  (after-seconds k-talk-settle-grace-s)
  (bind (hail-talk ?hailer @self) ?talk)
  (when (and (substantial ?talk)
             (eq (hail-state ?hailer @self) taken)
             (not (in-talk ?hailer ?talk))))
  (effects
    (debug-print "talk-invariant F4 TAKEN-HAIL-STANDING: ?hailer's hail of @self stands taken in ?talk, ?hailer not in it")
    (expect @false "talk-invariant F4 TAKEN-HAIL-STANDING: a taken hail stood with its hailer in no talk")))
