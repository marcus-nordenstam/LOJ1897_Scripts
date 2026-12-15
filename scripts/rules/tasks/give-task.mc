; ----------------------------------------------------------------------------
; give ?thing ?recipient - hand a thing to a man, the giver's own act of the exchange it makes
; (funcs/exchange.mc). @self takes the thing if he does not hold it and means to say ?recipient his
; offering line, unless the pay it hands over said it already (tasks/pay-task.mc): the say driver says it in the talk the two are in, or hails him with it as the opening
; when they are in none (hail-opening, funcs/talk.mc) - a briber's line excepted, said only in a talk.
; The line said and the two talking, he makes the offer - a hail that opened with the give made it with
; that opening (offer-by-hail, funcs/exchange.mc), as a hail makes its talk - comes within ?recipient's reach - the man
; offered stays where he is - holds the thing out (PRESENT) and waits facing him (AWAIT). It is done once ?recipient has taken it from his hand, and fails when he turns it
; down, when the talk is lost after the offer - neither the two talking nor his hail standing - when the hail made for it fails or ?recipient could not
; be found, or when ?recipient is dead. The giver's primary act of an exchange, which it makes as it starts (make-exchange,
; funcs/exchange.mc); a talk allows exchanges. It holds his legs while it runs: whatever would walk him off
; (his place in the talk) takes him from the handover, and competes with it. The ended
; {@self give ?thing ?recipient} belief IS the give memory.
; ----------------------------------------------------------------------------

(task {@self give ?thing ?recipient}:?give
  (belief-timeout 15 min)
  (holds legs-motor)
  (flags other-party)
  (tar @excl [k physical-object] @object)
  (aux [k human] @object)
  (failure-cond (or (eq (offer-state @self ?recipient) turned-down)
                    (and (substantial (offer-of @self ?recipient)) (not (in-same-talk @self ?recipient))
                         (not (hailing ?recipient)))))
  (cease (clear-offer ?give ?recipient))
  (and
    (try
      (when (and (unsubstantial (offer-thing @self ?recipient))
                 (!= (spatial ?thing held-by) @self)
                 (!= (spatial ?thing held-by) ?recipient)))
      (effects (maintain-proposal {@self take ?thing})))
    (try
      (when (and (= (spatial ?thing held-by) @self) (unsubstantial (offer-said ?recipient (offer-since ?give)))))
      (effects
        (bind (offer-phrase ?give) ?offer)
        (maintain-intent {@self intent {@self SAY (formulaic /opener ?offer) ?recipient}})))
    (try
      (when (and (unsubstantial (offer-thing @self ?recipient))
                 (= (spatial ?thing held-by) @self)
                 (or (substantial (offer-of @self ?recipient))
                     (and (in-same-talk @self ?recipient)
                          (substantial (offer-said ?recipient (offer-since ?give)))))))
      (effects (make-offer ?give ?thing ?recipient (offer-said ?recipient (offer-since ?give)))))
    (try
      (when (and (substantial (offer-thing @self ?recipient)) (= (spatial ?thing held-by) @self)
                 (not (spatial @self can-reach ?recipient /env))))
      (effects (maintain-proposal {@self go-to ?recipient [k reach]})))
    (try
      (when (and (substantial (offer-thing @self ?recipient)) (= (spatial ?thing held-by) @self)
                 (spatial @self can-reach ?recipient /env)))
      (effects (bind (spatial ?thing gripped-by) ?hand)
               (maintain-proposal {@self PRESENT ?recipient ?hand})
               (maintain-proposal {@self AWAIT ?recipient})))
    (try
      (when (and (eq (offer-state @self ?recipient) taken) (!= (spatial ?thing held-by) @self)))
      (effects (set-outcome ?give /succ)))
    (try
      (belief {@self hail ?recipient /fail /caused_by ?give}
        (effects (set-outcome ?give /fail))))
    (try
      (belief {@self go-to ?recipient ? /fail /caused_by ?give}
        (effects (set-outcome ?give /fail))))
    (try
      (role ?recipient {?recipient condition [k dead]}
        (effects (set-outcome ?give /fail))))))
