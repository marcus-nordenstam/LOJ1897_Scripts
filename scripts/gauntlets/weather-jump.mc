; The weather gauntlet (weather.mc) under the jump clock, the January window: nobody is presented, so
; nobody makes smalltalk (it is presented only, smalltalk-unease-driver), and the walker sees the fog
; by the unpresented look.

(include "weather.mc")

(define-list gauntlet
  setup weather
  seeds 4242 4243
  end "1700-01-31"
  clock jump
  validate weather-validate
  deadline 5)
