; ----------------------------------------------------------------------------
; aka-by-report - a man @self was told of and holds no face for is, likely, the one man of that name
; the teller stands in a bond with: "Tolliver", said by his mother, is her son Tolliver Testx. Of
; several such, the one standing in every bond the reported man does ("my brother" of a woman with a
; brother and a friend of one name). The two stay two objects; the belief says they are one man
; (identity plan R17, R30). Once a day, over every man held with no face at once: whether he was
; reported at all is read through a func no write keeps current.
; ----------------------------------------------------------------------------

(think aka-by-report
  (cooldown 1 d try-once)
  (role ?object [k human] -{?object face|aka ? /maybe}
    (when (is-object (reported-as ?object)))
    (bind (reported-as ?object) ?man)
    (effects (begin-belief {?object aka ?man /likely}))))
