; talk-invariant F6 - a talk's turn is held only for a line that can be said now: held for a line whose
; audience would not hear it, or that waits behind a hail of his own, it keeps everyone else silent.
; Judged as an intent to say a line begins, and every half minute while it stands.

(define-func holds-turn-idle (?board)
  (bind @false ?idle)
  (for-each ?intent (every {@self intent {@self SAY ? ?}})
    (bind ?intent.target ?act)
    (if (and (eq (what-talk-has-line ?act.auxiliary @nothing) ?board)
             (line-has-talk ?intent ?act.auxiliary)
             (not (and (line-in-earshot ?act.auxiliary ?act.target) (one-verbal-act ?intent))))
        (then (bind @true ?idle) (break))))
  ?idle)

(define-func turn-held-idle ()
  (bind @nothing ?held)
  (for-each ?board (bb-public-every ? bbk-turn @self)
    (if (holds-turn-idle ?board) (then (bind ?board ?held) (break))))
  ?held)

(audit audit-turn-held
  (on-begin {@self intent {@self SAY ? ?}}:?intent)
  (every-seconds 30)
  (bind (turn-held-idle) ?board)
  (when (and (none {@self SAY ? ?}) (substantial ?board)))
  (effects
    (debug-print "talk-invariant F6 TURN-HELD: @self holds the turn of ?board for a line he cannot say now")
    (expect @false "talk-invariant F6 TURN-HELD: a man held a talk's turn for a line he could not say")))
