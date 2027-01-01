; ----------------------------------------------------------------------------
; buy ?kind - the lawful purchase of an instance of ?kind. Shops are the item source
; (STOCKTAKE stocks them), so: walk to a shop, find a shelf item of the kind, count its
; price out of the carrying-cash-pile, pay it into the shop's till, and take the item. The
; shelf sweep is the burgle/means loot-walk shape (env-truth room + content sweep, first
; hit is the pick). Concludes on hand. A shop is known: the acquire driver searches for one first.
; ----------------------------------------------------------------------------

(task {@self buy ?kind}:?buy
  (obs)
  (belief-timeout 30 min)
  (tar ?)
  (and
    ; in no shop that has goods of the kind and a till -> head to a shop @self KNOWS.
    (try
      (role ?shop ^shop (not (spatial @self unit ?shop))
                    (select (score (near @self ?shop)) (policy roulette unknown-last))
        (belief (empty (spatial @self hold ?kind)) (not (sold-here ?kind)))
        (declare-utility fallback)
        (effects (maintain-proposal {@self enter-building ?shop}))))
    ; in one -> up to its till, the goods, the price counted into the hand, paid into the till.
    (sequence
      (role ?till ^pile <of-coin ?till> (spatial ?till space (spatial @self space))
                  (unknown (spatial ?till gripped-by))
        (belief (empty (spatial @self hold ?kind)) (sold-here ?kind)
                -{@self /succ PILE-TRANSFER ? ? /(caused-by ?buy)})

        (stage
          (effects
            (if (not (spatial @self can-reach ?till /env))
                (then (maintain-proposal {@self go-to ?till reach})))))

        (stage
          (role ?goods (spatial (spatial @self space) contents) (is-a ?goods ?kind) (claimable ?goods)
                       (set-out-for-sale ?goods)
                       (select (policy first-match)))
          (claim ?goods)
          (effects
            (if (not (bb-any ?buy bbk-goods))
                (then (bb-write ?buy bbk-goods ?goods)))))

        (stage
          (belief (bb-any ?buy bbk-goods))
          (bind ?goods (bb-read ?buy bbk-goods))
          (effects
            (any /most-substantial {@self carrying-cash-pile.count ?coins=0})
            (if (and -{@self /succ PILE-TRANSFER ? ?till /(caused-by ?buy)}
                     (unsubstantial (coin-pile-in-hand @self))
                     (>= ?coins (price ?goods)))
                (then (maintain-proposal {@self unpocket-coins (price ?goods)})))))

        (stage
          (bind ?counted (coin-pile-in-hand @self))
          (effects
            (if (and (substantial ?counted)
                     -{@self /succ PILE-TRANSFER ?counted ?till /(caused-by ?buy)})
                (then (maintain-proposal {@self PILE-TRANSFER ?counted ?till})))))))
    ; paid -> he takes the goods.
    (try
      (belief {@self /succ PILE-TRANSFER ? ? /(caused-by ?buy)} (empty (spatial @self hold ?kind)))
      (bind ?goods (bb-read ?buy bbk-goods))
      (effects (maintain-proposal {@self get ?goods})))
    ; concluded: an instance of the kind is in hand.
    (try
      (belief (not (empty (spatial @self hold ?kind))))
      (effects (set-outcome ?buy /succ)))))

; ?goods lie where a customer takes them himself, not behind the counter: those wait until the keeper
; has set them on it (tasks/serve-customer-task.mc).
(define-func (set-out-for-sale ?goods)
  (bind ?closed (closed-area (spatial ?goods space)))
  (or (unsubstantial ?closed) (not (within-space ?goods ?closed))))

; The room @self is in is a shop's, with a till in it and goods of ?kind - in its keeper's hand, while he
; is served.
(define-func (sold-here ?kind)
  (spatial @self space): ?room
  (bind ?till @nothing)
  (for-each ?pile (spatial ?room contents pile)
    (if {?pile content-kind coin} (then (bind ?till ?pile))))
  (and (is-a (spatial @self unit) shop) (substantial ?till)
       (or (not (empty (spatial ?room contents ?kind)))
           (substantial (any {? serve-customer @self ?kind})))))
