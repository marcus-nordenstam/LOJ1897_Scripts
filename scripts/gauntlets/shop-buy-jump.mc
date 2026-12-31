; The purchase gauntlet (shop-buy.mc) under the jump clock: the January window, several seeds.

(include "shop-buy.mc")

(define-list gauntlet
  setup shop-buy
  seeds 4242 4243 4244 4245
  end "1700-01-31"
  clock jump
  validate shop-buy-validate
  deadline 4)
