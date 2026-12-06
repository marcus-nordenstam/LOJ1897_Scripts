; ----------------------------------------------------------------------------
; report-crime ?focus - the lawful channel: @self files a crime report at a police
; station over a reportable crime ?focus did to him that he actually REMEMBERS
; ({?focus <reportable-crime act> @self}). NOT a crime -
; no ledger. @self walks to a police station they know and FILES the crime-report-letter
; there (a discoverable institutional record no resident reads), plus a {@self suspect
; ?focus} belief for a named live culprit. The ended {@self report-crime ?focus} belief
; IS the report memory (act/state doctrine) and the re-report dedup. Literacy required.
; Already reported this target, nothing stolen, illiterate, or no known station -> abandon.
; ----------------------------------------------------------------------------

(task {@self report-crime ?focus}:?report-crime
  (belief-timeout 30 min)
  (lint-waive task-no-preparation)
  (tar ?)
  (and
    (try
      (role ?focus {?focus (flag-labels reportable-crime) @self /ever}
        (role ?station [k police-station] (not (spatial @self building ?station))
                       (select (score (near @self ?station)) (policy roulette unknown-last))
          (belief {@self education ?education}
                      -{@self report-crime ?focus /succ /ever}
            (when (and (>= ?education k-literacy-education-min)
                       (not (is-a (spatial @self building) [k police-station]))))
            (effects (maintain-proposal {@self enter-building ?station}))))))
    ; knows no station -> search the region for one; the search's own /fail is what the
    ; abandon try below reads as "this town has no police station".
    (try
      (role ?focus {?focus (flag-labels reportable-crime) @self /ever}
        (role -?station [k police-station])
        (belief {@self education ?education}
                    -{@self report-crime ?focus /succ /ever}
          (when (and (>= ?education k-literacy-education-min)
                     (current-exterior @self): ?rg))
          (effects (maintain-proposal {@self find-building [k police-station] ?rg})))))
    (sequence
      (belief {@self education ?education}
        (stage
          (when (and {?focus (flag-labels reportable-crime) @self /ever}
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
            (spend-grievance ?report-crime)
            (set-outcome ?report-crime /succ)))))
    (try
      (when (or -{?focus (flag-labels reportable-crime) @self /ever}
                -{@self education ?}
                {@self report-crime ?focus /succ /ever}))
      (effects (set-outcome ?report-crime /fail)))
    (try
      (belief {@self education ?education}
        (when (< ?education k-literacy-education-min))
        (effects (set-outcome ?report-crime /fail))))))

; The education a man must hold to read and write.
(define-const k-literacy-education-min 0.30)
