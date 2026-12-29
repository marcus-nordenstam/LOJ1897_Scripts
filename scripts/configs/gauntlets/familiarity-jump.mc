; The familiarity gauntlet (familiarity.mc) under the jump clock: the January window.

(include "familiarity.mc")

(define-list config
  seeds 4242 4243
  start "1700-01-01"
  end "1700-01-31"
  clock jump
  level "Theatres/demo_tech_level_v2.gr-scene"
  startup familiarity-startup)

; Nothing is inhibited: the lodgers live the week as the town does.
(define-list gauntlet validate familiarity-validate deadline 3)
