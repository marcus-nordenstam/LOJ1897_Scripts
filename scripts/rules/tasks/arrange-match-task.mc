; ----------------------------------------------------------------------------
; arrange-match ?daughter ?groom - the father tells his daughter she is betrothed to the man he
; chose and that he will disinherit her unless she weds him within the grace he gives:
; {@self threaten ?daughter (consequence -{?daughter wed ?groom /during <told> <deadline>}
; {@self disinherit ?daughter} <deadline>)}; then he tells the groom. Both told, he holds the
; threat as his commitment (intenders/threat-intender.mc). The told time rides the running
; task, so the threat he holds names the window he spoke.
; ----------------------------------------------------------------------------

(include "../../macros/tunables.mc")

(task {@self arrange-match ?daughter ?groom}:?arrange-match
  (belief-timeout 1 d)
  (tar [k human] @object)
  (aux [k human] @object)
  (and
    (try
      (when -{@self SAY (msg ? {@self threaten ?daughter ?} {?groom fiancee ?daughter}) ?daughter /succ /caused_by ?arrange-match})
      (effects
        (if (not (bb-any ?arrange-match told))
            (then (bb-write ?arrange-match told (time seconds))))
        (bind (bb-read ?arrange-match told) ?told)
        (bind (+ ?told (seconds (arranged_match_grace_days) d)) ?deadline)
        (maintain-intent
          {@self intent {@self SAY (msg /utterable []
                        {@self threaten ?daughter
                          (consequence -{?daughter wed ?groom /during ?told ?deadline} {@self disinherit ?daughter} ?deadline)}
                        {?groom fiancee ?daughter})
                      ?daughter}})))
    (try
      (belief {@self SAY (msg ? {@self threaten ?daughter ?} {?groom fiancee ?daughter}) ?daughter /succ /caused_by ?arrange-match}
                  -{@self SAY (msg ? {?daughter fiancee ?groom}) ?groom /succ /caused_by ?arrange-match}
        (effects (maintain-intent {@self intent {@self SAY (msg /utterable [] {?daughter fiancee ?groom}) ?groom}}))))
    (try
      (belief {@self SAY (msg ? {@self threaten ?daughter ?} {?groom fiancee ?daughter}) ?daughter /succ /caused_by ?arrange-match}
                  {@self SAY (msg ? {?daughter fiancee ?groom}) ?groom /succ /caused_by ?arrange-match}
        (effects
          (bind (bb-read ?arrange-match told) ?told)
          (bind (+ ?told (seconds (arranged_match_grace_days) d)) ?deadline)
          (begin-belief {@self threaten ?daughter
                          (consequence -{?daughter wed ?groom /during ?told ?deadline} {@self disinherit ?daughter} ?deadline)})
          (bb-clear ?arrange-match told)
          (set-outcome ?arrange-match /succ))))))
