; ----------------------------------------------------------------------------
; name-gives-gender (reflex) - a man learns a human's name and takes the gender it gives him: John
; is a man. Nothing is minted for one whose gender he already holds, or whose first name's pool
; declares none (ontology (name-gender ..)).
; ----------------------------------------------------------------------------

(reflex {?person name ?name}
  (on born)
  (belief (is-a ?person human)
          (unsubstantial (any {?person gender ?})))
  (effects
    (bind ?gender (name-gender ?name))
    (if (substantial ?gender)
        (then (begin-belief {?person gender ?gender})))))
