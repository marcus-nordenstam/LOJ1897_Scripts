; talk-invariant I1 - nobody hails a man he is in a talk with. A hail that ends as its partner takes it
; up is in that talk only from then, so what is counted is a hail begun after both were in it.

; (talk-before-hail ?partner ?hail) - @self and ?partner were both in @self's talk before ?hail began.
(define-func talk-before-hail (?partner ?hail)
  (bind (what-talk @self) ?talk)
  (bind (any {?talk participant @self}) ?my-part)
  (bind (any {?talk participant ?partner}) ?his-part)
  (and (is-belief ?my-part) (is-belief ?his-part)
       (happened-since ?hail ?my-part) (happened-since ?hail ?his-part)))

(audit audit-no-hail-within-talk
  (belief {@self hail ?partner}:?hail
    (when (and (in-same-talk @self ?partner) (talk-before-hail ?partner ?hail)))
    (effects
      (debug-print "talk-invariant I1 NO-HAIL-WITHIN-TALK: @self hailed ?partner while in the talk (what-talk @self) with him")
      (expect @false "talk-invariant I1 NO-HAIL-WITHIN-TALK: a man hailed a man he is in a talk with"))))
