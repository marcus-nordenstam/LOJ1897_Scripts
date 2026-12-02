; talk-invariant F2 - a part in a talk ends when its holder sees nobody else in it awake and no hail
; stands in it (thinks/talk-over-think.mc): judged every minute while the part holds, once the records
; of the talk have had the settle grace to come in step.

(audit audit-part-alone
  (on-begin {?talk participant @self}:?part)
  (every-seconds 60)
  (when (and (> (elapsed /seconds ?part) k-talk-settle-grace-s)
             (unsubstantial (bb-public-any ?talk bbk-hail))
             (sees-nobody-in ?talk)))
  (effects
    (bind (elapsed /seconds ?part) ?held)
    (debug-print "talk-invariant F2 PART-ALONE: @self has held his part in ?talk ?held s, seeing nobody else in it awake")
    (expect @false "talk-invariant F2 PART-ALONE: a man held his part in a talk while seeing nobody else in it awake")))
