; ----------------------------------------------------------------------------
; The UNLAWFUL grievance outlets - one rule per way of spending a held feeling
; {@self emotion <kind> <focus>} on a crime against its focus.
;
; Each rule is an INTENDER: a role binds the grievance itself (the durable REASON, read never
; re-minted), a latched (chance ...) tip resolves on the crime, and the intent it mints - caused
; by the grievance - stands while the grievance does. pursue-<act> (drivers/grievance-crime-driver.mc)
; carries it out, and the act concluding /succ ends the intent, which RELEASES the grievance:
; acting on a grievance is what spends it.
;
; Release is gradual (each spent intent steps the feeling down, spend-grievance) rather than
; one-shot: a feeling stepped below the felt floor ends and the role stops binding.
;
; The preconditions each outlet needs are ROLE FILTERS / gate conjuncts here, not
; multiply-by-zero factors in a scorer: an other-directed aggression never aims at
; @self, and an expose needs discreditable material about its focus to expose.
;
; An answer aimed at the man who did the wrong - exposing, humiliating, coercing him - weighs who
; he is (own-answer, funcs/grievance.mc): a man @self cares for, dreads or stands below he is
; slow to go at himself.
;
; Everything unlawful multiplies by (crime-scale), so setting it to 0 shuts this
; whole file off cleanly - the same switch the old deliberate rule carried.
; ----------------------------------------------------------------------------


; ---- expose ----------------------------------------------------------------
; Make the focus's discreditable material public. Two grievances drive it and they
; are different acts: answering a slight against yourself, and answering a wrong.
(intender expose-slight
  (answer half-hourly)
  (cooldown 1 m try-once)
  (rng-stream deliberation)
  (belief {@self inhibition ?inhibition}
              {@self aggressive-tilt ?aggressive-tilt}
    (role ?target <living-human ?target>
      {@self emotion humiliation|envy ?target}:?grievance
      <ever-intimate ?target ?>
      (when (and (not (= ?target @self))
                     (latch-eval
                         (chance (* (crime-scale)
                                    (* 0.4 (* (grievance-drive ?grievance ?target ?aggressive-tilt)
                                             (own-answer ?target))))))))
      (declare-utility want (* (- 1.0 ?inhibition) 1000.0))
      (effects (maintain-intent {@self intent {@self expose ?target}} /(caused-by ?grievance))))))

(intender expose-wrongdoing
  (answer half-hourly)
  (cooldown 1 m try-once)
  (rng-stream deliberation)
  (belief {@self inhibition ?inhibition}
              {@self aggressive-tilt ?aggressive-tilt}
    (role ?target <living-human ?target>
      {@self emotion anger ?target}:?grievance
      <ever-intimate ?target ?>
      (when (and (not (= ?target @self))
                     (latch-eval
                         (chance (* (crime-scale)
                                    (* 0.5 (* (grievance-drive ?grievance ?target ?aggressive-tilt)
                                             (own-answer ?target))))))))
      (declare-utility want (* (- 1.0 ?inhibition) 1000.0))
      (effects (maintain-intent {@self intent {@self expose ?target}} /(caused-by ?grievance))))))

; ---- humiliate -------------------------------------------------------------
; Put the focus down in public - the status answer to a status injury.
(intender humiliate-slight
  (answer half-hourly)
  (cooldown 1 m try-once)
  (rng-stream deliberation)
  (belief {@self inhibition ?inhibition}
              {@self aggressive-tilt ?aggressive-tilt}
    (role ?target <living-human ?target>
      {@self emotion humiliation|envy ?target}:?grievance
      (when (and (not (= ?target @self))
                     (latch-eval
                         (chance (* (crime-scale)
                                    (* 0.5 (* (grievance-drive ?grievance ?target ?aggressive-tilt)
                                             (own-answer ?target))))))))
      (declare-utility want (* (- 1.0 ?inhibition) 1000.0))
      (effects (maintain-intent {@self intent {@self humiliate ?target}} /(caused-by ?grievance))))))

; ---- coerce ----------------------------------------------------------------
; Press a threat on the focus. Silencing the source of a slight and holding on to
; someone you are losing are the same act for opposite reasons, so they are two rules.
(intender coerce-silence
  (answer half-hourly)
  (cooldown 1 m try-once)
  (rng-stream deliberation)
  (belief {@self inhibition ?inhibition}
              {@self aggressive-tilt ?aggressive-tilt}
    (role ?target <living-human ?target>
      {@self emotion humiliation ?target}:?grievance
      (when (and (not (= ?target @self))
                     (latch-eval
                         (chance (* (crime-scale)
                                    (* 0.10 (* (grievance-drive ?grievance ?target ?aggressive-tilt)
                                             (own-answer ?target))))))))
      (declare-utility want (* (- 1.0 ?inhibition) 1000.0))
      (effects (maintain-intent {@self intent {@self coerce ?target}} /(caused-by ?grievance))))))

(intender coerce-hold
  (answer half-hourly)
  (cooldown 1 m try-once)
  (rng-stream deliberation)
  (belief {@self inhibition ?inhibition}
              {@self aggressive-tilt ?aggressive-tilt}
    (role ?target <living-human ?target>
      {@self emotion grief ?target}:?grievance
      (when (and (not (= ?target @self))
                     (latch-eval
                         (chance (* (crime-scale)
                                    (* 0.20 (* (grievance-drive ?grievance ?target ?aggressive-tilt)
                                             (own-answer ?target))))))))
      (declare-utility want (* (- 1.0 ?inhibition) 1000.0))
      (effects (maintain-intent {@self intent {@self coerce ?target}} /(caused-by ?grievance))))))

; ---- seduce ----------------------------------------------------------------
; Replace what was lost by taking someone else's attachment.
(intender seduce-replacement
  (answer half-hourly)
  (cooldown 1 m try-once)
  (rng-stream deliberation)
  (belief {@self inhibition ?inhibition}
              {@self aggressive-tilt ?aggressive-tilt}
    (role ?target <living-human ?target>
      {@self emotion grief ?target}:?grievance
      (when (and (not (= ?target @self))
                     (latch-eval
                         (chance (* (crime-scale)
                                    (* 0.2 (grievance-drive ?grievance ?target ?aggressive-tilt)))))))
      (declare-utility want (* (- 1.0 ?inhibition) 1000.0))
      (effects (maintain-intent {@self intent {@self seduce ?target}} /(caused-by ?grievance))))))

; ---- bribe -----------------------------------------------------------------
; Buy the focus's silence. A crime, but not an aggression - no disposition tilt
; steers it, so the drive is the grievance's heat alone. A man who has named his price for
; it is answered by paying it or not (intenders/terms-intender.mc), never by a bribe besides.
(intender bribe-to-bury
  (answer half-hourly)
  (cooldown 1 m try-once)
  (rng-stream deliberation)
  (belief {@self inhibition ?inhibition}
    (role ?target <living-human ?target>
      {@self emotion fear ?target}:?grievance
      -{?target terms @self ?}
      (when (and (not (= ?target @self))
                     (latch-eval
                         (chance (* (crime-scale)
                                    (* 0.4 (grievance-drive ?grievance ?target 1.0)))))))
      (declare-utility want (* (- 1.0 ?inhibition) 1000.0))
      (effects (maintain-intent {@self intent {@self bribe ?target}} /(caused-by ?grievance))))))
