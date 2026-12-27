; ----------------------------------------------------------------------------
; exchange.mc - a thing handed from one man to another (Merlin docs/plans/talk_and_top_task_design.md section 3).
; The giver makes his OFFER in a talk the two are in, once his offering line is said - in the talk,
; or as the opening of the hail that began it: an exchange, its offer record on its board keyed by the
; man offered (bbk-offer, boards/giving.mc). The man offered always answers it, as a hail is answered:
; he takes it (tasks/receive-task.mc) or turns it down (tasks/turn-down-task.mc).
; ----------------------------------------------------------------------------

; The coins of a gift a man not owed them is offered: what taking it is to him, in the band his
; economic situation puts it in (offer-utility).
(define-const k-gift-value 500.0)

; The longest a handover takes, from the answer to the coins in the purse: a receive still in its
; transition after it gives up (tasks/receive-task.mc).
(define-const k-handover-minutes 10)

; (new-exchange) - a new exchange, a shared object, for @self to make an offer in.
(define-func new-exchange ()
  (share-object (o /invent exchange)): ?exchange
  ?exchange)

; (make-exchange ?give ?within) - the exchange @self's give ?give makes as it starts, or joins: the one
; filed on the board of the act its offering line is said for (offer-since) - the pay it hands over,
; whose hail may have made it already (offer-by-hail), else the give itself - else a new one filed there.
(define-func make-exchange (?give ?within)
  (bind ?me-act (offer-since ?give))
  (bind ?me-exchange (bb-any ?me-act bbk-exchange))
  (if (unsubstantial ?me-exchange)
      (then (bind ?me-exchange (new-exchange))
            (bb-write ?me-act bbk-exchange ?me-exchange)))
  ?me-exchange)

; (offer-of ?giver ?recipient) - the exchange whose board holds ?giver's offer to ?recipient, or
; @nothing: an offer to @self by its record, any other only in an exchange he knows.
(define-func offer-of (?giver ?recipient)
  (bind ?found @nothing)
  (for-each ?exchange (cond (case (eq ?recipient @self) (bb-public-every ? bbk-offer @self))
                            (else (bb-public-every ? bbk-offer ?recipient /known)))
    (if (eq (bb-public-read-rec ?exchange bbk-offer ?recipient /giver) ?giver)
        (then (bind ?found ?exchange) (break))))
  ?found)

; (what-exchange ?other) - the exchange of an offer between @self and ?other, either way, or @nothing.
(define-func what-exchange (?other)
  (bind ?exchange (offer-of @self ?other))
  (if (unsubstantial ?exchange)
      (then (bind ?exchange (offer-of ?other @self))))
  ?exchange)

; (exchange-men ?exchange) - the giver and the man offered of ?exchange's offer.
(define-func exchange-men (?exchange)
  (bind ?men [])
  (for-each ?recipient (bb-public-members ?exchange bbk-offer)
    (bind ?men [?recipient (bb-public-read-rec ?exchange bbk-offer ?recipient /giver)])
    (break))
  ?men)

; (offer-state ?giver ?recipient) - offered, taken or turned-down; @nothing when no offer stands.
(define-func offer-state (?giver ?recipient)
  (bind ?exchange (offer-of ?giver ?recipient))
  (flip (substantial ?exchange) (bb-public-read-rec ?exchange bbk-offer ?recipient /state) @nothing))

; (offered-by ?giver) - an offer of ?giver's to @self stands unanswered.
(define-func offered-by (?giver)
  (eq (offer-state ?giver @self) offered))

; (offer-line ?giver ?recipient) - the line ?giver's offer to ?recipient was made with, as @self holds
; it, or @nothing.
(define-func offer-line (?giver ?recipient)
  (bind ?exchange (offer-of ?giver ?recipient))
  (bind ?line @nothing)
  (if (substantial ?exchange)
      (then (bind ?line (bb-public-read-rec ?exchange bbk-offer ?recipient /line))))
  (flip (is-belief ?line) ?line @nothing))

; (offer-thing ?giver ?recipient) - what ?giver's offer to ?recipient holds out, or @nothing: none is
; on it until his give names it.
(define-func offer-thing (?giver ?recipient)
  (bind ?exchange (offer-of ?giver ?recipient))
  (flip (substantial ?exchange) (bb-public-read-rec ?exchange bbk-offer ?recipient /thing) @nothing))

