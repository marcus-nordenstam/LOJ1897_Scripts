; The household gauntlet (household.mc) under the jump clock: the January window, a week, on two
; seeds.

(include "household.mc")

(define-list config
  seeds 4242 4243
  start "1700-01-01"
  end "1700-02-28"
  clock jump
  level "Theatres/demo_tech_level_v2.gr-scene"
  startup household-startup)

(define-list gauntlet validate household-validate deadline 5)
