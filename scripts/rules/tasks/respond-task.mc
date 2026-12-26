; ----------------------------------------------------------------------------
; respond ?speaker ?line - the RESPONSE dialogue task: @self says the one line ?speaker's heard
; ?line asks for, caused by it (reply-to, funcs/talk.mc): a question answered from his
; own mind - "I don't know" when he does not know - a flirt answered, a remark met, tidings met with his own or
; received, a statement met with what he knew of it and felt about it. Proposed by the respond
; driver (drivers/respond-driver.mc); it succeeds when the line is said, or at
; once when the line asks for nothing he can say, and with that he is no longer obliged to respond
; to it (reply-settled, funcs/talk.mc). Asked his news, "What is new?", he answers by telling it
; (tasks/tell-news-task.mc) and then asks back, "And you?" (tasks/hear-news-task.mc), once in a talk: not
; when he has heard the asker's news in it already. He owes the line its reply until both are done. A reply to the line he intends for something else - a
; decision already made, a confession (rules/intenders/confess-intender.mc) - is his reply: the
; task drafts none of its own while it stands, and succeeds when it is said. It is one verbal act with a hail and the answers to one
; (exclusive-group verbal-act), so a line said to a man while he hails is answered once his hail is.
; A reply is a few words over his shoulder (flags pausing): it PAUSES his running top-task rather than
; ending it, while it says its line by the talk's rules - in his turn, within earshot. A reply he must
; first walk up to the man to give, or that has waited long for its turn, pauses nothing: it
; competes as any task does.
; ----------------------------------------------------------------------------

(task {@self respond ?speaker ?line}:?respond
  (belief-timeout 15 min)
  (flags pausing)
  (exclusive-group verbal-act)
  (tar @excl ^human)
  (aux ?)
  (preemptive-or
    (try
      (belief {@self hear-news ?speaker ?line /fail /(caused-by ?respond)}
        (effects
          (reply-settled ?speaker ?line)
          (set-outcome ?respond /succ))))
    (sequence
      (belief (asks-news ?line))
      (stage
        (effects
          (if (unsubstantial (any {@self tell-news ?speaker ?line /succ /ever}))
              (then (maintain-proposal {@self tell-news ?speaker ?line})))))
      (stage
        (effects
          (if (not (news-heard-in-talk ?speaker))
              (then (maintain-proposal {@self hear-news ?speaker ?line})))))
      (stage
        (effects
          (reply-settled ?speaker ?line)
          (set-outcome ?respond /succ))))
    (try
      (belief {@self SAY ?reply ?speaker /succ /(caused-by ?respond)}
        (when (eq (replied-to ?reply) ?line))
        (effects
          (reply-settled ?speaker ?line)
          (set-outcome ?respond /succ))))
    (try
      (belief (answered ?line))
      (effects
        (reply-settled ?speaker ?line)
        (set-outcome ?respond /succ)))
    (try
      (role ?speaker {?speaker SAY ?msg ? /past}:?line
        (bind (reply-to ?line ?speaker) ?reply)
        (latch-eval (substantial ?reply))
        (belief (not (reply-intended ?line ?respond)))
        (effects
          (bind (prefaced (as-reply-to ?reply ?line) ?line) ?said)
          (maintain-intent {@self intent {@self SAY ?said ?speaker}}))))
    (try
      (role ?speaker {?speaker SAY ?msg ? /past}:?line
        (belief (not (reply-intended ?line ?respond)))
        (effects
          (reply-settled ?speaker ?line)
          (set-outcome ?respond /succ))))))

; (answered ?line) - @self has said a line answering ?line, as the log of the talk it was said in has it: a
; reply to it that asks nothing back.
(define-func answered (?line)
  (bind @false ?answered)
  (bind (said-in ?line) ?talk)
  (if (substantial ?talk)
      (then (for-each ?said (bb-public-read-keys ?talk bbk-line)
              (if (and (eq ?said.subject @self) (eq (replied-line ?said) ?line) (not (matches ?said.target (qs ?..))))
                  (then (bind @true ?answered) (break))))))
  ?answered)

