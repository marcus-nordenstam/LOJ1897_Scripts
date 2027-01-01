; talk-invariant I8 - a man in a crowded talk, four or more holding their part in it, is not hailed from
; outside it. Judged as the hail begins, as open-to-hail judged it: a talk that grows while the hail
; stands is not its fault.

(define-const k-crowded-talk 4)

; (parts-in ?talk) - how many hold their part in ?talk.
(define-func (parts-in ?talk)
  (bind ?parts 0)
  (for-each ?participant (talk-participants ?talk)
    (if (in-talk ?participant ?talk) (then (bind ?parts (+ ?parts 1)))))
  ?parts)

(audit audit-no-hail-into-crowd
  (on-begin {@self hail ?partner}:?hail)
  (bind ?theirs (what-talk ?partner))
  (belief (substantial ?theirs)
          (not (in-talk @self ?theirs))
          (>= (parts-in ?theirs) k-crowded-talk))
  (effects
    (bind ?parts (parts-in ?theirs))
    (debug-print "talk-invariant I8 NO-HAIL-INTO-CROWD: @self hailed ?partner in ?theirs, ?parts holding their part in it")
    (expect @false "talk-invariant I8 NO-HAIL-INTO-CROWD: a man hailed one in a crowded talk")))
