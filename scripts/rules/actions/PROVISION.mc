; ----------------------------------------------------------------------------
; provision (action) - the counter stop of the provisioning errand
; (drivers/provisioning-driver.mc). Fires ONLY at the shop the cook KNOWS
; sells provisions. She grabs up to a basket k-carry-cap, never more than the
; kitchen larder is short of its target. A laden hand is then a live pressure:
; provision-rearm mints the general bring goal that carries the food TO THE
; KITCHEN (the larder room), put down only when she stands in it (bring chain).
; ----------------------------------------------------------------------------


; A pure act: the BUY CAP (basket vs larder shortfall vs what is already in
; hand) is the proposing think's arithmetic and rides the pattern; the body
; only fills the basket at the shop it stands in - the physical grabbing.
(action {@self PROVISION ?cap}:?PROVISION
  (motor body-motor)
  (duration (seconds 15 min))
  (effects
    ; The shelf is ONE food pile; the basket is ONE food pile in hand. Buying
    ; is a pile-to-pile transfer: decrement the shelf, top up the basket - never
    ; more than one bread-loaf explicitly represented, shop to hand to home.
    (spatial @self building): ?shop
    (for-each ?room (spatial ?shop rooms /env)
      (do
        (bind 0 ?shop-pile)
        (for-each ?pile-cand (spatial ?room contents pile /env)
          (if (attr-is ?pile-cand content-kind food)
              (then (bind ?pile-cand ?shop-pile))))
        (if (and ?shop-pile (> (attr ?shop-pile count) 0))
            (then
              (min ?cap (attr ?shop-pile count)): ?grab
              (set-attr ?shop-pile count (max 0 (- (attr ?shop-pile count) ?grab)))
              (bind 0 ?hand-pile)
              (for-each ?held-cand (spatial @self hold pile /env)
                (if (attr-is ?held-cand content-kind food)
                    (then (bind ?held-cand ?hand-pile))))
              (if (not ?hand-pile)
                  (then (create-entity pile ?room): ?new-basket
                        (set-attr ?new-basket content-kind food)
                        (set-attr ?new-basket count 0)
                        (spatial-write ?new-basket gripped-by (spatial @self left-hand) /env)
                        (bind ?new-basket ?hand-pile)))
              (set-attr ?hand-pile count (+ (attr ?hand-pile count) ?grab))
              (begin-belief {@self provisions-shop ?shop})))))
    (set-outcome ?PROVISION /succ)))
