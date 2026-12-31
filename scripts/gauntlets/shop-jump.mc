; The shop gauntlet (shop.mc) under the jump clock: the January window, several seeds.

(include "shop.mc")

(define-list gauntlet
  setup shop
  seeds 4242 4243 4244 4245
  end "1700-01-31"
  clock jump
  validate shop-validate
  deadline 4)
