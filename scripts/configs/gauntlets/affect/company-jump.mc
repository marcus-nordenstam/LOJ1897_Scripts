; The company gauntlet (company.mc) under the jump clock: from the January window to the July window,
; past k-friend-contact-days.

(include "company.mc")

(define-list config
  seeds 4242 4243 4244
  start 1700-01-01
  end 1700-07-31
  clock jump
  level "Theatres/demo_tech_level_v2.grs"
  startup company-startup)

; What sends the cast to the pubs is inhibited: there a man walks from one short talk to the next with
; strangers he asks and friends who join them (audit-talks-with-one-man-an-hour), which is the pub's,
; not what is judged here. A WORKAROUND until the talk and hail redesign: the hail owed back to a man
; whose hail was turned down is inhibited too, since it is hailed again and again and never answered
; (audit-no-ping-pong).
(define-list gauntlet validate company-validate deadline 6
  inhibit hail-obligation-driver want-drink-driver want-eat-out-pub-driver gamble-urge-driver
          bored-gamble-driver)
