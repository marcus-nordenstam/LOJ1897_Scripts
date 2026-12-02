; talk-invariant I4 - nobody is on more than one talk's board, hailed or in. Each board past the first
; is counted once.

(audit audit-one-talk-each
  (role ?talk (bb-public-every ?talk bbk-roster @self)
    (when (and (> (count (bb-public-every ? bbk-roster @self)) 1) (neq ?talk (what-talk @self))))
    (effects
      (bind (what-talk @self) ?first)
      (bind (standing-in ?talk @self) ?standing)
      (bind (standing-in ?first @self) ?first-standing)
      (debug-print "talk-invariant I4 ONE-TALK-EACH: @self is on the boards of ?talk, ?standing, and of ?first, ?first-standing")
      (expect @false "talk-invariant I4 ONE-TALK-EACH: a man is on two talks' boards"))))

; (standing-in ?talk ?participant) - ?participant's standing on ?talk's board: in, or @fail when he
; is not on it.
(define-func standing-in (?talk ?participant)
  (bb-public-read-rec ?talk bbk-roster ?participant standing))
