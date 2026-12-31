; The shift gauntlet (shift.mc) under the real clock: one morning, presented round the customer.

(include "shift.mc")

(define-list gauntlet
  setup shift
  seeds 4242
  start "1700-01-19-06"
  end "1700-01-19-12"
  clock real
  fps 10
  validate shift-validate
  deadline 6)
