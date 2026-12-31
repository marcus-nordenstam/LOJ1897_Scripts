; The doorway gauntlet (doorway.mc) under the jump clock: the January window, a week, on four seeds.

(include "doorway.mc")

(define-list gauntlet
  setup doorway
  seeds 4242 4243 4244 4245
  end "1700-02-28"
  clock jump
  validate doorway-validate
  deadline 3)
