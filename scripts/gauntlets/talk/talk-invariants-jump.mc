; The talk-invariants gauntlet (talk-invariants.mc) under the jump clock: the January window, a week,
; on four seeds.

(include "talk-invariants.mc")

(define-list gauntlet
  setup inv
  seeds 4242 4243 4244 4245
  end "1700-02-28"
  clock jump
  validate inv-validate
  deadline 3)
