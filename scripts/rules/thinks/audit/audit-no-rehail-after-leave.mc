; talk-invariant I10 - a man hails one he has parted from - a talk of theirs over, a hail of his turned
; down or unanswered - only for a line he came to mean after it (new-reason-to-hail, funcs/talk.mc), or
; once that man hails him. Judged as the hail begins.

; (line-to-after ?partner ?ago) - @self means to say a line to ?partner that he came to mean no more than ?ago
; seconds ago.
(define-func line-to-after (?partner ?ago)
  (bind @false ?newer)
  (for-each ?intent (every {@self intent {@self SAY ? ?partner}})
    (if (<= (elapsed /seconds /float ?intent) ?ago)
        (then (bind @true ?newer) (break))))
  ?newer)

(audit audit-no-rehail-after-leave
  (on-begin {@self hail ?partner}:?hail)
  (bind (parted-ago ?partner) ?ago)
  (when (and (substantial ?ago) (not (hailed-by ?partner)) (not (line-to-after ?partner ?ago))))
  (effects
    (debug-print "talk-invariant I10 NO-REHAIL-AFTER-LEAVE: @self hails ?partner ?ago s after they parted, for no line meant since")
    (expect @false "talk-invariant I10 NO-REHAIL-AFTER-LEAVE: a man hailed one he parted from with no new reason")))
