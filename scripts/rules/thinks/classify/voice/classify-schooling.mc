; ----------------------------------------------------------------------------
; schooling (classifier). The furthest a man was schooled: the highest tier of school he holds
; grades from (school-grades, minted as he graduates). His lines say how schooled he is
; (schooling-band, funcs/variation.mc).
; ----------------------------------------------------------------------------

(think classify-schooling
  (belief ?school-grades {@self school-grades ?curriculum ?}:?school-grades
    (belief (> (schooling-rank (school-tier ?curriculum)) (schooling-rank (pick (any /most-substantial {@self schooling ?schooling}) /(substantial-pick ?schooling)))))

    (effects
      (begin-belief {@self schooling (school-tier ?curriculum)}))))
