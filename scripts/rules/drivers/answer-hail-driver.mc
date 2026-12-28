; ----------------------------------------------------------------------------
; answer-hail (driver). A hail - a (formulaic opening-phrase ..) said to @self to its end by a man
; in a talk (funcs/talk.mc) - is ALWAYS answered. Taking it up is never unbeatable: it competes with what
; he is doing at its real price, which a reason sets high (reason-utility) - he means to speak to the
; hailer (a line of his to him, a take-up begun, a task of his toward him), the hailer obliges him (an
; officer of the law, one he answers to), his opening gives him money he holds is owed him
; (hail-offers-owed, funcs/exchange.mc), it calls him to urgent news (hail-urgent), or he means to honour terms the hailer holds over him
; (honours-terms-of). A REFUSAL is a decision made, and bids unbeatable (CLAUDE.md, the utility bands):
; a hail made in a talk he took his leave of for a purpose still pending (left-for, funcs/talk.mc) he
; turns down naming that purpose, unless the hailer obliges him; averse to him (averse-hailer), he REBUFFS him - the retort when he despises him or is less polite than
; k-rebuff-politeness, else the curt refusal; had his fill of company, the WEARY refusal. With no reason,
; taking the hail up is weighed at what it is worth to him (hail-utility). A hail from within an activity he takes part in - a fellow guest's at the wedding,
; a customer's at the bar he serves, the hail made in his own talk - is part of it and never competes
; with its own acts (the talk it opens is started within it, note-talk-within, funcs/talk.mc); one from
; outside competes with his running top-task, his whole part in its activity. Outbid, he turns it down at once,
; naming what outbid it (drivers/busy-decline-driver.mc), and owes the hailer a hail of his own
; (owe-hail-back, funcs/talk.mc). Taking up is tasks/take-up-task.mc, turning down
; tasks/turn-down-task.mc, and once begun either finishes. A man in a talk answers as a line of it:
; the hail was made in his talk, and taking it up brings the hailer in.
; The hail is the record of him on the board of the talk he was hailed in (bbk-hail, boards/talk.mc):
; he answers while it says hailed. A man he is hailing himself he does not answer: two men who hail
; each other have each taken the other up (tasks/hail-task.mc).
; ----------------------------------------------------------------------------

; Below this politeness a man retorts to a hailer he is averse to rather than refusing him curtly.
(define-const k-rebuff-politeness 0.5)

; (averse-hailer ?speaker) - @self is averse to ?speaker, who holds no office and is not one he answers to.
(define-func averse-hailer (?speaker)
  (and (averse-to ?speaker) (not (obligation-hail ?speaker))))

; (retorts-to ?speaker) - @self answers ?speaker's hail with a retort: he despises him, or is not polite.
(define-func retorts-to (?speaker)
  (any /most-substantial {@self politeness ?politeness=0.5})
  (or (substantial (any {@self despise ?speaker})) (< ?politeness k-rebuff-politeness)))

; (answers-by-reason ?speaker) - @self has a reason to take ?speaker's hail up: he means to speak to him
; himself, ?speaker obliges him, ?speaker's opening gives him what he is owed or calls him to urgent news,
; or he honours his terms.
(define-func answers-by-reason (?speaker)
  (or (means-to-speak-to ?speaker) (obligation-hail ?speaker) (hail-offers-owed ?speaker)
      (hail-urgent ?speaker) (honours-terms-of ?speaker)))

; (hail-urgent ?speaker) - ?speaker's hail of @self opens with a call to urgent news: a man stops to hear
; it whoever brings it.
(define-func hail-urgent (?speaker)
  (matches (hail-line ?speaker @self) (formulaic urgent-opening ?..)))

; (reason-utility ?speaker) - what taking ?speaker's hail up is worth to @self by his reason to: the
; hail's own worth when it obliges him or offers what he is owed (hail-utility), the obligation band for
; terms he means to honour, else the need band for a man he means to speak to or who calls him to urgent
; news.
(define-func reason-utility (?speaker)
  (cond (case (or (obligation-hail ?speaker) (hail-offers-owed ?speaker)) (hail-utility ?speaker))
        (case (honours-terms-of ?speaker) (utility obligation k-hail-terms-value))
        (else (utility need k-hail-means-value))))

; (honours-terms-of ?maker) - @self means to honour terms ?maker holds over him: an intent of his to do
; what they demand, or his forgoing what they forbid, is caused by them. A man who means to pay his
; blackmailer answers him, however he fears him; one who refuses avoids him.
(define-func honours-terms-of (?maker)
  (bind ?honours @false)
  (for-each ?terms (every {?maker terms @self ?})
    (if (substantial (any {@self intent|forgo ? /(caused-by ?terms)}))
        (then (bind ?honours @true) (break))))
  ?honours)

; (means-to-speak-to ?speaker) - @self means to speak to ?speaker himself: a line to him intended that
; is none of a hail's own (hail-own-intent, funcs/talk.mc) - his refusal of the hail is his answer, not a
; reason to take it up - a take-up of his hail begun, or a task of his toward him (pursues).
(define-func means-to-speak-to (?speaker)
  (or (substantial (any <intends-to-say @self ? ?speaker (where (not (hail-own-intent @o)))>:@o))
      (substantial (any {@self take-up ?speaker}))
      (pursues ?speaker)))

; (pursues ?man) - a task of @self's, proposed or running, has ?man for its target or its auxiliary:
; a hail of him, a loan sought of him, a question put to him. Answering his hail, taking it up or
; turning it down, is none: it is what the reason decides.
(define-func pursues (?man)
  (bind ?pursues @false)
  (for-each ?act (concat (proposals {@self ? ?man}) (proposals {@self ? ? ?man}))
    (if (and (is-a ?act.label task) (neq ?act.label take-up) (neq ?act.label turn-down))
        (then (bind ?pursues @true) (break))))
  ?pursues)

(driver answer-hail-driver
  (role ?talk (bb-public-every ?talk bbk-hail @self)
    (role ?speaker (bb-public-read-rec ?talk bbk-hail @self /hailer)
      (belief (hailed-in ?talk) (may-answer ?speaker))
      (preemptive-or
        (try
          (belief (substantial (left-for ?talk)) (not (obligation-hail ?speaker)))
          (declare-utility unbeatable)
          (effects
            (bind ?reason (under-way (left-for ?talk)))
            (maintain-proposal {@self turn-down ?speaker (formulaic excused-refusal ?reason)})))
        (try
          (belief (answers-by-reason ?speaker))
          (bind ?reason (reason-utility ?speaker))
          (declare-utility (utility-band ?reason) (utility-value ?reason))
          (effects (maintain-proposal {@self take-up ?speaker})))
        (try
          (belief (averse-hailer ?speaker) (retorts-to ?speaker))
          (declare-utility unbeatable)
          (effects (maintain-proposal {@self turn-down ?speaker (formulaic hail-rebuff)})))
        (try
          (belief (averse-hailer ?speaker))
          (declare-utility unbeatable)
          (effects (maintain-proposal {@self turn-down ?speaker (formulaic busy-refusal)})))
        (try
          (belief (substantial (any {@self company crowded})))
          (declare-utility unbeatable)
          (effects (maintain-proposal {@self turn-down ?speaker (formulaic weary-refusal)})))
        (try
          (bind ?utility (hail-utility ?speaker))
          (declare-utility (utility-band ?utility) (utility-value ?utility))
          (effects (maintain-proposal {@self take-up ?speaker})))))))
