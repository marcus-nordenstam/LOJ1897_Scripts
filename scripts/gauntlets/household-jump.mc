; The household gauntlet (household.mc) under the jump clock: the January window, a week, on two
; seeds.

(include "household.mc")

(define-list gauntlet
  setup household
  seeds 4242 4243
  end "1700-02-28"
  clock jump
  validate household-validate
  deadline 5)
