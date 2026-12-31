; The wedding gauntlet (wedding.mc) under the real clock: a morning, frame by frame at a locked dt,
; presented round the caller.

(include "wedding.mc")

(define-list gauntlet
  setup wedding
  seeds 4242
  start "1700-01-19-06"
  end "1700-01-19-12"
  clock real
  fps 10
  validate wedding-validate
  deadline 4)
