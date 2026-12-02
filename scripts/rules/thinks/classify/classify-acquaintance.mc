; ----------------------------------------------------------------------------
; classify-acquaintance - a man @self has talked with, whose name and work he knows, is an
; acquaintance of his: the tie forms when the last of the three holds, and stays - only forgetting
; the man ends it. Hearing of a man makes him no acquaintance; asking is how a man gets to know
; another (tasks/get-acquainted-task.mc).
; ----------------------------------------------------------------------------

(think classify-acquaintance
  (role ?other {?other isa [k human]} {?other name ?}
               -{@self (labels-named-under [k acquaintance-ties]) ?other}
               (neq ?other @self)
               (job-known ?other)
    (role ?talk {?talk participant ?other /ever}:?met {?talk participant @self /ever}
                (select (policy first-match))
      (effects (begin-belief {@self acquaintance ?other /caused_by ?met})))))
