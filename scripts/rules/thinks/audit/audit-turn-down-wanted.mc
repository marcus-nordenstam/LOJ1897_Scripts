; talk-invariant F8 - a man's answers to another agree with what he does about him, whatever anything is
; worth: (a) he does not turn down a man while an act of his pursuing a line to that man runs - it won
; its selection, so his wish to speak to him outranks whatever he gives as his reason; (b) he does not
; hail a man he turned down while the act he gave as his reason still runs. Each judged as the act it is
; about begins.

(define-func pursuing-line-to (?partner)
  (or (substantial (any {@self hail|go-to ?partner}))
      (substantial (any {@self SAY ? ?partner}))))

(define-func refusal-reason-runs (?turn-down)
  (bind ?turn-down.auxiliary ?msg)
  (bind @false ?runs)
  (if (matches ?msg (formulaic ? refusal ?..))
      (then
        (bind (nth k-formulaic-key-field ?msg) ?reason)
        (if (is-clause ?reason)
            (then (bind (substantial (any ?reason)) ?runs)))))
  ?runs)

(audit audit-turn-down-wanted
  (on-begin {@self turn-down ?partner ?msg}:?turn-down)
  (when (pursuing-line-to ?partner))
  (effects
    (debug-print "talk-invariant F8a TURN-DOWN-WANTED: @self turns ?partner down with ?msg while pursuing a line to him")
    (expect @false "talk-invariant F8a TURN-DOWN-WANTED: a man turned down the man he was pursuing")))

(audit audit-rehail-turned-down
  (on-begin {@self hail ?partner}:?hail)
  (bind (any {@self turn-down ?partner ? /past /most_recent}) ?turn-down)
  (when (and (is-belief ?turn-down) (refusal-reason-runs ?turn-down)))
  (effects
    (debug-print "talk-invariant F8b REHAIL-TURNED-DOWN: @self hails ?partner while what he turned him down for still runs")
    (expect @false "talk-invariant F8b REHAIL-TURNED-DOWN: a man hailed one he turned down for what still holds him")))
