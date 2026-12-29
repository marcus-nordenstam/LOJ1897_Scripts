; The locked-out gauntlet (locked-out.mc) under the jump clock: the January window, a week, on four seeds.

(include "locked-out.mc")

(define-list config
  seeds 4242 4243 4244 4245
  start "1700-01-01"
  end "1700-02-28"
  clock jump
  level "Theatres/demo_tech_level_v2.gr-scene"
  startup locked-out-startup)

(define-list gauntlet validate locked-out-validate deadline 5
  inhibit feel-charitable-driver want-worship-driver want-eat-out-pub-driver
          want-eat-out-restaurant-driver want-provisions-driver gamble-urge-driver
          bored-gamble-driver plan-occasion-driver plan-impromptu-supper-driver want-drink-driver
          want-attend-guest-driver want-read-mail-driver want-putter-driver idle-go-home-driver want-work)
