; ----------------------------------------------------------------------------
; report - what a man reports of a crime (Merlin docs/plans/crime_report_plan.md 3.2), told to the
; player when the world has one, written for the record when it has none (tasks/report-crime-task.mc).
; Its content is what he holds and nothing else; how it is said is his voice's.
; ----------------------------------------------------------------------------

; (report-of ?focus ?listener) - the report @self makes to ?listener of ?focus: his find of ?focus
; (find-report), else the crime ?focus did to him, told as news of what has just been done, said to
; ?listener by the title of an office @self holds him in, first - "Inspector, I have found a body". @nothing
; when he holds neither.
(define-func report-of (?focus ?listener)
  (bind (any {@self DISCOVER ?focus /ever}) ?find)
  (bind (any {?focus (flag-labels reportable-crime) @self /ever}) ?crime)
  (bind (cond (case (substantial ?find) (find-report ?find ?listener))
              (case (substantial ?crime) (msg /utterable (clausify ?crime)))
              (else @nothing))
        ?ro-told)
  (bind (office-title ?listener) ?ro-title)
  (cond (case (unsubstantial ?ro-told) @nothing)
        (case (unsubstantial ?ro-title) (set-msg-rider ?ro-told aspect perfect))
        (else (set-msg-rider (formulaic addressed ?ro-title ?ro-told) aspect perfect))))

; (find-report ?find ?listener) - what @self tells ?listener of his find ?find of a dead man, by what he
; takes ?listener to know (crime_report_plan.md 3.2): a man ?listener knows is named, with the state he
; was found in; any other is introduced as a body where he found it, then, when @self holds his name,
; who he is - the bond @self stood in to him, else who-is - "I have found a body in Cooper's Passage.
; It's a fellow named Walter Pike, an acquaintance." - the line identifying the dead man by that name.
(define-func find-report (?find ?listener)
  (bind ?find.target ?dead)
  (bind (place-of ?find) ?fr-place)
  (bind (kind ?dead) ?fr-kind)
  (bind (any {?dead name ? /ever}) ?fr-named)
  (bind (held-bond ?dead) ?fr-bond)
  (bind (cond (case (substantial ?fr-bond) (clausify ?fr-bond)) (else (who-is ?dead ?listener))) ?fr-who)
  (bind (flip (eq ?fr-who @unknown) @nothing ?fr-who) ?fr-who)
  (bind (flip (substantial ?fr-place)
              (quote {@self /past DISCOVER (o ?fr-kind {@o /pres condition [k dead]}) /at ?fr-place})
              (quote {@self /past DISCOVER (o ?fr-kind {@o /pres condition [k dead]})}))
        ?fr-body)
  (cond (case (takes-to-know ?listener ?dead)
          (msg /utterable (clausify ?find) (clausify (any {?dead condition ?}))))
        (case (substantial ?fr-named)
          (bind (set-msg-rider (formulaic identify ?fr-named.target ?fr-who) identifies ?dead ?fr-named.target)
                ?fr-identified)
          (msg /utterable ?fr-body ?fr-identified))
        (else (msg /utterable ?fr-body))))

; (held-bond ?man) - the bond @self stands or stood in to ?man, one his death ended included; @nothing
; for none.
(define-func held-bond (?man)
  (bind @nothing ?hb-bond)
  (for-each ?held (every {@self ? ?man /ever})
    (if (tie-label ?held.label) (then (bind ?held ?hb-bond) (break))))
  ?hb-bond)

; (takes-to-know ?listener ?man) - @self takes ?listener to know ?man: he holds the two acquainted, or
; ?listener told his name.
(define-func takes-to-know (?listener ?man)
  (or (substantial (any {?listener [k relationship] ?man}))
      (substantial (any {?man [k relationship] ?listener}))
      (knows-of ?listener (clausify (any {?man name ? /ever})))))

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
            (bind (observe /omniscient (the-player)) ?mcr-law)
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
; report of a crime, is about when that befell him, as a line naming it would make it, unless a line of
; the talk has named its own. Where it befell his report names when he tells it, and that makes it the
; talk's there.
(define-func report-matter (?talk)
  (bind (any {@self obligation {@self report-crime ?} ?}) ?rm-owed)
  (bind (flip (is-belief ?rm-owed) (report-befell ?rm-owed.auxiliary) @nothing) ?rm-befell)
  (if (and (substantial ?rm-befell) (not (bb-any ?talk bbk-when)))
      (then (bb-write ?talk bbk-when (interval (start-time ?rm-befell) (end-time ?rm-befell))))))
