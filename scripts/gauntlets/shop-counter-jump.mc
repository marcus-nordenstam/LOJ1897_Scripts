; The counter gauntlet (shop-counter.mc) under the jump clock: the January window, several seeds.

(include "shop-counter.mc")

(define-list gauntlet
  setup shop-counter
  seeds 4242 4243 4244 4245
  end "1700-01-31"
  clock jump
  validate shop-counter-validate
  deadline 4)
