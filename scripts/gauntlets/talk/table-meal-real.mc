; The table-meal gauntlet (table-meal.mc) under the real clock: the breakfast hour and after, frame by
; frame at a locked dt, presented round the wedding guest who wonders.

(include "table-meal.mc")

(define-list gauntlet
  setup table-meal
  seeds 4242
  start "1700-01-19-06"
  end "1700-01-19-09"
  clock real
  fps 10
  validate table-meal-validate
  deadline 5)
