; ----------------------------------------------------------------------------
; report-crime ?focus - @self reports a crime to the law: one done to him by ?focus that he
; REMEMBERS ({?focus <reportable-crime act> @self}), or ?focus, a man he came on dead
; (reflexes/report-crime-reflex.mc). What he reports is (report-of ?focus) (funcs/report.mc).
; A world with a PLAYER: the law is the player, and the report is told him in person, wherever
; he is (Merlin docs/plans/crime_report_plan.md R1), within the crime report it makes
; (make-crime-report) - he means to say it to him, and the say driver seeks him out and hails him
; with it; once told, he stays in the report while the two talk, the talk about what he reports
; (report-matter), and it is over when their talk is. A world with NONE (the historical sim):
; @self walks to a police station he knows and FILES the crime-report-letter there (a
; discoverable record players later read), plus a {@self suspect ?focus} belief for a named live
; culprit; literacy required. The ended {@self report-crime ?focus} belief IS the report memory
; and the re-report dedup. Already reported, nothing stolen, illiterate, or no known station ->
; abandon.
; ----------------------------------------------------------------------------

(task {@self report-crime ?focus}:?report-crime
  (belief-timeout 30 min)
  (lint-waive task-no-preparation)
  (tar ?)
  (and
    ; told in person, to the player: the report is drawn up once, kept on the task's board, and
    ; meant for him until he knows all it says
    (try
      (when (and (substantial (the-player)) (not (bb-any ?report-crime bbk-report))))
      (effects
        (bind (report-of ?focus) ?report)
        (if (substantial ?report) (then (bb-write ?report-crime bbk-report ?report)))))
    (try
      (when (and (substantial (the-player)) (bb-any ?report-crime bbk-report)))
      (effects
        (bind (observe (the-player)) ?player)
        (bind (bb-read ?report-crime bbk-report) ?report)
        (cond (case (not (report-told ?report ?player))
                (maintain-intent {@self intent {@self SAY ?report ?player}}))
              (case (unsubstantial (shared-talk ?player))
                (bb-clear ?report-crime bbk-report)
                (set-outcome ?report-crime /succ)))))
    ; a talk he takes part in with the player while he reports is about what he reports
    (try
      (role ?talk [k talk] {?talk participant @self}
        (when (and (substantial (the-player)) (bb-any ?report-crime bbk-report)))
        (effects (report-matter ?talk ?focus))))
    ; written, for the record
    (try
      (role ?focus {?focus (flag-labels reportable-crime) @self /ever}
        (role ?station [k police-station] (not (spatial @self building ?station))
                       (select (score (near @self ?station)) (policy roulette unknown-last))
          (belief {@self education ?education}
                      -{@self report-crime ?focus /succ /ever}
            (when (and (unsubstantial (the-player))
                       (>= ?education k-literacy-education-min)
                       (not (is-a (spatial @self building) [k police-station]))))
            (effects (maintain-proposal {@self enter-building ?station}))))))
    ; knows no station -> search the region for one; the search's own /fail is what the
    ; abandon try below reads as "this town has no police station".
    (try
      (role ?focus {?focus (flag-labels reportable-crime) @self /ever}
        (role -?station [k police-station])
        (belief {@self education ?education}
                    -{@self report-crime ?focus /succ /ever}
          (when (and (unsubstantial (the-player))
                     (>= ?education k-literacy-education-min)
                     (current-exterior @self): ?rg))
          (effects (maintain-proposal {@self find-building [k police-station] ?rg})))))
    (sequence
      (belief {@self education ?education}
        (stage
          (when (and (unsubstantial (the-player))
                     {?focus (flag-labels reportable-crime) @self /ever}
                     (>= ?education k-literacy-education-min)
                     -{@self report-crime ?focus /succ /ever}
                     (is-a (spatial @self building) [k police-station])))
          (effects
            (if (bb-any ?report-crime bbk-letter)
                (then (bind (bb-read ?report-crime bbk-letter) ?ltr))
                (else (maintain-proposal {@self CREATE-ENTITY [k crime-report-letter]}:?CREATE-ENTITY
                        [/postlude (bind (bb-read ?CREATE-ENTITY bbk-created) ?ltr)
                                   (bb-write ?report-crime bbk-letter ?ltr)])))))
        (stage
          (when (spatial @self can-reach ?ltr /env))
          (effects
            (if (unsubstantial (attr ?ltr writing))
                (then (maintain-proposal {@self write-doc ?ltr (nl-written-msg "I suspect ?focus")})))))
        (stage
          (effects
            (if (unsubstantial (any {?focus condition [k dead]})) (then (begin-belief {@self suspect ?focus})))
            (bb-clear ?report-crime bbk-letter)
            (set-outcome ?report-crime /succ)))))
    (try
      (when (and (unsubstantial (the-player))
                 (or -{?focus (flag-labels reportable-crime) @self /ever}
                     -{@self education ?}
                     {@self report-crime ?focus /succ /ever})))
      (effects (set-outcome ?report-crime /fail)))
    (try
      (belief {@self education ?education}
        (when (and (unsubstantial (the-player)) (< ?education k-literacy-education-min)))
        (effects (set-outcome ?report-crime /fail))))))

; The education a man must hold to read and write.
(define-const k-literacy-education-min 0.30)
