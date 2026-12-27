; ----------------------------------------------------------------------------
; report - what a man reports of a crime, told to the
; player when the world has one, written for the record when it has none (tasks/report-crime-task.mc).
; Its content is what he holds and nothing else; how it is said is his voice's.
; ----------------------------------------------------------------------------

; (report-of ?focus ?listener) - the report @self makes to ?listener of ?focus: his find of ?focus
; (dead-body-discovery-report), else the crime ?focus did to him, told as news of what has just been done, said to
; ?listener by the title of an office @self holds him in, first - "Inspector, I have found a body". @nothing
; when he holds neither.
(define-func report-of (?focus ?listener)
  (bind ?find (any /most-substantial {@self DISCOVER ?focus /ever}))
  (bind ?crime (any /most-substantial <ever-crime ?focus @self>:@o))
  (bind ?ro-told (cond (case (substantial ?find) (dead-body-discovery-report ?find ?listener))
                       (case (substantial ?crime) (msg /utterable (as-content-relation ?crime)))
                       (else @nothing)))
  (bind ?ro-title (office-title ?listener))
  (bind ?ro-line (flip (unsubstantial ?ro-title) ?ro-told (formulaic addressed ?ro-title ?ro-told)))
  (cond (case (unsubstantial ?ro-told) @nothing)
        (else (described-as (set-msg-rider ?ro-line /(verb-aspect perfect)) (given-descriptions ?ro-told)))))

; (described-as ?line ?pairs) - ?line carrying the descriptions ?pairs - each a one and his words - in its
; descriptions rider, the line said being the one the codec reads them off; ?line as it is for none.
(define-func described-as (?line ?pairs)
  (flip (empty ?pairs) ?line (set-msg-rider ?line /(descriptions ?pairs))))

; (dead-body-discovery-report ?find ?listener) - what @self tells ?listener of his find ?find of a dead man, by what he
; takes ?listener to know: a man ?listener knows is named, with the state he
; was found in; any other is introduced as a body where he found it, then, when @self holds his name,
; who he is - the bond @self stood in to him, else who-is - "I have found a body in Cooper's Passage.
; It's a fellow named Walter Pike, an acquaintance." - the line identifying the dead man by that name.
(define-func dead-body-discovery-report (?find ?listener)
  (bind ?dead ?find.target)
  (bind ?dbr-place (place-of ?find))
  (bind ?dbr-kind (kind ?dead))
  (any /most-substantial {?dead name ?dbr-named /ever})
  (bind ?dbr-bond (held-bond ?dead))
  (bind ?dbr-who (cond (case (substantial ?dbr-bond) (as-content-relation ?dbr-bond)) (else (who-is ?dead ?listener))))
  (bind ?dbr-who (flip (eq ?dbr-who @unknown) @nothing ?dbr-who))
  (bind ?dbr-body (flip (substantial ?dbr-place)
                        {@self /past DISCOVER ?dead /(at ?dbr-place)}
                        {@self /past DISCOVER ?dead}))
  (cond (case (takes-to-know ?listener ?dead)
          (msg /utterable (as-content-relation ?find) (as-content-relation (any /most-substantial {?dead condition ?}))))
        (case (substantial ?dbr-named)
          (bind ?dbr-identified (set-msg-rider (formulaic identify ?dbr-named ?dbr-who) /(identifies ?dead ?dbr-named)))
          (said-as-body (msg /utterable ?dbr-body ?dbr-identified) ?dead ?dbr-kind))
        (else (said-as-body (msg /utterable ?dbr-body) ?dead ?dbr-kind))))

; (said-as-body ?line ?dead ?kind) - ?line saying the dead man ?dead, whom its hearer is not taken to know, as
; a body of his ?kind: the line names him, so its hearer is told who he is meant to be, and says him as found.
(define-func said-as-body (?line ?dead ?kind)
  (set-msg-rider ?line /(descriptions [[?dead '(o ?kind {@o /pres condition dead})]])))

; (held-bond ?man) - the bond @self stands or stood in to ?man, one his death ended included; @nothing
; for none.
(define-func held-bond (?man)
  (pick (bind ?hb-bond (any /most-substantial <ever-held @self ? ?man (where (tie-label @o.label))>:@o))
        /(substantial-pick ?hb-bond) /(else-pick @nothing)))

; (takes-to-know ?listener ?man) - @self takes ?listener to know ?man: he holds the two acquainted, or
; ?listener told his name.
(define-func takes-to-know (?listener ?man)
  (or (substantial (any {?listener relationship ?man}))
      (substantial (any {?man relationship ?listener}))
      (knows-of ?listener (as-content-relation (any /most-substantial <ever-named ?man ?>:@o)))))

; (report-told ?report ?listener) - @self takes ?listener to know every fact ?report says: a fact he
; holds no word of is untold.
(define-func report-told (?report ?listener)
  (bind ?told @true)
  (for-each ?fact (said-content-relations ?report)
    (if (not (knows-of ?listener (as-content-relation ?fact)))
        (then (bind ?told @false) (break))))
  ?told)

; (make-crime-report ?report-crime ?within) - the crime report @self's report-crime makes as it starts,
; made once and kept on its board: he its reporter, the player, the law he reports to, its other
; participant (R1: the one world read a report makes), begun within ?within, the talk the law hailed him
; into, when it is one. With no player there is no report to make: the letter is written alone. @nothing then.
(define-func make-crime-report (?report-crime ?within)
  (bind ?mcr-report (bb-any ?report-crime bbk-crime-report))
  (if (and (unsubstantial ?mcr-report) (substantial (the-player)))
      (then (bind ?mcr-report (share-object (o /invent crime-report)))
            (bind ?mcr-law (observe /omniscient (the-player)))
            (begin-belief {?mcr-report participant @self})
            (begin-belief {?mcr-report participant ?mcr-law})
            (take-role ?mcr-report reporter)
            (if (is-object ?within) (then (begin-belief {?mcr-report occasion ?within})))
            (bb-write ?report-crime bbk-crime-report ?mcr-report)))
  ?mcr-report)

; (report-befell ?focus) - the episode the report of ?focus is about: his find of ?focus, else the
; crime ?focus did to him; @nothing for neither.
(define-func report-befell (?focus)
  (bind ?rb-find (any /most-substantial {@self DISCOVER ?focus /ever}))
  (cond (case (substantial ?rb-find) ?rb-find)
        (else (any /most-substantial <ever-crime ?focus @self>:@o))))

; (report-matter ?talk) - ?talk, a talk @self joins (add-participant, funcs/talk.mc) while he owes the
; report of a crime, is about when that befell him, as a line naming it would make it, unless a line of
; the talk has named its own. Where it befell his report names when he tells it, and that makes it the
; talk's there.
(define-func report-matter (?talk)
  (bind ?rm-owed (any /most-substantial <obliged-to-report @self ? ?>:@o))
  (bind ?rm-befell (flip (is-belief ?rm-owed) (report-befell ?rm-owed.auxiliary) @nothing))
  (if (and (substantial ?rm-befell) (not (bb-any ?talk bbk-when)))
      (then (bb-write ?talk bbk-when (interval (start-time ?rm-befell) (end-time ?rm-befell))))))
