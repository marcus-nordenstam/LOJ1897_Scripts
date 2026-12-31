; shop-buy - a man who means to have a knife buys one: he pays into the till of the shop he stands in and
; leaves the counter with the goods in his hand. The shop is shop.mc's.

(include "shop.mc")

(define-const k-shop-purse-coins 200)

(define-func shop-buy-startup ()
  (shop-startup)
  (customer-wants (setup-cast customer) knife))

; ?customer carries coins enough, and means to have goods of ?kind.
(define-func customer-wants (?customer ?kind)
  (pile-add (attr ?customer carrying-cash-pile) k-shop-purse-coins)
  (enter-mind ?customer)
  (begin-intent {@self intent {@self acquire ?kind}})
  (exit-mind))

; The coins in the till of ?shop.
(define-func shop-takings (?shop)
  (bind ?coins 0)
  (for-each ?pile (spatial (shop-front ?shop) contents pile /env)
    (if (attr-is ?pile content-kind coin)
        (then (bind ?coins (+ ?coins (attr ?pile count))))))
  ?coins)

(define-func shop-buy-validate ()
  (setup-cast shop): ?shop
  (setup-cast customer): ?customer
  (expect (> (acts ?customer buy succ) 0) "customer: never bought the knife")
  (expect (> (shop-takings ?shop) 0) "till: not a coin in it"))

(define-setup shop-buy
  level "Theatres/demo_tech_level_v2.gr-scene"
  start "1700-01-01"
  inhibit errands idle-go-home-driver get-acquainted-driver want-drink-driver want-work
  make shop-buy-startup)
