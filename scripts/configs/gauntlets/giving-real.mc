; The giving gauntlet (giving.mc) under the real clock: a day, presented round the man who is thanked.

(include "giving.mc")

(define-list config
  seeds 4242
  start "1700-01-19-06"
  end "1700-01-19-22"
  clock real
  fps 10
  presented thanker
  level "Theatres/demo_tech_level_v2.gr-scene"
  startup giving-startup)

(define-list gauntlet validate giving-validate deadline 4
  inhibit feel-charitable-driver want-worship-driver want-eat-out-pub-driver
          want-eat-out-restaurant-driver want-provisions-driver gamble-urge-driver
          bored-gamble-driver plan-occasion-driver plan-impromptu-supper-driver
          want-attend-guest-driver want-read-mail-driver want-putter-driver idle-go-home-driver get-acquainted-driver want-work)
