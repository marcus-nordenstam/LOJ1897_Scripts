; The talk-invariants gauntlet (talk-invariants.mc) under the real clock: a morning, frame by frame at a
; locked dt, presented round cross-a: the crossing pair talk presented, the other households do not.

(include "talk-invariants.mc")

(define-list gauntlet
  setup inv
  seeds 4242
  start "1700-01-19-06"
  end "1700-01-19-12"
  clock real
  fps 10
  validate inv-validate
  deadline 3)
