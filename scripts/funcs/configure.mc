; ----------------------------------------------------------------------------
; configure-engine (define-func /configure) - the tables the engine runs on, handed in by name: what
; appraisal weighs and bands a feeling by, the weekdays and months in calendar order, the parts of
; the day, how likely each shape of a person is, and what the light and the weather leave of a look. The engine reads the lists and tables
; named here and calls it once as the corpus loads, before any other table, func or rule is read, so
; a rule naming a stance dim is checked against the dims it gives and a (weekly ..) reads its days.
; ----------------------------------------------------------------------------
(define-func /configure configure-engine ()
  (configure-appraisal signal-dim signal-verbs salience-tuning identity-driver stance-stiffness)
  (configure-calendar weekdays months)
  (configure-day-parts day-parts)
  (configure-feeling-bands feeling-bands)
  (configure-person-odds person-odds-source person-odds-groups face-odds figure-odds-female figure-odds-male)
  (configure-sight daylight light-sight weather-sight))
