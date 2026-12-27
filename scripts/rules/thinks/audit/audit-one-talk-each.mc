; talk-invariant I4 - nobody is on more than one talk's board, hailed or in: judged as his part or his
; hail begins, and every minute while it holds.

(define-func on-two-boards ()
  (> (count (bb-public-every ? bbk-roster @self)) 1))

(define-func report-two-boards ()
  (bind ?first (what-talk @self))
  (for-each ?talk (bb-public-every ? bbk-roster @self)
    (if (neq ?talk ?first)
        (then
          (bind ?standing (standing-in ?talk @self))
          (bind ?first-standing (standing-in ?first @self))
          (debug-print "talk-invariant I4 ONE-TALK-EACH: @self is on the boards of ?talk, ?standing, and of ?first, ?first-standing")))))

(audit audit-one-talk-each
  (on-begin {? participant @self}:?part)
  (every-seconds 60)
  (belief (on-two-boards))
  (effects
    (report-two-boards)
    (expect @false "talk-invariant I4 ONE-TALK-EACH: a man is on two talks' boards")))

(audit audit-one-talk-each-hailing
  (on-begin {@self hail ?partner}:?hail)
  (every-seconds 60)
  (belief (on-two-boards))
  (effects
    (report-two-boards)
    (expect @false "talk-invariant I4 ONE-TALK-EACH: a man is on two talks' boards")))

; (standing-in ?talk ?participant) - ?participant's standing on ?talk's board: in, or @fail when he
; is not on it.
(define-func standing-in (?talk ?participant)
  (bb-public-read-rec ?talk bbk-roster ?participant /standing))
