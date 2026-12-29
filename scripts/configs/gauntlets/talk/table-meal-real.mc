; The table-meal gauntlet (table-meal.mc) under the real clock: the breakfast hour and after, frame by
; frame at a locked dt, presented round the wedding guest who wonders.

(include "table-meal.mc")

(define-list config
  seeds 4242
  start "1700-01-19-06"
  end "1700-01-19-09"
  clock real
  fps 10
  presented guest
  level "Theatres/demo_tech_level_v2.gr-scene"
  startup table-meal-startup)

(define-list gauntlet validate table-meal-validate deadline 5
  inhibit feel-charitable-driver want-worship-driver want-eat-out-restaurant-driver want-provisions-driver
          gamble-urge-driver bored-gamble-driver plan-occasion-driver plan-impromptu-supper-driver
          want-read-mail-driver want-putter-driver idle-go-home-driver get-acquainted-driver
          want-drink-driver want-work)
