; ----------------------------------------------------------------------------
; divorce - getting a divorce: the betrayed husband's remedy (the period gives a wife
; no such recourse). Proposed by affair-fallout when a proper / high-decorum husband
; puts an unfaithful wife away. He tells her to her face that he is no longer her
; husband - a state, so she adopts it as told - and only then repudiates her in his own
; mind: his spouse bond ends, she is a fallen woman to him (the gossip channel carries
; the disgrace; betrothal / love-match exclude her). She stays in his household while she lives
; in his home.
; Her half is hers: thinks/put-away-think.mc, on the told repudiation.
;
; Telling comes first because the proposer is cast on his spouse bond: ending it first
; would withdraw the task before she was told.
;
; The ended {@self divorce ?partner} task-belief IS @self's own record of having done it.
; ----------------------------------------------------------------------------


(task {@self divorce ?partner}:?divorce
  (exclusive-group pursuit)
  (belief-timeout 2 h)
  (flags news-worthy) (facets gossip-worthy) (tell-rank 8)
  (tar [k human] @object)
  (init
    (expect {?partner gender [k female]} "divorce: only a husband puts a wife away"))
  (sequence
    (stage
      (when (spatial ?partner co-located @self))
      (effects
        (if -{@self SAY (msg {@self /not spouse ?partner}) ?partner /succ /caused_by ?divorce}
            (then (maintain-intent {@self intent {@self SAY (msg /utterable {@self /not spouse ?partner}) ?partner}})))))
    (stage
      (effects
        (end-belief {@self spouse ?partner})
        (begin-belief {?partner prototype [k fallen-woman]})
        (set-outcome ?divorce /succ)))))
