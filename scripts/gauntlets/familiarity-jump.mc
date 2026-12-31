; The familiarity gauntlet (familiarity.mc) under the jump clock: the January window.

(include "familiarity.mc")

(define-list gauntlet
  setup familiarity
  seeds 4242 4243
  end "1700-01-31"
  clock jump
  validate familiarity-validate
  deadline 3)
