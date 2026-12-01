; ----------------------------------------------------------------------------
; crime_penalties - what the law brings on a man known to have done a crime, in the utility plan's
; value units (funcs/act-utility.mc): the rope, transportation, the stocks, a fine. Read by
; exposure-cost (funcs/secrets.mc), what it costs him that a listener knows a secret of his crime.
;
;   crime     - the crime's act label, one carrying the reportable_crime facet.
;   penalty   - what it brings on him done.
;   attempted - what it brings on him tried and failed.
; ----------------------------------------------------------------------------

(define-table crime_penalties
  (fields crime penalty attempted)
  (record kill          1000.0 600.0)
  (record strangle      1000.0 600.0)
  (record shoot         1000.0 600.0)
  (record hire-assassin 1000.0 600.0)
  (record coerce         250.0 150.0)
  (record steal          200.0 100.0)
  (record bribe          150.0  80.0))
