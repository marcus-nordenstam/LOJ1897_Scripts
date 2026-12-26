; ----------------------------------------------------------------------------
; inquire ?partner ?qs - the INQUIRY dialogue task: @self asks ?partner the question ?qs because he
; needs the fact it searches, and waits for the reply. Asked about what ?partner just said in their
; talk, the question answers that line (prompting-line), as a reply does. It succeeds when ?partner has answered it
; (question-put) - the fact, or "I don't know", which the hearing adopts as ?partner not knowing it
; (funcs/speech.mc); a question he replies with asks back, and the inquiry waits on. A question put in a talk that is over before he replies is put again in the next
; (asked-in-our-talk), the say driver seeking him out for it. Proposed by find-out (tasks/find-out-task.mc)
; and by get-acquainted (tasks/get-acquainted-task.mc), the two tasks that know whom to ask.
; ----------------------------------------------------------------------------

(task {@self inquire ?partner ?qs}:?inquire
  (belief-timeout 15 min)
  (tar @excl ^human)
  (aux ?)
  (and
    (try
      (when (poll (question-put ?partner ?qs @true)))
      (effects (set-outcome ?inquire /succ)))
    (try
      (when (poll (not (asked-in-our-talk ?partner ?inquire))
                  (substantial (prompting-line ?partner ?qs))))
      (effects
        (bind (as-reply-to ?qs (prompting-line ?partner ?qs)) ?question)
        (maintain-intent {@self intent {@self SAY ?question ?partner}})))
    (try
      (when (poll (not (asked-in-our-talk ?partner ?inquire))
                  (unsubstantial (prompting-line ?partner ?qs))))
      (effects
        (bind (inquiry-in-context ?partner ?qs) ?question)
        (maintain-intent {@self intent {@self SAY ?question ?partner}})))))

; (asked-in-our-talk ?who ?inquire) - the question of the inquiry ?inquire was put to ?who in the talk he
; and @self are in now: one put in a talk that is over goes unanswered, and is put again in the next.
(define-func asked-in-our-talk (?who ?inquire)
  (question-put ?who ?inquire.auxiliary @false))

; (question-put ?who ?qs ?answered) - @self put the question ?qs to ?who in the talk they are in now, by this
; inquiry or an earlier one, and with ?answered @true ?who has answered it there: a man asked twice over
; answers once.
(define-func question-put (?who ?qs ?answered)
  (bind (nth k-msg-first-content-field ?qs) ?question)
  (bind @false ?put)
  (bind (shared-talk ?who) ?talk)
  (if (substantial ?talk)
      (then
        (for-each ?line (bb-public-read-keys ?talk bbk-line)
          (if (and (eq ?line.subject @self) (eq ?line.auxiliary ?who) (matches ?line.target (qs ?..))
                   (eq (nth k-msg-first-content-field ?line.target) ?question)
                   (or (not ?answered) (question-answered ?who ?line)))
              (then (bind @true ?put) (break))))))
  ?put)

; (prompting-line ?who ?qs) - the line ?who said to @self in the talk they are in now whose record waits on
; what the question ?qs asks (waits-on, written as he heard it: note-reply-state, funcs/speech.mc): the
; then, there, he, she or it it left unsaid, "Who was there?" - "Where do you mean?", or which one the man
; it told of is, "Tom is ailing" - "Which Tom?". Asking it answers that line; a line that waits on nothing
; is no line's repair, and the question is a line of its own. @fail when no line of his waits on it.
(define-func prompting-line (?who ?qs)
  (bind (asked-of ?qs) ?asked)
  (bind (shared-talk ?who) ?talk)
  (bind @fail ?prompting)
  (if (substantial ?talk)
      (then
        (for-each ?line (bb-public-read-keys ?talk bbk-line)
          (bind (bb-public-read-rec ?talk bbk-line ?line /waits-on) ?wait)
          (if (and (eq ?line.subject ?who) (eq ?line.auxiliary @self)
                   (cond (case (and (is-content-relation ?asked) (eq ?asked.label means)) (eq ?wait ?asked.target))
                         (case (eq ?wait identity) (eq (awaited-identity ?line) (whom-asked ?asked)))
                         (else @false)))
              (then (bind ?line ?prompting) (break))))))
  ?prompting)
