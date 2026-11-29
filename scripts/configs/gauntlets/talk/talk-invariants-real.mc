; The talk-invariants gauntlet (talk-invariants.mc) under the real clock: a morning, frame by frame at a
; locked dt, presented round cross-a: the crossing pair talk presented, the other households do not.

(include "talk-invariants.mc")

(define-list config
  seeds 4242
  start 1700-01-19-06
  end 1700-01-19-12
  clock real
  fps 10
  presented cross-a
  level "Theatres/demo_tech_level_v2.grs"
  startup inv-startup)

; Everything that would take the cast out of the house or busy them elsewhere, the introductions and
; getting acquainted that would open talks beside the ones judged, and the wedding each engagement
; would set planning, are inhibited: what is judged is how the talks are entered and kept.
(define-list gauntlet validate inv-validate deadline 3
  inhibit household-table-driver want-drink-driver feel-charitable-driver want-worship-driver want-eat-out-pub-driver
          want-eat-out-restaurant-driver want-provisions-driver gamble-urge-driver
          bored-gamble-driver plan-occasion-driver plan-impromptu-supper-driver
          want-attend-guest-driver want-read-mail-driver want-putter-driver get-acquainted-driver
          introduce-driver honour-betrothal decide-wed-for-love borrowing-driver
          want-work)
