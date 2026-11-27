; ----------------------------------------------------------------------------
; spent-grievance - an outlet taken on a grievance's behalf spends it: when an intent to expose,
; humiliate, coerce, seduce or bribe a man ends /succ, or a report or confession it caused does,
; the pressures that caused it are released (spend-grievance, funcs/grievance.mc).
; ----------------------------------------------------------------------------

(reflex {@self intent {@self expose|humiliate|coerce|seduce|bribe ?target} /succ}:?intent
  (effects (spend-grievance ?intent)))

(reflex {@self report-crime|confess-letter ?target /succ}:?outlet
  (effects (spend-grievance ?outlet)))
