; The defence gauntlet (defence.mc) under the jump clock: the January window, a week, on four seeds.
; The attacker is sober by the window, rolling 0.3 of the crime scale, so a scale of 4 makes his assault sure.

(include "defence.mc")

(define-list config
  seeds 4242 4243 4244 4245
  start "1700-01-01"
  end "1700-02-28"
  clock jump
  level "Theatres/demo_tech_level_v2.gr-scene"
  startup defence-startup
  crime-scale 4)

(define-list gauntlet validate defence-validate deadline 3
  inhibit want-drink-driver idle-go-home-driver want-read-mail-driver sleep-driver
          want-putter-driver feel-charitable-driver want-worship-driver want-attend-guest-driver
          want-work flee-foe-driver plan-occasion-driver stock-larder get-acquainted-driver)
