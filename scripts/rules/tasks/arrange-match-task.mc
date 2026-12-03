; ----------------------------------------------------------------------------
; arrange-match ?daughter ?groom - the father tells his daughter she is betrothed to the man he
; chose and that he will disinherit her unless she weds him within the grace he gives:
; {@self terms ?daughter (consequence -{?daughter wed ?groom /during <told to deadline>}
; {@self disinherit ?daughter} <deadline>)}; then he tells the groom. Both told, he holds the
; threat as his commitment (intenders/terms-intender.mc). The deadline and window ride the
; running task, so the threat he holds names the window he spoke.
; ----------------------------------------------------------------------------


(task {@self arrange-match ?daughter ?groom}:?arrange-match
  (exclusive-group pursuit)
  (belief-timeout 1 d)
  (tar [k human] @object)
  (aux [k human] @object)
  (and
    (try
      (when -{@self SAY (msg {@self terms ?daughter ?} {?groom fiancee ?daughter}) ?daughter /succ /caused_by ?arrange-match})
      (effects
        (if (not (bb-any ?arrange-match bbk-deadline))
            (then (bind (time seconds) ?told)
                  (bind (day-interval (+ ?told (seconds k-arranged-match-grace-days d))) ?due)
                  (bb-write ?arrange-match bbk-deadline ?due)
                  (bb-write ?arrange-match bbk-window (between ?told ?due))))
        (bind (bb-read ?arrange-match bbk-deadline) ?deadline)
        (bind (bb-read ?arrange-match bbk-window) ?window)
        (maintain-intent
          {@self intent {@self SAY (msg /utterable
                        {@self terms ?daughter
                          (consequence -{?daughter wed ?groom /during ?window} {@self disinherit ?daughter} ?deadline)}
                        {?groom fiancee ?daughter})
                      ?daughter}})))
    (try
      (belief {@self SAY (msg {@self terms ?daughter ?} {?groom fiancee ?daughter}) ?daughter /succ /caused_by ?arrange-match}
                  -{@self SAY (msg {?daughter fiancee ?groom}) ?groom /succ /caused_by ?arrange-match}
        (effects (maintain-intent {@self intent {@self SAY (msg /utterable {?daughter fiancee ?groom}) ?groom}}))))
    (try
      (belief {@self SAY (msg {@self terms ?daughter ?} {?groom fiancee ?daughter}) ?daughter /succ /caused_by ?arrange-match}
                  {@self SAY (msg {?daughter fiancee ?groom}) ?groom /succ /caused_by ?arrange-match}
        (effects
          (bind (bb-read ?arrange-match bbk-deadline) ?deadline)
          (bind (bb-read ?arrange-match bbk-window) ?window)
          (begin-belief {@self terms ?daughter
                          (consequence -{?daughter wed ?groom /during ?window} {@self disinherit ?daughter} ?deadline)})
          (bb-clear ?arrange-match bbk-deadline)
          (bb-clear ?arrange-match bbk-window)
          (set-outcome ?arrange-match /succ))))))

; k-arranged-match-grace-days: the days a father gives a daughter to wed the man he chose.
(define-const k-arranged-match-grace-days 180)
