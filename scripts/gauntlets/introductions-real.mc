; The introductions gauntlet (introductions.mc) under the real clock: a morning, frame by frame at a
; locked dt, presented round the mother.

(include "introductions.mc")

(define-list gauntlet
  setup introductions
  seeds 4242
  start "1700-01-19-06"
  end "1700-01-19-12"
  clock real
  fps 10
  validate introductions-validate
  deadline 3)
