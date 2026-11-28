; talk-invariant I1 - a hail is begun only from outside any talk: no man holds a part in a talk when his
; hail begins. A hail that ends as its partner takes it up puts him in that talk only from then.

; (part-before-hail ?hail) - @self holds a part in a talk he held before ?hail began.
(define-func part-before-hail (?hail)
  (bind (any {? participant @self}) ?my-part)
  (and (is-belief ?my-part) (happened-since ?hail ?my-part)))

(audit audit-no-hail-within-talk
  (belief {@self hail ?partner}:?hail
    (when (part-before-hail ?hail))
    (effects
      (debug-print "talk-invariant I1 NO-HAIL-WITHIN-TALK: @self hailed ?partner while in the talk (what-talk @self)")
      (expect @false "talk-invariant I1 NO-HAIL-WITHIN-TALK: a man hailed while in a talk"))))
