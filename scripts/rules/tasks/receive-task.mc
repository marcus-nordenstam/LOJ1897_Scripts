; ----------------------------------------------------------------------------
; receive ?giver - take what ?giver offers @self (funcs/exchange.mc): the man offered's own act of the
; exchange, proposed as his answer to the offer (drivers/answer-offer-driver.mc), beside turning it
; down. HOW IT OPENS (opening-transition), in transition from its start: begun, the handover is
; finished whatever his proposer does. His answer, taken, goes on the offer record; he waits where he
; stands for ?giver to come within his reach (tasks/give-task.mc), sets down what his right hand holds when both are full, takes the thing, and puts coins
; into his carrying-cash-pile. It succeeds when he has the thing: held, or coins in his purse. Having it, he
; means to give the response the offer asks for (offer-response) - his thanks for a gift, nothing for money he
; is owed - a reply to the offering line, or, when the hail's opening offered it and his take-up answered that,
; a line of its own: an intent of his own, which the receiving does not wait on. It fails when the offer is gone
; before he has the thing - the talk lost, the give called off - or ?giver is dead.
; ----------------------------------------------------------------------------

(task {@self receive ?giver}:?receive
  (activity (what-exchange ?giver))
  (belief-timeout 15 min)
  (flags conversation)
  (tar [k human] @object)
  (success-cond (substantial (tolerate (bb-any ?receive bbk-received))))
  (failure-cond (substantial (any {?giver condition [k dead]})))
  (opening-transition
    (give-up k-handover-minutes min)
    (sequence
      (stage
        (when (substantial (offered-thing ?giver)))
        (effects
          (bb-write ?receive bbk-offered (offered-thing ?giver))
          (bind (offer-response ?giver) ?response)
          (bind (offer-line ?giver @self) ?line)
          (if (and (substantial ?response) (is-belief ?line))
              (then (bb-write ?receive bbk-reply (flip (gives-opening ?line) ?response (as-reply-to ?response ?line)))))
          (set-offer-state ?giver taken)))
      (stage
        (when (spatial @self can-reach ?giver /env)))
      (stage
        (bind (bb-any ?receive bbk-offered) ?thing)
        (effects
          (if (and (!= (spatial ?thing held-by) @self) (not (is-object (free-hand))))
              (then
                (bind (nth 0 (spatial (spatial @self right-hand) grip)) ?held)
                (bind (claim (set-down-spot ?held (spatial @self space)) ?held) ?spot)
                (if (is-spot ?spot)
                    (then (maintain-proposal {@self put ?held ?spot})))))))
      (stage
        (bind (bb-any ?receive bbk-offered) ?thing)
        (effects
          (if (!= (spatial ?thing held-by) @self)
              (then
                (if (substantial (offer-of ?giver @self))
                    (then (maintain-proposal {@self take ?thing}))
                    (else (set-outcome ?receive /fail)))))))
      (stage
        (bind (bb-any ?receive bbk-offered) ?thing)
        (effects
          (if (and (= (spatial ?thing held-by) @self) (substantial (any {?thing content-kind [k coin]})))
              (then (maintain-proposal {@self pocket-coins ?thing})))))
      (stage
        (bind (bb-any ?receive bbk-offered) ?thing)
        (when (or (and (= (spatial ?thing held-by) @self) (unsubstantial (any {?thing content-kind [k coin]})))
                  (substantial (any {@self pocket-coins ?thing /succ}))))
        (effects
          (if (substantial (tolerate (bb-any ?receive bbk-reply)))
              (then
                (bind (bb-any ?receive bbk-reply) ?reply)
                (begin-intent {@self intent {@self SAY ?reply ?giver}})))
          (bb-write ?receive bbk-received @true)
          (done-opening-transition ?receive)))))
  (try (effects (set-outcome ?receive /succ))))
