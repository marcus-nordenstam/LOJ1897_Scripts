; Temporary SHORT config for 4.13 fork-B validation cycles (5 years).
; Not canonical - delete when validation is done.
(define-list config
  seeds 4242
  start "1700-01-01"
  end "1704-12-31"
  clock jump
  level "Theatres/demo_tech_level_v2.grs"
  inhibit want-convey-driver convey-corpse
  startup town-startup)
