; The places gauntlet (places.mc) under the jump clock: unpresented, a man talks from where he stands.

(include "places.mc")

(define-list config
  seeds 4242 4243 4244 4245
  start 1700-01-01
  end 1700-02-28
  clock jump
  level "Theatres/demo_tech_level_v2.grs"
  startup places-startup)

(define-list gauntlet validate places-validate deadline 4
  inhibit feel-charitable-driver want-worship-driver want-eat-out-pub-driver
          want-eat-out-restaurant-driver want-provisions-driver gamble-urge-driver
          bored-gamble-driver plan-occasion-driver plan-impromptu-supper-driver
          want-attend-guest-driver want-read-mail-driver want-putter-driver idle-go-home-driver
          get-acquainted-driver introduce-driver want-drink-driver want-work)
