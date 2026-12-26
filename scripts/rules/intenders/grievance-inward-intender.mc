; ----------------------------------------------------------------------------
; The INWARD grievance outlets - the two responses that are not acts against the
; grievance's focus, so they are not proposals: they resolve where they fire.
;
; suicide: an INTENT, decided on the grievance past the despair + withdrawal gate
;   (despairing), so it can be confided and known; pursue-DIE (drivers/die-driver.mc)
;   carries it out. Disgrace and grief are different roads to it, so they are two
;   intenders with their own weights - and the grief road's focus is the person who was
;   lost, who is typically dead, so it must not filter on a living target.
; strive: benign envy. Getting better at the contested domain is not a bespoke act -
;   competence accrues from performing that domain's real acts - so the response just
;   bleeds the rivalry off.
;
; No disposition tilt steers either: they are what is left when the outward outlets
; do not fit, and the despair gate is what decides the suicide, not a trait product.
; ----------------------------------------------------------------------------


(intender suicide-disgrace
  (answer half-hourly)
  (cooldown 1 m try-once)
  (rng-stream deliberation)
  (belief ?grievance {@self emotion humiliation ?target}:?grievance
    (when (and (latch-eval (chance (* k-grievance-rate
                                      (* 0.01 (grievance-drive ?grievance ?target 1.0)))))
               (despairing @self)))
    (declare-utility survival)
    (effects (maintain-intent {@self intent {@self DIE suicide}} /(caused-by ?grievance)))))

(intender suicide-grief
  (answer half-hourly)
  (cooldown 1 m try-once)
  (rng-stream deliberation)
  (belief ?grievance {@self emotion grief ?target}:?grievance
    (when (and (latch-eval (chance (* k-grievance-rate
                                      (* 0.03 (grievance-drive ?grievance ?target 1.0)))))
               (despairing @self)))
    (declare-utility survival)
    (effects (maintain-intent {@self intent {@self DIE suicide}} /(caused-by ?grievance)))))

; Suicide despair gate: the act fires only when despair (= stress x (1 - contentment))
; and withdrawal both clear these floors; the witnessed ideation is minted regardless.
(define-const k-suicide-despair-min 0.40)

(define-const k-suicide-withdrawal-min 0.55)

; (despairing ?who) - ?who is past the despair + withdrawal gate a suicide is decided on:
; stress unrelieved by contentment, and withdrawn from others.
(define-func despairing (?who)
  (any /most-substantial {?who stress ?stress=0.0})
  (any /most-substantial {?who contentment ?contentment=0.5})
  (any /most-substantial {?who withdrawal ?withdrawal=0.0})
  (and (>= (* ?stress (- 1.0 ?contentment)) k-suicide-despair-min)
       (>= ?withdrawal k-suicide-withdrawal-min)))
