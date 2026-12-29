; The household gauntlet (household.mc) under the real clock: a morning, presented on the mother,
; judged on all but the wedding, which falls on a later day.

(include "household.mc")

(define-list config
  seeds 4242
  start "1700-01-19-06"
  end "1700-01-19-12"
  clock real
  fps 10
  presented mother
  level "Theatres/demo_tech_level_v2.gr-scene"
  startup household-startup)

(define-list gauntlet validate household-real-validate deadline 5)
