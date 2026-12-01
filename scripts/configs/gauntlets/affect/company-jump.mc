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

; The hail owed back to a man whose hail was turned down is inhibited: owed to a stranger met in a pub,
; it is hailed again and again and never answered (audit-no-ping-pong), a defect of the hail
; obligation that is not what is judged here.
(define-list gauntlet validate company-validate deadline 10
  inhibit hail-obligation-driver)
