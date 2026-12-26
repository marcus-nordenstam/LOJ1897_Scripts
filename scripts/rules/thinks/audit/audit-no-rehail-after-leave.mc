; talk-invariant I10 - a man hails one he has parted from - a talk of theirs over, a hail of his turned
; down or unanswered - only for a line he came to mean after it (new-reason-to-hail, funcs/talk.mc), or
; once that man hails him. Judged as the hail begins.

; (line-to-after ?partner ?parting) - @self means to say a line to ?partner that he came to mean since their
; parting ?parting.
(define-func line-to-after (?partner ?parting)
  (bind (substantial (any <intends-to-say @self ? ?partner (where (happened-since @o ?parting))>:@o)) ?newer)
  ?newer)

(audit audit-no-rehail-after-leave
  (on-begin {@self hail ?partner}:?hail)
  (bind (last-parting ?partner) ?parting)
  (belief (substantial ?parting) (not (hailed-by ?partner)) (not (line-to-after ?partner ?parting)))
  (effects
    (debug-print "talk-invariant I10 NO-REHAIL-AFTER-LEAVE: @self hails ?partner after they parted (?parting), for no line meant since")
    (expect @false "talk-invariant I10 NO-REHAIL-AFTER-LEAVE: a man hailed one he parted from with no new reason")))
