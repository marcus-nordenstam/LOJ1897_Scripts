; talk-invariant I8 - a man in a crowded talk, four or more holding their part in it, is not hailed from
; outside it. Counted as the hail begins: a talk that grows while the hail stands is not its fault.

(define-macro k-crowded-talk () 4)
(define-macro k-hail-onset-seconds () 5)

; (parts-in ?talk) - how many hold their part in ?talk.
(define-func parts-in (?talk)
  (bind 0 ?parts)
  (for-each ?participant (talk-participants ?talk)
    (if (holds-part ?participant ?talk) (then (bind (+ ?parts 1) ?parts))))
  ?parts)

(audit audit-no-hail-into-crowd
  (belief {@self hail ?partner}:?hail
    (bind (talk-of ?partner) ?theirs)
    (when (and (substantial ?theirs)
               (not (holds-part @self ?theirs))
               (<= (elapsed /seconds ?hail) (k-hail-onset-seconds))
               (>= (parts-in ?theirs) (k-crowded-talk))))
    (effects
      (bind (parts-in ?theirs) ?parts)
      (debug-print "talk-invariant I8 NO-HAIL-INTO-CROWD: @self hailed ?partner in ?theirs, ?parts holding their part in it")
      (expect @false "talk-invariant I8 NO-HAIL-INTO-CROWD: a man hailed one in a crowded talk"))))
