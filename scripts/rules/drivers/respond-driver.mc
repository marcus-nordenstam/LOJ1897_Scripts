; ----------------------------------------------------------------------------
; respond-driver (driver) - THE reactive driver of talk: a line a participant of @self's talk said
; to him, whose record in the talk's log says he owes it a reply and that it
; waits on nothing (bbk-line, boards/talk.mc), he responds to (tasks/respond-task.mc), one at a
; time: the oldest such line first. The debt is the record's and nothing else's: it is paid in the
; talk the line was said in, and goes with it. An opening he took up or turned down was answered
; by that (the hail answers in drivers/answer-hail-driver.mc are for a hailer outside the talk he
; is in).
; ----------------------------------------------------------------------------

(driver respond-driver
  (role ?talk {?talk participant @self}
    (bind (owed-line ?talk) ?line)
    (bind (line-speaker ?line) ?speaker)
    (when (and (is-belief ?line) (in-talk @self ?talk)))
    (declare-utility obligation)
    (effects (maintain-proposal {@self respond ?speaker ?line}))))

; (owed-line ?talk) - the oldest line in ?talk's log said to @self, or to the talk itself (a goodbye),
; by a man still on its board that he owes a reply and that waits on nothing, or @nothing: the line he replies to next.
(define-func owed-line (?talk)
  (bind @nothing ?next)
  (for-each ?line (bb-public-read-keys ?talk bbk-line /(reply owed))
    (if (and (or (eq ?line.auxiliary @self) (eq ?line.auxiliary ?talk))
             (neq ?line.subject @self)
             (in-talk ?line.subject ?talk)
             (unsubstantial (bb-public-read-rec ?talk bbk-line ?line /waits-on)))
        (then (bind ?line ?next) (break))))
  ?next)

; (line-speaker ?line) - the man who said the line ?line, or @nothing when ?line is none.
(define-func line-speaker (?line)
  (flip (is-belief ?line) ?line.subject @nothing))
