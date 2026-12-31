; The handling gauntlet (handling.mc) under the jump clock: the January window, a week, on four seeds.

(include "handling.mc")

(define-list gauntlet
  setup handling
  seeds 4242 4243 4244 4245
  end "1700-02-28"
  clock jump
  validate handling-validate
  deadline 3)
