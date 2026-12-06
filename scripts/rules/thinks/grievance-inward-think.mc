; ----------------------------------------------------------------------------
; The INWARD grievance outlets - the two responses that are not acts against the
; grievance's focus, so they are not proposals: they resolve where they fire.
; strive: benign envy. Getting better at the contested domain is not a bespoke act -
;   competence accrues from performing that domain's real acts - so the response just
;   eases the envy.
; ----------------------------------------------------------------------------

(think strive-rivalry
  (cooldown 1 m try-once)
  (rng-stream deliberation)
  (belief ?grievance {@self emotion [k envy] ?target}:?grievance
    (when (latch-eval (chance (* k-grievance-rate
                                 (* 0.6 (grievance-drive ?grievance ?target 1.0))))))
    (effects (move-feeling ?grievance k-spent-feeling-factor))))
