; talk-invariant I1 - a hail runs only while its hailer holds no part in a talk. The one part a running
; hail may stand beside is the one it gave him itself, as it was taken up: judged as the hail begins, and
; as a part of his begins while a hail of his runs.

(audit audit-no-hail-within-talk
  (on-begin {@self hail ?partner}:?hail)
  (bind ?part (any /most-substantial {? participant @self}))
  (belief (is-belief ?part))
  (effects
    (debug-print "talk-invariant I1 NO-HAIL-WITHIN-TALK: @self hailed ?partner while in the talk (what-talk @self)")
    (expect @false "talk-invariant I1 NO-HAIL-WITHIN-TALK: a man hailed while in a talk")))

(audit audit-no-part-beside-hail
  (on-begin {?talk participant @self}:?part)
  (role ?partner {@self hail ?partner}:?hail
    (belief (unsubstantial (caused-by ?part ?hail)))
    (effects
      (debug-print "talk-invariant I1 NO-HAIL-WITHIN-TALK: @self took his part in ?talk while hailing ?partner")
      (expect @false "talk-invariant I1 NO-HAIL-WITHIN-TALK: a man hailed while in a talk"))))
