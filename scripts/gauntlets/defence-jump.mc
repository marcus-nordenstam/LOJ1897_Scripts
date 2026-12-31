; The defence gauntlet (defence.mc) under the jump clock: the January window, a week, on four seeds.
; The attacker is sober by the window, rolling 0.3 of the crime scale, so a scale of 4 makes his assault sure.

(include "defence.mc")

(define-list gauntlet
  setup defence
  seeds 4242 4243 4244 4245
  end "1700-02-28"
  clock jump
  crime-scale 4
  validate defence-validate
  deadline 3)