; (offered-thing ?giver) - what ?giver holds out to @self, or @nothing.
(define-func offered-thing (?giver)
  (offer-thing ?giver @self))

; (set-offer-state ?giver ?state) - @self answers ?giver's offer to him: taken or turned-down.
(define-func set-offer-state (?giver ?state)
  (bind ?exchange (offer-of ?giver @self))
  (if (substantial ?exchange)
      (then (bb-public-write-rec ?exchange bbk-offer @self /(state ?state)))))

; (make-offer ?give ?thing ?recipient ?line) - @self offers ?recipient ?thing, what his give ?give hands
; over, by the line ?line said to him; an offer his hail made already (offer-by-hail) is given its thing.
(define-func make-offer (?give ?thing ?recipient ?line)
  (bind ?exchange (make-exchange ?give @nothing))
  (if (substantial (offer-of @self ?recipient))
      (then (bb-public-write-rec ?exchange bbk-offer ?recipient /(thing ?thing)))
      (else (bb-public-write-rec ?exchange bbk-offer ?recipient /(giver @self) /(thing ?thing) /(state offered) /(line ?line)))))

; (offer-by-hail ?partner) - @self's hail of ?partner opened with a give: just as a hail starts a talk, it
; starts the exchange, from its first line - the offer is made by that opening in the exchange of the act
; it is said for (make-exchange), a pay or a give to ?partner, and the give hands the thing over within it
; (tasks/give-task.mc).
(define-func offer-by-hail (?partner)
  (bind ?line (hail-line @self ?partner))
  (bind ?act (any /most-substantial {@self pay ?partner ?}))
  (if (not (is-belief ?act))
      (then (bind ?act (any /most-substantial {@self give ? ?partner}))))
  (if (and (gives-opening ?line) (is-belief ?act) (unsubstantial (offer-of @self ?partner)))
      (then
        (bind ?exchange (make-exchange ?act @nothing))
        (bb-public-write-rec ?exchange bbk-offer ?partner /(giver @self) /(state offered) /(line ?line)))))

; (clear-offer ?give ?recipient) - @self's give ?give to ?recipient is over: its offer record goes.
(define-func clear-offer (?give ?recipient)
  (bind ?exchange (bb-any (offer-since ?give) bbk-exchange))
  (if (substantial ?exchange)
      (then (bb-public-clear-rec ?exchange bbk-offer ?recipient))))

; (offer-msg ?msg) - ?msg offers a thing: an offering line, or a hail's opening stating a give.
(define-func offer-msg (?msg)
  (or (matches ?msg (formulaic offer ?..)) (matches ?msg (formulaic give-opening ?..))))

; (offer-said ?recipient ?since) - the line @self offered ?recipient a thing with, said since ?since, an
; act of his, began, as the log of the talk between them holds it, or @nothing.
(define-func offer-said (?recipient ?since)
  (bind ?talk (talk-with ?recipient))
  (bind ?said @nothing)
  (if (substantial ?talk)
      (then
        (for-each ?line (bb-public-read-keys ?talk bbk-line)
          (if (and (eq ?line.subject @self) (eq ?line.auxiliary ?recipient) (offer-msg ?line.target)
                   (happened-since ?line ?since))
              (then (bind ?said ?line) (break))))))
  ?said)

; (offer-since ?give) - the act of @self's the offering line of his give ?give is said for: the pay it
; hands over, which says it from its start, else the give itself.
(define-func offer-since (?give)
  (bind ?pay (caused-by ?give {@self pay ? ? /ever}))
  (flip (is-belief ?pay) ?pay ?give))

; (offer-phrase ?act) - the phrase @self offers what he hands over by ?act with, a give or a pay: a
; payment for a pay, hush money for a bribe's, a gift for a give with no pay among its causes.
(define-func offer-phrase (?act)
  (bind ?pay (flip (eq ?act.label pay) ?act (caused-by ?act {@self pay ? ? /ever})))
  (cond (case (not (is-belief ?pay)) gift-offer)
        (case (is-belief (caused-by ?pay {@self bribe ? /ever})) hush-offer)
        (else payment-offer)))

