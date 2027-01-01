; ----------------------------------------------------------------------------
; shopkeeping (action) - the stocktake round + the morning re-stock.
;
; The clerk, at his counter with the standing stocktake goal, spends half an
; hour attending to every item he believes is in the premises: one sold / stolen
; / eaten is not where he can see it was, so he no longer knows it there.
; Utility 82: a shade over the work shift (80), so the round
; happens on arrival and the counter work resumes after. The per-cycle desire
; (stocktake-round) lives in thinks/shopkeeping.mc.
;
; RE-STOCK: restocking the shelves is the grocer's OWN daily job, done at
; his OWN co-present shop - the deliveries a Victorian shop takes each
; morning. It folds into the SAME stocktake completion (same grocer, same
; shop, same day): after validating the shelves he tops the shopfront back
; up to the daily cap. No world scan of the incorporation register - the
; grocer already bound his own premises via (spatial @self unit) off his
; {@self job.org ?org}->{?org workplace ?wp} presence; the count-then-spawn
; is idempotent (a full shelf is a no-op), so only the day's shortfall (sold
; / stolen / eaten down) is re-seeded. Replaces world-act/grocer_restock.mc.
; ----------------------------------------------------------------------------


; The daily shelf cap - one town-day of provisions (a food prop is a
; person-day, so the shelf carries roughly the parish between restocks). The
; shelf is ONE food pile (Objects.mon `pile`): the count IS the stock, so a
; restock is a single top-up write, not ~200 entity spawns, and a co-present
; shopper sees one {pile count N} belief instead of 200 loaf beliefs.
(define-const k-grocer-shelf-stock 200)

; The weapons shelf cap. Any shop carries a small stock (a firearm + a knife) -
; the ONLY way a weapon reaches a home is BUYING or STEALING one off a shop
; shelf; nothing is pre-seeded into buildings. Firearms count by the FAMILY kind
; (any firearm), spawned as a canonical pistol; knives count/spawn as knife.
(define-const k-shop-weapon-stock 3)

; The stocktake round itself: the goal, at the counter, is the leaf and promotes
; here. The begun-then-ended {@self STOCKTAKE} act-belief IS the round (30 min).
(action {@self STOCKTAKE}:?STOCKTAKE
  (motor body-motor)
  (track-skill-level accountancy)
  (duration (seconds 30 min))
  (effects
    (spatial @self unit): ?shop
    (check ?shop)
    (if ?shop
        (then
          (spatial ?shop rooms /env): ?rooms
          ; He attends to every item he believes is in the shop: what is gone from where he
          ; can see it was, he sees is gone.
          (for-each ?room ?rooms
            (for-each ?item (spatial ?room contents)
              (push-attention ?item)))
          (shop-front ?shop): ?front
          (check ?front)
          ; Re-seed the shopfront to the daily cap (the morning delivery): top
          ; the ONE food pile back up to the cap. Idempotent -
          ; a full shelf writes the same count it already holds.
          (bind ?food-pile @nothing)
          (for-each ?pile-cand (spatial ?front contents pile /env)
            (if (attr-is ?pile-cand content-kind food)
                (then (bind ?food-pile ?pile-cand))))
          (if (unsubstantial ?food-pile)
              (then (create-entity pile ?front): ?food-pile
                    (set-attr ?food-pile content-kind food)))
          (set-attr ?food-pile count k-grocer-shelf-stock)
          ; Restock the weapons + household-chemicals shelf the same way. Poison counts by
          ; the toxin FAMILY, spawns the household staple (white-arsenic) - just another
          ; provision the shop carries.
          (repeat (- k-shop-weapon-stock (count (spatial ?front contents firearm /env)))
            (create-entity pistol (shelf-spot pistol ?front)): ?gun)
          (repeat (- k-shop-weapon-stock (count (spatial ?front contents knife /env)))
            (create-entity knife (shelf-spot knife ?front)): ?blade)
          (repeat (- k-shop-weapon-stock (count (spatial ?front contents toxin /env)))
            (create-entity white-arsenic (shelf-spot white-arsenic ?front)): ?tox)))
    (set-outcome ?STOCKTAKE /succ)))

; Where goods of ?kind are put out in ?front: a free spot on its shop shelves, else the room itself.
(define-func (shelf-spot ?kind ?front)
  (bind ?spot @fail)
  (for-each ?shelves (spatial ?front contents shop-shelves /env)
    (bind ?spot (find-spot ?kind /(on-top-of ?shelves) /env))
    (if (is-spot ?spot) (then (break))))
  (flip (is-spot ?spot) ?spot ?front))

; The room of ?shop it sells in: its front-shop, else the room its customers come into from the street,
; neither its back office nor a hall; @nothing when no such room has a street door.
(define-func (shop-front ?shop)
  (bind ?front (head (spatial ?shop rooms front-shop /env)))
  (for-each ?room (spatial ?shop rooms /env)
    (if (not (or (substantial ?front) (has-flag ?room private-space) (is-a ?room circulation-room)))
      (then
        (for-each ?door (spatial ?room exits /env)
          (if (is-a (spatial ?door beyond ?room /env) exterior-space)
            (then
              (bind ?front ?room)
              (break))))
        (if (substantial ?front) (then (break))))))
  ?front)
