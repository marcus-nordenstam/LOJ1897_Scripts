; The introductions gauntlet (introductions.mc) under the jump clock: the January window, a week,
; on four seeds.

(include "introductions.mc")

(define-list gauntlet
  setup introductions
  seeds 4242 4243 4244 4245
  end "1700-02-28"
  clock jump
  validate introductions-validate
  deadline 3)
