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

; Nothing is inhibited: the four pairs live their six months as the town does, the pubs, the church and
; the job board included.
(define-list gauntlet validate company-validate deadline 10)
