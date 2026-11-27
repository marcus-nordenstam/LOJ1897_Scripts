; The weather gauntlet (weather.mc) under the real clock, by day: the lodger is presented, so the bubble
; holds the household and the walker before its door, and the two lodgers make their smalltalk.

(include "weather.mc")

(define-list config
  seeds 4242
  start 1700-01-19-10
  end 1700-01-19-11
  clock real
  fps 10
  presented lodger
  level "Theatres/demo_tech_level_v2.grs"
  startup weather-startup)

; Everything that would take the cast elsewhere, or open a talk beside the one judged, is inhibited:
; the walker stays in the street, the lodgers at home.
(define-list gauntlet validate weather-real-validate deadline 5
  inhibit want-drink-driver feel-charitable-driver want-worship-driver want-eat-out-pub-driver
          want-eat-out-restaurant-driver want-provisions-driver gamble-urge-driver
          bored-gamble-driver plan-occasion-driver plan-impromptu-supper-driver
          want-attend-guest-driver want-read-mail-driver want-putter-driver get-acquainted-driver
          introduce-driver idle-go-home-driver want-work)
