; talk-invariant F2 - a part in a talk ends when its holder sees nobody else in it awake and no hail
; stands in it (thinks/talk-over-think.mc): judged the settle grace after another's part in his talk
; ends, as he knows it.

(audit audit-part-alone
  (on-end {?talk participant ?other}:?their-part)
  (after-seconds k-talk-settle-grace-s)
  (bind (any {?talk participant @self}) ?part)
  (when (and (neq ?other @self)
             (is-belief ?part)
             (unsubstantial (bb-public-any ?talk bbk-hail))
             (sees-nobody-in ?talk)))
  (effects
    (debug-print "talk-invariant F2 PART-ALONE: @self holds his part in ?talk though ?other left it, seeing nobody else in it awake")
    (expect @false "talk-invariant F2 PART-ALONE: a man held his part in a talk while seeing nobody else in it awake")))
