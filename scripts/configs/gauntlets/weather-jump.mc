; The weather gauntlet (weather.mc) under the jump clock, the January window: nobody is presented, so
; nobody makes smalltalk (it is presented only, smalltalk-unease-driver), and the walker sees the fog
; by the unpresented look.

(include "weather.mc")

(define-list config
  seeds 4242 4243
  start "1700-01-01"
  end "1700-01-31"
  clock jump
  level "Theatres/demo_tech_level_v2.gr-scene"
  startup weather-startup)

; As weather-real.mc: the walker stays in the street, the lodgers at home.
(define-list gauntlet validate weather-validate deadline 5
  inhibit want-drink-driver feel-charitable-driver want-worship-driver want-eat-out-pub-driver
          want-eat-out-restaurant-driver want-provisions-driver gamble-urge-driver
          bored-gamble-driver plan-occasion-driver plan-impromptu-supper-driver
          want-attend-guest-driver want-read-mail-driver want-putter-driver get-acquainted-driver
          idle-go-home-driver want-work)
