; talk-invariant F2 - a part in a talk ends, while no hail stands in it, when its holder is the last in
; it, or when he sees nobody else in it awake once he has held it k-notice-s
; (thinks/talk-over-think.mc): judged k-notice-s after another's part in his talk ends, as he knows it -
; the time a man takes to notice he is alone.

(audit audit-part-alone
  (on-end {?talk participant ?other}:?their-part)
  (after-seconds k-notice-s)
  (bind (any /most-substantial {?talk participant @self}) ?part)
  (when (and (neq ?other @self)
             (is-belief ?part)
             (unsubstantial (bb-public-any ?talk bbk-hail))
             (or (not (other-participant-in ?talk))
                 (and (sees-nobody-in ?talk)
                      (>= (elapsed /seconds ?part) k-notice-s)))))
  (effects
    (debug-print "talk-invariant F2 PART-ALONE: @self holds his part in ?talk though ?other left it, seeing nobody else in it awake")
    (expect @false "talk-invariant F2 PART-ALONE: a man held his part in a talk while seeing nobody else in it awake")))