; (owed-by ?giver) - @self holds ?giver owes him money: terms of his demand a pay of ?giver's to him,
; or a debt of ?giver's to him.
(define-func owed-by (?giver)
  (bind ?owed (substantial (any {?giver owe @self})))
  (for-each ?terms (every {@self terms ?giver ?})
    (bind ?demanded (terms-condition-act ?terms))
    (if (and (terms-demand ?terms) (eq ?demanded.label pay) (eq ?demanded.target @self))
        (then (bind ?owed @true) (break))))
  ?owed)

; (gives-opening ?line) - the line ?line is a hail's opening stating a give.
(define-func gives-opening (?line)
  (and (is-belief ?line) (matches ?line.target (formulaic give-opening ?..))))

; (hail-offers-owed ?speaker) - ?speaker's hail of @self opened with a give of what @self holds he owes him.
; (gift-unanswered-in ?talk) - a line in ?talk's log opened to @self with a give - the hail that brought
; its speaker into the talk, or a line said in it - whose offer stands unanswered on its exchange's own
; record (offered-by): he hears him out before he takes his leave.
(define-func gift-unanswered-in (?talk)
  (bind ?unanswered @false)
  (for-each ?line (bb-public-read-keys ?talk bbk-line)
    (if (and (eq ?line.auxiliary @self) (gives-opening ?line) (offered-by ?line.subject))
        (then (bind ?unanswered @true) (break))))
  ?unanswered)

(define-func hail-offers-owed (?speaker)
  (and (gives-opening (hail-line ?speaker @self)) (owed-by ?speaker)))

; (takes-by-reason ?giver) - @self takes ?giver's offer whatever he is doing: it came with the hail he
; took up, which stated it, or he holds ?giver owes him.
(define-func takes-by-reason (?giver)
  (or (gives-opening (offer-line ?giver @self)) (owed-by ?giver)))

; (receive-reason-utility ?giver) - what taking ?giver's offer is worth to @self by his reason to: money
; owed him, in the obligation band; an offer the hail he took up stated, in the need band.
(define-func receive-reason-utility (?giver)
  (flip (owed-by ?giver) (utility obligation k-hail-terms-value) (utility need k-hail-means-value)))

; (hush-offered ?giver) - ?giver's offer to @self was made with a line buying his silence.
(define-func hush-offered (?giver)
  (bind ?line (offer-line ?giver @self))
  (and (is-belief ?line) (matches ?line.target (formulaic hush-offer))))

; (honest) - @self holds his own honesty good (thinks/classify/conduct/classify-self-conduct.mc).
(define-func honest ()
  (substantial (any {@self honesty good})))

; (offer-utility ?giver) - what taking ?giver's offer of money he is not owed is to @self, as a packed
; utility: a need to the destitute, an errand to the poor or the struggling, else a want.
(define-func offer-utility (?giver)
  (bind ?situation (any /most-substantial {@self economic-situation ?}))
  (bind ?band (flip (is-belief ?situation) ?situation.target @nothing))
  (utility (cond (case (and (is-kind ?band) (is-a ?band destitute)) need)
                 (case (and (is-kind ?band) (or (is-a ?band poor) (is-a ?band struggling-finances))) errand)
                 (else want))
           k-gift-value))

; (offer-response ?giver) - the response @self gives ?giver's offer as he takes it: none for money he is
; owed or one buying his silence, a blessing from the poor, else his thanks.
(define-func offer-response (?giver)
  (bind ?situation (any /most-substantial {@self economic-situation ?}))
  (bind ?band (flip (is-belief ?situation) ?situation.target @nothing))
  (cond (case (or (owed-by ?giver) (hush-offered ?giver)) @nothing)
        (case (and (is-kind ?band) (or (is-a ?band destitute) (is-a ?band poor)))
              (formulaic blessing-response))
        (else (formulaic thanks-response))))

; (answered-line ?partner) - the line ?partner's hail or offer to @self was made with, as he holds it, or
; @nothing.
(define-func answered-line (?partner)
  (bind ?line (hail-line ?partner @self))
  (if (not (is-belief ?line))
      (then (bind ?line (offer-line ?partner @self))))
  ?line)

; (set-answer ?partner ?state) - @self answers ?partner's hail of him, else his offer to him.
(define-func set-answer (?partner ?state)
  (if (substantial (hail-talk ?partner @self))
      (then (set-hail-state ?partner ?state))
      (else (set-offer-state ?partner ?state))))

