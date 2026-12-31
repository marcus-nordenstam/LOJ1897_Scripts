; The weather gauntlet (weather.mc) under the real clock, by day: the lodger is presented, so the bubble
; holds the household and the walker before its door, and the two lodgers make their smalltalk.

(include "weather.mc")

(define-list gauntlet
  setup weather
  seeds 4242
  start "1700-01-19-10"
  end "1700-01-19-11"
  clock real
  fps 10
  validate weather-real-validate
  deadline 5)
