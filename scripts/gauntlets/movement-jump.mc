; The movement gauntlet (movement.mc) under the jump clock: the January and April windows, a
; week each, on four seeds - one child process a seed.

(include "movement.mc")

(define-list gauntlet
  setup movement
  seeds 4242 4243 4244 4245
  end "1700-06-30"
  clock jump
  validate movement-validate
  deadline 3)
