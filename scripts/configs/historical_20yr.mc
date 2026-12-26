; 20-year test config (1700..1719) for 4.13 phase validation where rarer
; methods (poison) appear - the 5-year slice has none.

(define-list config
  seeds 4242
  start "1700-01-01"
  end "1719-12-31"
  clock jump
  level "Theatres/demo_tech_level_v2.grs"
  inhibit want-convey-driver convey-corpse
  startup town-startup)
