; ----------------------------------------------------------------------------
; buy ?kind - the lawful purchase of an instance of ?kind. Shops are the item source
; (STOCKTAKE stocks them), so: walk to a shop, find a shelf item of the kind, count its
; price out of the carrying-cash-pile, pay it into the shop's till, and take the item. The
; shelf sweep is the burgle/means loot-walk shape (env-truth room + content sweep, first
; hit is the pick). Concludes on hand. A shop is known: the acquire driver searches for one first.
; ----------------------------------------------------------------------------

(task {@self buy ?kind}:?buy
  (exclusive-group pursuit)
  (belief-timeout 30 min)
  (tar ?)
  (and
    ; not at a shop -> head to a shop @self KNOWS (any shop carries the stock).
    (try
      (role ?shop [k shop] (not (spatial @self building ?shop))
                    (select (score (near @self ?shop)) (policy roulette unknown-last))
        (when (empty (spatial @self hold ?kind)))
        (declare-utility fallback)
        (effects (maintain-proposal {@self enter-building ?shop}))))
    ; at a shop with a till -> the goods, the price counted into the hand, paid into the
    ; till, the goods taken. The goods are taken only once the price is in the till.
    (sequence
      (role ?till [k pile] {?till content-kind [k coin]}
                  (spatial @self can-reach ?till)
                  (unknown (spatial ?till gripped-by))
        (when (and (empty (spatial @self hold ?kind))
                   (is-a (spatial @self building): ?shop [k shop])))

        (stage
          (role ?goods (spatial (spatial @self space) contents) (is-a ?goods ?kind) (claimable ?goods)
                       (select (policy first-match)))
          (when (claim ?goods))
          (effects
            (if (not (bb-any ?buy bbk-goods))
                (then (bb-write ?buy bbk-goods ?goods)))))

        (stage
          (when (bb-any ?buy bbk-goods))
          (bind (bb-read ?buy bbk-goods) ?goods)
          (effects
            (any {@self carrying-cash-pile.count ?coins=0})
            (if (and -{@self /succ PILE-TRANSFER ? ?till /caused_by ?buy}
                     (unsubstantial (coin-pile-in-hand @self))
                     (>= ?coins (price ?goods)))
                (then (maintain-proposal {@self unpocket-coins (price ?goods)})))))

        (stage
          (bind (coin-pile-in-hand @self) ?counted)
          (effects
            (if (and (substantial ?counted)
                     -{@self /succ PILE-TRANSFER ?counted ?till /caused_by ?buy})
                (then (maintain-proposal {@self PILE-TRANSFER ?counted ?till})))))

        (stage
          (when {@self /succ PILE-TRANSFER ? ?till /caused_by ?buy})
          (bind (bb-read ?buy bbk-goods) ?goods)
          (effects
            (if (spatial @self can-reach ?goods)
                (then (maintain-proposal {@self GRASP ?goods (spatial @self right-hand)})))))))
    ; concluded: an instance of the kind is in hand.
    (try
      (when (not (empty (spatial @self hold ?kind))))
      (effects (set-outcome ?buy /succ)))))