; (reply-intended ?line ?respond) - @self intends an answer to the line ?line that the respond ?respond did
; not draft.
(define-func reply-intended (?line ?respond)
  (bind @false ?intended)
  (for-each ?intent (every <intends-to-say @self ? ?line.subject>:@o)
    (bind ?intent.target ?said)
    (if (and (eq (replied-to ?said.target) ?line) (not (matches ?said.target (qs ?..)))
             (not (has-cause ?intent ?respond)))
        (then (bind @true ?intended) (break))))
  ?intended)

; (reply-settled ?speaker ?line) - @self has responded to ?speaker's line ?line: its record no longer
; says a reply is owed.
(define-func reply-settled (?speaker ?line)
  (bind (said-in ?line) ?talk)
  (if (and (substantial ?talk) (substantial (bb-public-read-rec ?talk bbk-line ?line /reply)))
      (then (bb-public-write-rec ?talk bbk-line ?line /(reply @nothing)))))

; (replied-out-of-order ?line) - @self has already replied to a line said after ?line in the talk
; ?line was said in: a reply to ?line now comes out of the order the lines were said in.
(define-func replied-out-of-order (?line)
  (bind @false ?past)
  (bind @false ?out)
  (bind (said-in ?line) ?talk)
  (if (substantial ?talk)
      (then
        (for-each ?later (bb-public-read-keys ?talk bbk-line)
          (cond (case (eq ?later ?line) (bind @true ?past))
                (case (and ?past (neq ?later.subject @self) (replied @self ?later))
                      (bind @true ?out) (break))))))
  ?out)

; (prefaced ?reply ?line) - the reply ?reply to the line ?line, as it is said: out of order
; (replied-out-of-order) it carries, as its context, the line it replies to - the question he was
; asked or what he was told - said before it as a sentence of its own. The wording is the pack's
; (:CONTEXT, Messages.mgr).
(define-func prefaced (?reply ?line)
  (cond (case (not (replied-out-of-order ?line)) ?reply)
        (case (matches ?line.target (qs ?..)) (set-msg-rider ?reply /(context asked ?line.subject ?line.target)))
        (else (set-msg-rider ?reply /(context quote ?line.subject ?line.target)))))

; (reply-to ?line ?speaker) - the response @self gives ?speaker's heard line ?line, or @nothing.
(define-func reply-to (?line ?speaker)
  (bind ?line.target ?msg)
  (switch (line-kind ?line)
    (on question (answer-to ?msg ?speaker))
    (on flirtation (flirt-reply ?speaker))
    (on smalltalk (smalltalk-reply (what-talk @self)))
    (on tidings (tidings-reply ?speaker))
    (on farewell (formulaic farewell-response))
    (on statement (statement-reply ?line))
    (else @nothing)))

; (tidings-reply ?speaker) - what @self answers ?speaker's tidings with: their receipt. His own news he
; tells only when asked (tasks/tell-news-task.mc).
(define-func tidings-reply (?speaker)
  (formulaic receipt-response))

; (smalltalk-reply ?talk) - what @self answers a remark with in ?talk: his own remark, building on
; it, or having none, agreement.
(define-func smalltalk-reply (?talk)
  (bind (smalltalk-line ?talk) ?remark)
  (if (substantial ?remark)
      (then ?remark)
      (else (formulaic agree-response))))

; (flirt-reply ?partner) - what @self answers a flirt of ?partner's with, his motives choosing: a flirt
; back to one he fancies, a rebuff - heard as the slight it is - to one he dislikes, else flattered.
(define-func flirt-reply (?partner)
  (cond (case (substantial (any {@self fancy|desire|crave ?partner})) (formulaic return-compliment))
        (case (substantial (any {@self dislike|detest ?partner})) (formulaic manners-refusal))
        (else (formulaic flattered-response))))

; (answer-to ?qs ?partner) - what @self says to ?partner's question ?qs: one line for every question
; it asks (answer-all), else its one question's answer (answer-one).
(define-func answer-to (?qs ?partner)
  (bind (msg-sentences ?qs) ?questions)
  (if (> (count ?questions) 1)
      (then (answer-all ?questions ?partner))
      (else (answer-one ?qs ?partner))))

