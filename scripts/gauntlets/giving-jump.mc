; The giving gauntlet (giving.mc) under the jump clock: the January window, a week, on four seeds.

(include "giving.mc")

(define-list gauntlet
  setup giving
  seeds 4242 4243 4244 4245
  end "1700-02-28"
  clock jump
  validate giving-validate
  deadline 3)
