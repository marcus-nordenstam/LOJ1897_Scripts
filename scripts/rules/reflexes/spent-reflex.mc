; ----------------------------------------------------------------------------
; spent - what an act carried out spends. An intent ended /succ spends the terms it carried out
; (spend-terms, funcs/terms.mc) and the feelings that caused it - an outlet taken on a grievance, a
; confession said; so does a report or a confession letter that concluded /succ (spend-grievance,
; funcs/grievance.mc).
; ----------------------------------------------------------------------------

(reflex {@self intent ? /succ}:?intent
  (effects
    (spend-terms ?intent)
    (spend-grievance ?intent)))

(reflex {@self report-crime|confess-letter ?target /succ}:?outlet
  (effects (spend-grievance ?outlet)))
