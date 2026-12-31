; The company gauntlet (company.mc) under the jump clock: from the January window to the July window.

(include "company.mc")

(define-list gauntlet
  setup company
  seeds 4242 4243 4244
  end "1700-07-31"
  clock jump
  validate company-validate
  deadline 10)
