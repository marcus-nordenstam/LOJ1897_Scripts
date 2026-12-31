; The giving gauntlet (giving.mc) under the real clock: a day, presented round the man who is thanked.

(include "giving.mc")

(define-list gauntlet
  setup giving
  seeds 4242
  start "1700-01-19-06"
  end "1700-01-19-22"
  clock real
  fps 10
  validate giving-validate
  deadline 4)
