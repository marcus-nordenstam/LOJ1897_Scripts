; ----------------------------------------------------------------------------
; report - what a man reports of a crime (Merlin docs/plans/crime_report_plan.md 3.2), told to the
; player when the world has one, written for the record when it has none (tasks/report-crime-task.mc).
; Its content is what he holds and nothing else; how it is said is his voice's.
; ----------------------------------------------------------------------------

; (report-of ?focus) - the report @self makes of ?focus: his find of ?focus where he came on it, with
; the state he found it in, else the crime ?focus did to him. @nothing when he holds neither.
(define-func report-of (?focus)
  (bind (any {@self DISCOVER ?focus /ever}) ?find)
  (bind (any {?focus (flag-labels reportable-crime) @self /ever}) ?crime)
  (bind (clausify ?find) ?found)
  (bind (clausify (any {?focus condition ?})) ?state)
  (bind (clausify ?crime) ?done)
  (cond (case (substantial ?find) (msg /utterable ?found ?state))
        (case (substantial ?crime) (msg /utterable ?done))
        (else @nothing)))

; (report-told ?report ?listener) - @self takes ?listener to know every fact ?report says: a fact he
; holds no word of is untold.
(define-func report-told (?report ?listener)
  (bind @true ?told)
  (for-each ?fact (said-clauses ?report)
    (if (not (knows-of ?listener (clausify ?fact)))
        (then (bind @false ?told) (break))))
  ?told)

; (make-crime-report ?report-crime ?within) - the crime report @self's report-crime makes as it starts,
; made once and kept on its board: he its reporter, the player, the law he reports to, its other
; participant (R1: the one world read a report makes). With no player there is no report to make: the
; letter is written alone. @nothing then.
(define-func make-crime-report (?report-crime ?within)
  (bind (bb-any ?report-crime bbk-crime-report) ?mcr-report)
  (if (and (unsubstantial ?mcr-report) (substantial (the-player)))
      (then (bind (share-object (o /invent [k crime-report])) ?mcr-report)
            (bind (observe (the-player)) ?mcr-law)
            (begin-belief {?mcr-report participant @self})
            (begin-belief {?mcr-report participant ?mcr-law})
            (take-role ?mcr-report [k reporter])
            (bb-write ?report-crime bbk-crime-report ?mcr-report)))
  ?mcr-report)

; (report-befell ?focus) - the episode the report of ?focus is about: his find of ?focus, else the
; crime ?focus did to him; @nothing for neither.
(define-func report-befell (?focus)
  (bind (any {@self DISCOVER ?focus /ever}) ?rb-find)
  (cond (case (substantial ?rb-find) ?rb-find)
        (else (any {?focus (flag-labels reportable-crime) @self /ever}))))

; (report-matter ?talk) - ?talk, a talk @self joins (add-participant, funcs/talk.mc) while he owes the
; report of a crime, is about what he owes it of: its then and there are when and where
; that befell him, as a line naming them would make them, unless a line of the talk has named its own.
(define-func report-matter (?talk)
  (bind (any {@self obligation {@self report-crime ?} ?}) ?rm-owed)
  (bind (flip (is-belief ?rm-owed) (report-befell ?rm-owed.auxiliary) @nothing) ?rm-befell)
  (if (and (substantial ?rm-befell) (not (bb-any ?talk bbk-when)))
      (then (bind (interval (start-time ?rm-befell) (end-time ?rm-befell)) ?rm-when)
            (bind (place-of ?rm-befell) ?rm-where)
            (bb-write ?talk bbk-when ?rm-when)
            (if (substantial ?rm-where) (then (bb-write ?talk bbk-where ?rm-where))))))
