; The places gauntlet (places.mc) under the jump clock: unpresented, a man talks from where he stands.

(include "places.mc")

(define-list gauntlet
  setup places
  seeds 4242 4243 4244 4245
  end "1700-02-28"
  clock jump
  validate places-validate
  deadline 4)
