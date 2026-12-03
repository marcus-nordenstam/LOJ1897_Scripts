; The terms gauntlet (terms.mc) under the jump clock: the January window, a week, on two seeds.

(include "terms.mc")

(define-list config
  seeds 4242 4243
  start 1700-01-01
  end 1700-02-28
  clock jump
  level "Theatres/demo_tech_level_v2.grs"
  startup terms-startup)

(define-list gauntlet validate terms-validate deadline 3
  inhibit feel-charitable-driver want-worship-driver want-eat-out-pub-driver
          want-eat-out-restaurant-driver want-provisions-driver gamble-urge-driver
          bored-gamble-driver plan-occasion-driver plan-impromptu-supper-driver
          want-attend-guest-driver want-read-mail-driver want-putter-driver idle-go-home-driver get-acquainted-driver want-work
          bribe-to-bury)
