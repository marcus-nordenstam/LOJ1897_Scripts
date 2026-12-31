; The locked-out gauntlet (locked-out.mc) under the jump clock: the January window, a week, on four seeds.

(include "locked-out.mc")

(define-list gauntlet
  setup locked-out
  seeds 4242 4243 4244 4245
  end "1700-02-28"
  clock jump
  validate locked-out-validate
  deadline 5)
