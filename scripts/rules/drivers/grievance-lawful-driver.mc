; ----------------------------------------------------------------------------
; The LAWFUL grievance outlets - confessing and reporting. Same shape as the
; unlawful file: one rule per way of spending a held feeling, a role binding
; the grievance as the durable reason, a roll that only starts it, a
; maintain-proposal that withdraws itself when the reason goes; the act, concluding /succ,
; spends the grievance that caused it (spend-grievance), as an unlawful outlet's intent does.
;
; These roll against k-grievance-rate rather than (crime-scale): switching crime
; off must not also switch off the town's lawful answers to a grievance.
;
; The prosocial disposition tilt is the inverse of the aggressive one - the polite
; and compassionate confess and report where the dark and volatile expose and coerce.
; A report also weighs who did the wrong (lawful-answer, funcs/grievance.mc): a man he cares for
; he is slow to report, one above his class he takes to the law sooner.
; ----------------------------------------------------------------------------


; ---- report-crime ----------------------------------------------------------
; Take it to the police. Indignation and want are different motives for the same
; walk to the station, so they are two rules with their own weights.
(driver report-injustice-driver
  (cooldown 1 m try-once)
  (rng-stream deliberation)
  (belief {@self inhibition ?inhibition}
              {@self prosocial-tilt ?prosocial-tilt}
    (role ?target <living-human ?target>
      {@self emotion anger ?target}:?grievance
      -{@self report-crime ?target /succ /(caused-by ?grievance)}
      (belief (initially (or {@self report-crime ?target}
                             (chance (* k-grievance-rate
                                        (* 0.5 (* (grievance-drive ?grievance ?target ?prosocial-tilt)
                                                 (lawful-answer ?target))))))))
      (declare-utility want (* (- 1.0 ?inhibition) 1000.0))
      (effects (maintain-proposal {@self report-crime ?target} /(caused-by ?grievance))))))

(driver report-for-relief-driver
  (cooldown 1 m try-once)
  (rng-stream deliberation)
  (belief ?grievance {@self emotion distress {?target ? ? ? /ever}}:?grievance
              {@self inhibition ?inhibition}
              {@self prosocial-tilt ?prosocial-tilt}
              -{@self report-crime ?target /succ /(caused-by ?grievance)}
    (belief (believed-alive ?target))
    (belief (initially (or {@self report-crime ?target}
                           (chance (* k-grievance-rate
                                      (* 0.3 (* (grievance-drive ?grievance ?target ?prosocial-tilt)
                                               (lawful-answer ?target))))))))
    (declare-utility want (* (- 1.0 ?inhibition) 1000.0))
    (effects (maintain-proposal {@self report-crime ?target} /(caused-by ?grievance)))))

; ---- confess-letter --------------------------------------------------------
; Put it in writing. The letter confesses a liaison, so only a feeling over a liaison proposes it.
; Confessing because the secret is about to break and confessing because you cannot carry it are
; different acts - one is calculated (fear of the one who could tell, held over the liaison), one is
; remorse (guilt over it).
(driver confess-at-risk-driver
  (cooldown 1 m try-once)
  (rng-stream deliberation)
  (belief {@self inhibition ?inhibition}
              {@self prosocial-tilt ?prosocial-tilt}
    (role ?target <living-human ?target>
      {@self emotion fear ?target}:?grievance
      -{@self confess-letter ?target /succ /(caused-by ?grievance)}
      (belief (substantial (caused-by ?grievance {@self lover|HAVE-SEX-WITH ? /ever})))
      (belief (initially (or {@self confess-letter ?target}
                             (chance (* k-grievance-rate
                                        (* 0.2 (grievance-drive ?grievance ?target ?prosocial-tilt)))))))
      (declare-utility want (* (- 1.0 ?inhibition) 1000.0))
      (effects (maintain-proposal {@self confess-letter ?target} /(caused-by ?grievance))))))

(driver confess-remorse-driver
  (cooldown 1 m try-once)
  (rng-stream deliberation)
  (belief ?grievance {@self emotion guilt {@self lover|HAVE-SEX-WITH ?target /ever}}:?grievance
              {@self inhibition ?inhibition}
              {@self prosocial-tilt ?prosocial-tilt}
              -{@self confess-letter ?target /succ /(caused-by ?grievance)}
    (belief (believed-alive ?target))
    (belief (initially (or {@self confess-letter ?target}
                           (chance (* k-grievance-rate
                                      (* 0.5 (grievance-drive ?grievance ?target ?prosocial-tilt)))))))
    (declare-utility want (* (- 1.0 ?inhibition) 1000.0))
    (effects (maintain-proposal {@self confess-letter ?target} /(caused-by ?grievance)))))
