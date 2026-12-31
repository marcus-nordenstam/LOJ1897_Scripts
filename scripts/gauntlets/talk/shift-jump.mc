; The shift gauntlet (shift.mc) under the jump clock: the January window, several seeds.

(include "shift.mc")

(define-list gauntlet
  setup shift
  seeds 4242 4243 4244 4245
  end "1700-01-31"
  clock jump
  validate shift-validate
  deadline 4)
