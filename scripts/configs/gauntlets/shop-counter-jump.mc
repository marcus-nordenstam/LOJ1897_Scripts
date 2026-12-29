; The counter gauntlet (shop-counter.mc) under the jump clock: the January window, several seeds.

(include "shop-counter.mc")

(define-list config
  seeds 4242 4243 4244 4245
  start "1700-01-01"
  end "1700-01-31"
  clock jump
  level "Theatres/demo_tech_level_v2.gr-scene"
  startup shop-counter-startup)

(define-list gauntlet validate shop-counter-validate deadline 4
  inhibit feel-charitable-driver want-worship-driver want-eat-out-pub-driver
          want-eat-out-restaurant-driver want-provisions-driver gamble-urge-driver
          bored-gamble-driver plan-occasion-driver plan-impromptu-supper-driver
          want-attend-guest-driver want-read-mail-driver want-putter-driver idle-go-home-driver
          get-acquainted-driver want-drink-driver want-work)