; (answer-all ?questions ?partner) - one line answering each of ?partner's ?questions with the whole
; fact it asks; what he cannot answer with a fact is left unsaid, and when no question has one, the
; first's answer is the line ("I don't know").
(define-func answer-all (?questions ?partner)
  (bind (concat) ?facts)
  (bind @nothing ?first)
  (for-each ?question ?questions
    (bind (qs /utterable ?question) ?single)
    (bind (answer-one ?single ?partner) ?answer)
    (if (unsubstantial ?first) (then (bind ?answer ?first)))
    (if (and (matches ?answer (msg ?..)) (not (matches ?answer (msg @unknown))))
        (then (bind (concat ?facts (if (whole-facts ?answer)
                                       (then (msg-sentences ?answer))
                                       (else (said-content-relations ?answer ?single ?partner))))
                    ?facts))))
  (if (> (count ?facts) 0)
      (then (set-msg-rider (with-sentences (msg /utterable /reply) ?facts) /(telling account)))
      (else ?first)))

; The reply of a man who holds what he was asked only by the asker's telling: what that was, ?told's first.
(define-func only-told-reply (?told)
  (bind (nth 0 ?told) ?otr-first)
  (formulaic /reply only-told-response ?otr-first))

; (answer-one ?qs ?partner) - what @self says to ?partner's question ?qs: its content evaluated in
; his mind, or "nothing much" when it asked his news and he has none. What a man does is answered
; with the whole fact, whose it is as well as what: "I am a superintendent at the Land Registry".
; An answer he is less than sure of rides how sure he is of what it says (/(certainty @likely)). A name
; given for the man asked whose name it is - "What is your name?", "Who is this?" over him pointed at -
; tells who he is: the line carries (/identifies <him> <the name>). A man or a thing he holds only by what
; ?partner himself told him he answers with that: "Only what you told me: that Thomas Baker killed him." A
; question read only as its words corrected (/(rewritten @true), the typo pass) is answered in full, saying
; which question it answers: "Thomas Baker killed him", never "Thomas Baker".
(define-func answer-one (?qs ?partner)
  (bind (eval-msg /output-unknown-on-fail ?qs ?partner) ?answer)
  (bind (asked-in (msg-content ?qs ?partner)) ?searched)
  (bind (flip (and (is-object ?answer) (is-content-relation ?searched)) (episodes-of ?searched) []) ?ao-rests-on)
  (bind (and (eq (msg-rider ?qs /rewritten) @true) (substantial ?answer) (not (matches ?answer (msg ?..)))
             (not (matches ?answer (formulaic ?..))))
        ?ao-in-full)
  (bind (flip ?ao-in-full (filled-answer (msg-content ?qs ?partner) ?answer) []) ?ao-filled)
  (bind (> (count ?ao-filled) 0) ?ao-filled-any)
  (bind (cond (case ?ao-filled-any (nth 0 ?ao-filled)) (else ?answer)) ?ao-said)
  (bind (cond (case (and (is-content-relation ?searched) (matches ?searched.label name) (is-object ?searched.subject))
                    ?searched.subject)
              (else @nothing))
        ?ao-named)
  (cond
    (case (and (is-object ?ao-named) (is-name ?answer))
      (answer-as-sure (set-msg-rider (msg /utterable /reply ?ao-said) /(identifies ?ao-named ?answer)) ?qs ?partner))
    (case (and (matches ?qs (qs (news-for ?..))) (unsubstantial ?answer))
      (formulaic no-news-response))
    (case (told-only-by ?ao-rests-on ?partner)
      (only-told-reply ?ao-rests-on))
    (case ?ao-filled-any
      (answer-as-sure (msg /utterable /reply ?ao-said) ?qs ?partner))
    (case (and (is-content-relation ?searched) (matches ?searched.label job) (is-object ?answer))
      (answer-as-sure (msg /utterable /reply {?searched.subject job ?answer}) ?qs ?partner))
    (case (matches ?answer (msg ?..))
      (answer-as-sure ?answer ?qs ?partner))
    (case (matches ?answer (formulaic ?..)) ?answer)
    (else (answer-as-sure (msg /utterable /reply ?answer) ?qs ?partner))))
