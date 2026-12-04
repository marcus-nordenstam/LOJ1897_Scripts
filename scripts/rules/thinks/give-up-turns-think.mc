; give-up-turns - a man who holds a talk's turn with no line being said and none he could say in that
; talk now gives it up: the turn was handed to him after whatever wanted the line said let it go, or
; after the line came to lack more than its turn - whom it is for out of earshot. A line he means for
; someone elsewhere keeps no turn here.

(think give-up-turns
  (role ?board (bb-public-every ?board bbk-turn @self)
    (when (and (none {@self SAY ? ?}) (not (line-waits-on ?board))))
    (effects (turn-release ?board))))

; (line-waits-on ?board) - @self means to say a line that takes the turn of the talk ?board and lacks
; nothing else (line-ready): a line to a man he must hail first waits on the hail, not the turn.
(define-func line-waits-on (?board)
  (bind @false ?waits)
  (for-each ?intent (every {@self intent {@self SAY ? ?}})
    (bind ?intent.target ?act)
    (if (and (eq (what-talk-has-line ?act.auxiliary @nothing) ?board)
             (line-ready ?intent ?act.auxiliary ?act.target))
        (then (bind @true ?waits) (break))))
  ?waits)
