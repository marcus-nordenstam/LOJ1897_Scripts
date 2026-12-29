; The introductions gauntlet (introductions.mc) under the real clock: a morning, frame by frame at a
; locked dt, presented round the mother.

(include "introductions.mc")

(define-list config
  seeds 4242
  start "1700-01-19-06"
  end "1700-01-19-12"
  clock real
  fps 10
  presented mother
  level "Theatres/demo_tech_level_v2.gr-scene"
  startup introductions-startup)

; The three stay home for the birth and the introductions: the errands that would take the father or
; the elder out at the hour the mother introduces the newborn are inhibited.
(define-list gauntlet validate introductions-validate deadline 3
  inhibit want-putter-driver want-work want-read-mail-driver want-drink-driver relapse-driver)
