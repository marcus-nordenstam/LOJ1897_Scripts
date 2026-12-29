; The aimed gauntlet (aimed.mc) under the real clock, a day: the first home presented round its
; suitor, the second out of the bubble.

(include "aimed.mc")

(define-list config
  seeds 4242
  start "1700-01-19-06"
  end "1700-01-19-22"
  clock real
  fps 10
  presented suitor
  level "Theatres/demo_tech_level_v2.gr-scene"
  startup aimed-startup)

; Everything that would take the cast out of the house, busy them elsewhere or open a talk beside the
; courtship is inhibited: what is judged is the flirt and who sees it.
(define-list gauntlet validate aimed-validate deadline 3
  inhibit want-drink-driver feel-charitable-driver want-worship-driver want-eat-out-pub-driver
          want-eat-out-restaurant-driver want-provisions-driver gamble-urge-driver
          bored-gamble-driver plan-occasion-driver plan-impromptu-supper-driver
          want-attend-guest-driver want-read-mail-driver want-putter-driver get-acquainted-driver
          borrowing-driver)
