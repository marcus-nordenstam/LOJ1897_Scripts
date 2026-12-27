; ----------------------------------------------------------------------------
; prestige (classifier). Public standing as the 0..1 {@self prestige} float the
; class-situation and social-trajectory role-gates read: the job-rank curve
; (prestige-by-rank below, headship at the top) plus a bump for a proficient or
; virtuoso skill-level in a
; publicly-esteemed domain (performance art / academic field / martial).
;
; A value dim, not a band: prestige is a magnitude its consumers weight, so it is
; a plain float self-belief (@excl - a re-assert replaces), not a mint-band.
; Monthly cooldown: job level and skill bands drift continuously.
; ----------------------------------------------------------------------------

; job rank -> the prestige dimension it confers (0..1). rank is the level-rank
; rung (0 trainee .. 4 senior), 5 for headship of a non-household org, and -1
; for an NPC holding no job at all (the unemployed floor).
(define-table prestige-by-rank
  (fields rank prestige)
  (record -1 0.15)
  (record  0 0.20)
  (record  1 0.20)
  (record  2 0.30)
  (record  3 0.45)
  (record  4 0.65)
  (record  5 0.90))

(think classify-prestige
  (cooldown 1 m try-once)
  (rng-stream behaviour)

  (belief {@self class-situation ?}

    (effects
      ; Economic rank: headship of a non-household org is the top band and trumps any
      ; level rung; a job with no level rung reads the entry band; the jobless read -1.
      (any /most-substantial {@self job ?job=@nothing})
      (any /most-substantial {?job level ?level=@nothing})
      (bind ?rank (cond
                    (case (unsubstantial ?job) -1)
                    (case (is-a ?job head-of-non-household-org) 5)
                    (case (table-match level-rank level ?level rank ?rung) ?rung)
                    (else 0)))
      (begin-belief {@self prestige
        (clamp (+ (flip (table-match prestige-by-rank rank ?rank prestige ?curve) ?curve 0.15)
                  (* 0.15
                     (min (+ (prob {@self skill-level performance-art proficient|virtuoso})
                             (prob {@self skill-level academic-field  proficient|virtuoso})
                             (prob {@self skill-level martial         proficient|virtuoso}))
                          1.0)))
               0.0 1.0)}))))
