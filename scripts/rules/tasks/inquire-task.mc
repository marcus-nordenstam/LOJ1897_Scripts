; ----------------------------------------------------------------------------
; inquire ?partner ?qs - the INQUIRY dialogue task: @self asks ?partner the question ?qs because he
; needs the fact it searches, and waits for the reply. Asked about what ?partner just said in their
; talk, the question answers that line (prompting-line), as a reply does. It succeeds when ?partner has replied to it
; - the fact, or "I don't know", which the hearing adopts as ?partner not knowing it
; (funcs/speech.mc). A question put in a talk that is over before he replies is put again in the next
; (asked-in-our-talk), the say driver seeking him out for it. Proposed by find-out (tasks/find-out-task.mc)
; and by get-acquainted (tasks/get-acquainted-task.mc), the two pursuits that know whom to ask.
; ----------------------------------------------------------------------------

(task {@self inquire ?partner ?qs}:?inquire
  (belief-timeout 15 min)
  (category social (scope (talk-with ?partner)))
  (hosts reply enter-talk)
  (tar @excl [k human] @object)
  (aux ?)
  (and
    (try
      (belief {@self SAY (qs ?..) ?partner /succ /caused_by ?inquire}:?SAY
        (when (replied ?partner ?SAY))
        (effects (set-outcome ?inquire /succ))))
    (try
      (when (poll (not (asked-in-our-talk ?partner ?inquire)))
            (substantial (prompting-line ?partner ?qs)))
      (effects
        (bind (as-reply-to ?qs (prompting-line ?partner ?qs)) ?question)
        (maintain-intent {@self intent {@self SAY ?question ?partner}})))
    (try
      (when (poll (not (asked-in-our-talk ?partner ?inquire)))
            (unsubstantial (prompting-line ?partner ?qs)))
      (effects
        (bind (inquiry-in-context ?partner ?qs) ?question)
        (maintain-intent {@self intent {@self SAY ?question ?partner}})))))

; (last-line-from ?talk ?speaker) - the last line ?speaker said to @self in ?talk, or @nothing.
(define-func last-line-from (?talk ?speaker)
  (bind @nothing ?last)
  (if (substantial ?talk)
      (then
        (for-each ?line (bb-public-read-keys ?talk bbk-line)
          (if (and (eq ?line.subject ?speaker) (eq ?line.auxiliary @self))
              (then (bind ?line ?last))))))
  ?last)

; (asked-in-our-talk ?who ?inquire) - the question of the inquiry ?inquire was put to ?who in the talk he
; and @self are in now: one put in a talk that is over goes unanswered, and is put again in the next.
(define-func asked-in-our-talk (?who ?inquire)
  (bind @false ?asked)
  (for-each ?SAY (every {@self SAY (qs ?..) ?who /succ /caused_by ?inquire})
    (if (said-in-our-talk ?SAY ?who) (then (bind @true ?asked) (break))))
  ?asked)

; (prompting-line ?who ?qs) - the line ?who said to @self in the talk they are in now that named
; what the question ?qs asks about: asking it answers that line, "Tom is ailing" - "Which Tom?". What
; he meant by a then, there, he, she or it is asked of his last line, the one that left it unsaid or
; answered the one asked before: "Who was there?" - "Where do you mean?" - "The Red Lion" - "When do
; you mean?". @fail when ?who said none here.
(define-func prompting-line (?who ?qs)
  (bind (nth 1 (nth k-msg-first-content-field ?qs)) ?asked)
  (bind (flip (and (is-clause ?asked) (eq ?asked.label means))
              (last-line-from (shared-talk ?who) ?who)
              (naming-line ?who ?asked))
        ?line)
  (flip (and (is-belief ?line) (said-in-our-talk ?line ?who)) ?line @fail))
