; The table-meal gauntlet (table-meal.mc) under the jump clock: unpresented, the walks are relocations.

(include "table-meal.mc")

(define-list gauntlet
  setup table-meal
  seeds 4242 4243
  end "1700-02-28"
  clock jump
  validate table-meal-validate
  deadline 5)
