; ----------------------------------------------------------------------------
; report-crime ?focus - @self reports a crime to the law: one done to him by ?focus that he
; REMEMBERS ({?focus <reportable-crime act> @self}), or ?focus, a man he came on dead
; (reflexes/report-crime-reflex.mc). What he reports is (report-of ?focus ?listener) (funcs/report.mc).
; A world with a PLAYER: the law is the player, and the report is told him in person, wherever
; he is (Merlin docs/plans/crime_report_plan.md R1), within the crime report it makes
; (make-crime-report) - he owes it him, and the say driver seeks him out and hails him with it;
; the law hailing him first, the report is a part of their talk, its crime report made within it.
; once told, he stays in the report while the two talk, the talk about what he reports
; (report-matter), and it is over when their talk is. In any world, a crime done to him may also
; be FILED: @self walks to a police station he knows and leaves the crime-report-letter there (a
; discoverable record players later read), plus a {@self suspect ?focus} belief for a named live
; culprit; literacy required. Whichever is done first is the report. A report opens its case
; (open-case) as it is made: told, once the line telling it is said, while the two talk on; filed,
; as the letter is left. The ended {@self report-crime ?focus} belief IS the report memory and the
; re-report dedup. With no player, already reported, nothing stolen, illiterate, or no known
; station -> abandon.
; ----------------------------------------------------------------------------

(task {@self report-crime ?focus}:?report-crime
  (belief-timeout 30 min)
  (music "the-crime-report")
  (lint-waive task-no-preparation env-read-outside-action)
  (tar @thing)
  (and
    ; told in person, to the player: the report is drawn up once, kept on the task's board, and owed
    ; him (drivers/say-obligation-driver.mc) until a line of @self's has told him all it says
    (try
      (when (and (substantial (the-player)) (not (bb-any ?report-crime bbk-report))))
      (effects
        (bind (observe /omniscient (the-player)) ?player)
        (bind (report-of ?focus ?player) ?report)
        (if (substantial ?report)
            (then (bb-write ?report-crime bbk-report ?report)
                  (bb-write ?report-crime bbk-report-hearer ?player)
                  (begin-belief {@self obligation {@self SAY ?report ?player} ?player /(caused-by ?report-crime)})))))
    (try
      (when (and (substantial (the-player)) (bb-any ?report-crime bbk-report)
                 (not (bb-any ?report-crime bbk-case-opened))
                 (report-told (bb-read ?report-crime bbk-report) (bb-read ?report-crime bbk-report-hearer))))
      (effects
        (open-report-case ?focus)
        (bb-write ?report-crime bbk-case-opened @true)))
    (try
      (when (and (substantial (the-player)) (bb-any ?report-crime bbk-report)
                 (report-told (bb-read ?report-crime bbk-report) (bb-read ?report-crime bbk-report-hearer))
                 (unsubstantial (shared-talk (bb-read ?report-crime bbk-report-hearer)))))
      (effects
        (leave-role (bb-read ?report-crime bbk-crime-report) reporter)
        (bb-clear ?report-crime bbk-report)
        (bb-clear ?report-crime bbk-report-hearer)
        (set-outcome ?report-crime /succ)))
    ; written, for the record
    (try
      (role ?focus <ever-crime ?focus @self>
        (role ?station ^police-station (not (spatial @self building ?station))
                       (select (score (near @self ?station)) (policy roulette unknown-last))
          (belief {@self education ?education}
                      -{@self report-crime ?focus /succ /ever}
            (when (and (>= ?education k-literacy-education-min)
                       (not (is-a (spatial @self building) police-station))))
            (effects (maintain-proposal {@self enter-building ?station}))))))
    ; knows no station -> search the region for one; the search's own /fail is what the
    ; abandon try below reads as "this town has no police station".
    (try
      (role ?focus <ever-crime ?focus @self>
        (role -?station ^police-station)
        (belief {@self education ?education}
                    -{@self report-crime ?focus /succ /ever}
          (when (and (>= ?education k-literacy-education-min)
                     (current-exterior @self): ?rg))
          (effects (maintain-proposal {@self find-building police-station ?rg})))))
    (sequence
      (belief {@self education ?education}
        (stage
          (when (and {?focus (flag-labels reportable-crime) @self /ever}
                     (>= ?education k-literacy-education-min)
                     -{@self report-crime ?focus /succ /ever}
                     (is-a (spatial @self building) police-station)))
          (effects
            (if (bb-any ?report-crime bbk-letter)
                (then (bind (bb-read ?report-crime bbk-letter) ?ltr))
                (else (maintain-proposal {@self CREATE-ENTITY crime-report-letter}:?CREATE-ENTITY
                        /(postlude (bind (bb-read ?CREATE-ENTITY bbk-created) ?ltr)
                                   (bb-write ?report-crime bbk-letter ?ltr)))))))
        (stage
          (when (spatial @self can-reach ?ltr /env))
          (effects
            (if (unsubstantial (attr ?ltr writing))
                (then (maintain-proposal {@self write-doc ?ltr (nl-written-msg "I suspect ?focus")})))))
        (stage
          (effects
            (if (unsubstantial (any <dead ?focus>)) (then (begin-belief {@self suspect ?focus})))
            (bb-clear ?report-crime bbk-letter)
            (open-report-case ?focus)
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
