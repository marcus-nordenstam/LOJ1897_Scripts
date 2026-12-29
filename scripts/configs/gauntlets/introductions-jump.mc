; The introductions gauntlet (introductions.mc) under the jump clock: the January window, a week,
; on four seeds.

(include "introductions.mc")

(define-list config
  seeds 4242 4243 4244 4245
  start "1700-01-01"
  end "1700-02-28"
  clock jump
  level "Theatres/demo_tech_level_v2.gr-scene"
  startup introductions-startup)

; The three stay home for the birth and the introductions: the errands that would take the father or
; the elder out at the hour the mother introduces the newborn are inhibited.
(define-list gauntlet validate introductions-validate deadline 3
  inhibit want-putter-driver want-work want-read-mail-driver want-drink-driver relapse-driver)
