; ----------------------------------------------------------------------------
; configure-engine (define-func /configure) - the tables the engine runs on, handed in by name: what
; appraisal weighs and bands a feeling by, the parts of the day, and what the light and the weather
; leave of a look. The engine calls it once as the corpus loads, before any other func or rule
; compiles, so a rule naming a stance dim is checked against the dims it gives.
; ----------------------------------------------------------------------------
(define-func /configure configure-engine ()
  (configure-appraisal signal_dim signal_verbs salience_tuning identity_driver stance_stiffness)
  (configure-day-parts day_parts)
  (configure-sight daylight light_sight weather_sight))
