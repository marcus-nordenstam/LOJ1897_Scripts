; ----------------------------------------------------------------------------
; prepare-application ?job - write and envelope a job application DOC-TABLE for ONE seat: pen
; the blank, fill the applicant / home / seat fields (the seat's kind, its org's name and
; its line - what lets the reader land on the same seat object), address it to the org's
; door. One sequence: the doc-table it fills is the one it CREATED, kept under the running
; task's own key, so a restarted errand re-reads that key instead of penning a second
; doc-table. The doc-table is left for the mail chain.
; ----------------------------------------------------------------------------

(task {@self prepare-application ?job}:?prepare-application
  (belief-timeout 1 h)
  (aspect labour)
  (tar ^job)
  (sequence

    (stage
      (effects
        (if (bb-any ?prepare-application bbk-application)
            (then (bind ?app (bb-read ?prepare-application bbk-application)))
            (else (maintain-proposal {@self CREATE-ENTITY application}:?CREATE-ENTITY
                    /(postlude (bind ?app (bb-read ?CREATE-ENTITY bbk-created))
                               (bb-write ?prepare-application bbk-application ?app)))))))

    ; The paper must be WITHIN REACH - the very thing WRITE checks - so the stage that
    ; proposes WRITE is what guarantees it. An errand interrupted mid-doc-table leaves the
    ; blank where it lay, and the stage HOLDS until he is back at it.
    (stage
      (belief (spatial @self can-reach ?app /env)
              {@self name ?myName}
              {@self home ?myHome}
              {?myHome address ?myAddress}
              {?job org ?org}
              {?org name ?orgName}
              {?org workplace ?wp}
              {?wp address ?wpAddress}
              {?job job-id ?line}
              (kind ?job): ?jk)
      (effects
        (bind ?today (time date))
        (if (unsubstantial (attr ?app writing))
            (then (maintain-proposal
                    {@self write-doc ?app (table-msg
                                                 application-doc-table
                                                 [[applicant ?myName] [home ?myAddress]
                                                  [job-kind ?jk] [org-name ?orgName]
                                                  [job-id ?line] [date ?today]]
                                                 /(addressee ?orgName) /(address ?wpAddress))})))))

    (stage
      (effects (bb-clear ?prepare-application bbk-application)
               (set-outcome ?prepare-application /succ)))))
