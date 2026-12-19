; ----------------------------------------------------------------------------
; take-lover ?lover - become someone's lover: tell them so ({@self lover ?lover}), then share the
; friend-tier profile, then hold the bond oneself, born of attraction. The lover hears it and
; decides in their own mind (accept-lover, thinks/accept-lover-think.mc). Proposed by lovers
; and affair (drivers/).
; ----------------------------------------------------------------------------


(task {@self take-lover ?lover}:?take-lover
  (belief-timeout 2 h)
  (tar ^human)
  (sequence
    (belief {@self name ?}
      (stage
        (effects
          (if -{@self SAY (msg {@self lover ?lover}) ?lover /succ /(caused-by ?take-lover)}
              (then (maintain-intent {@self intent {@self SAY (msg /utterable {@self lover ?lover}) ?lover}})))))
      (stage
        (effects
          (every {@self (flag-labels self-disclosable) ?}): ?facts
          (if ?facts
              (then
                (bind (set-msg-rider (with-sentences (msg /utterable) (volunteered @self ?facts (speaker-voice)))
                                     /(telling account))
                      ?disclosed)
                (maintain-intent {@self intent {@self SAY ?disclosed ?lover}})))))
      (stage
        (effects
          (begin-belief {@self lover ?lover})
          (feel-stance ?lover attraction k-lover-attraction-felt)
          (set-outcome ?take-lover /succ))))))
