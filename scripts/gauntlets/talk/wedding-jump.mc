; The wedding gauntlet (wedding.mc) under the jump clock: unpresented, the walk over is a relocation.

(include "wedding.mc")

(define-list gauntlet
  setup wedding
  seeds 4242 4243 4244 4245
  end "1700-02-28"
  clock jump
  validate wedding-validate
  deadline 4)
