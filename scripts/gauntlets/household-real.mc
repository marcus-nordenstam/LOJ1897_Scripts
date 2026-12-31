; The household gauntlet (household.mc) under the real clock: a morning, presented on the mother,
; judged on all but the wedding, which falls on a later day.

(include "household.mc")

(define-list gauntlet
  setup household
  seeds 4242
  start "1700-01-19-06"
  end "1700-01-19-12"
  clock real
  fps 10
  validate household-real-validate
  deadline 5)
