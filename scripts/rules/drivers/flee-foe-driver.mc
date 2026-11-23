; ----------------------------------------------------------------------------
; flee-foe-driver (think) - the victim's FLIGHT response (runtime-blame model). The
; sibling of fight_defence: a victim who witnesses a violent act against themselves
; may RUN instead of fighting back. Keyed on the same witnessed violent act (matched by
; (theme-labels violent-to)), gated on the inverse disposition - a timid, volatile,
; compassionate victim flees where a callous brute swings.
;
; The flight is a run for home: breaking co-presence interrupts the assault (the current
; blow needs the parties together), so a pursuer must re-close before the next blow. This
; is the compact flee - the probabilistic escape-roll + the scream-for-help / cry-alarm
; sub-chains are a deferred refinement (see fight_decomposition_plan section 4).
; ----------------------------------------------------------------------------


(driver flee-foe-driver
  (cooldown 1 m try-once)

  (belief {@self volatility ?volatility}
              {@self sadism ?sadism}
              {@self compassion ?compassion}
              {@self home ?myhome}
    (role ?foe {?foe (theme-labels violent-to) @self}:?violent-to
               -{?foe condition [k dead]}
  
      ; The fearful flight: timidity = high volatility + low sadism + high compassion, the
      ; mirror of fight_defence's combat resolve, so most victims lean one way or the other.
      (when (latch-eval (chance (clamp (+ ?volatility
                                          (- 1.0 ?sadism)
                                          ?compassion)
                                       0.05 0.95))))
  
      (declare-utility survival always-pick)
  
      ; Run for home - a known refuge; with none there is no flight (they stand and take it).
      (effects (maintain-proposal {@self enter-building ?myhome})))))
