; The shift gauntlet (shift.mc) under the real clock: one morning, presented round the customer.

(include "shift.mc")

(define-list config
  seeds 4242
  start "1700-01-19-06"
  end "1700-01-19-12"
  clock real
  fps 10
  presented customer
  level "Theatres/demo_tech_level_v2.gr-scene"
  startup shift-startup)

; Every errand but drinking, working and getting to know a man is inhibited, so what is judged is the
; shift: the talk within it beside the work and the drink.
(define-list gauntlet validate shift-validate deadline 6
  inhibit feel-charitable-driver want-worship-driver want-eat-out-pub-driver
          want-eat-out-restaurant-driver want-provisions-driver gamble-urge-driver
          bored-gamble-driver plan-occasion-driver plan-impromptu-supper-driver
          want-attend-guest-driver want-read-mail-driver want-putter-driver idle-go-home-driver want-work)
