; ----------------------------------------------------------------------------
; betrayal-kill.mc - the LETHAL answer to a betrayal. A DRIVER, not an appraisal:
; The betray-act reflex rows mint the reaction (anger @ the unfaithful partner, contempt @
; the interloper); this rule READS those emotions and resolves on the kill,
; /caused-by-pinned to the emotion it reads. It mints nothing - so the murderous
; drive fades as the anger / contempt cools.
;
; The blame decision reads the layered score macros (score_macros.mc) over the minted
; emotions: kill BOTH when (dual-outrage-score) >= 2.5 (rare); else the partner when
; (blame-partner-score) >= (blame-interloper-score); else the interloper. The rage tip
; (dark-propensity over rage-disposition) fires ONCE and the latch holds it,
; keeping this the lethal tail (siblings: crime-of-passion / clear_marriage /
; rid-of-spouse; non-lethal fallout: affair-fallout).
; ----------------------------------------------------------------------------


(intender betrayal-kill
  (cooldown 1 m try-once)
  (rng-stream perpetration)

  (belief {@self compassion ?compassion}
              {@self decorum ?decorum}
              {@self volatility ?volatility}
              {@self psychopathy ?psychopathy}
              {@self machiavellianism ?machiavellianism}
              {@self narcissism ?narcissism}
              {@self inhibition ?inhibition} 
    ; The unfaithful partner + the interloper the actor believes she keeps (a JOIN over
    ; @self's OWN beliefs; any_human keeps both to the believed-alive, so a dead corner
    ; drops the drive).
    (role ?partner {?partner isa human, condition alive}
      {@self spouse|lover ?partner}
      {@self emotion anger ?partner}:?anger-bond
      (select (policy first-match))
      (role ?interloper {?interloper isa human, condition alive}
        {?partner lover ?interloper}
        -{?partner spouse ?interloper}
        {@self emotion contempt ?interloper}:?contempt-bond
        (select (policy first-match))

        ; Fires only once the betrayal is appraised (anger present); the rage tip fires ONCE
        ; (0.02 base * dark-propensity), then the latch holds it.
        (when (latch-eval (chance (* (crime-scale) 0.02
                                  (* (- 1.0 ?inhibition) (* 0.5 (+ ?volatility ?psychopathy)))))))
        (declare-utility want)
        ; Dual (kill BOTH) when the outrage clears the bar; else the more-blamed corner.
        (preemptive-or
          (try
            (when (>= (+ (emotion-load anger) (+ ?decorum ?machiavellianism)) 2.5))
            (effects
              (maintain-intent {@self intent {@self kill ?partner}} /(caused-by ?anger-bond))
              (maintain-intent {@self intent {@self kill ?interloper}} /(caused-by ?contempt-bond))))
          (try
            (when (>= (+ ?narcissism (+ (- 1.0 ?compassion) (+ ?decorum (flip (< (stance-band ?partner warmth) 0.0)
                                                                            1.0
                                                                            0.0))))
                      (+ (+ (max 0.0 (stance-band ?partner warmth)) (* 0.5 (stance-band ?partner attraction)))
                         (+ ?compassion
                            (flip (< (stance-band ?interloper warmth) 0.0)
                                  (- 0.0 (stance-band ?interloper warmth))
                                  0.0)))))
            (effects (maintain-intent {@self intent {@self kill ?partner}} /(caused-by ?anger-bond))))
          (try
            (effects (maintain-intent {@self intent {@self kill ?interloper}} /(caused-by ?contempt-bond)))))))))
