; ----------------------------------------------------------------------------
; pursue-get-job - the WORKER side of the labour market (recruiter side: the recruit-staff
; task). An intent to get a job ({@self intent {@self get-job}}, minted by want-work,
; intenders/want-work-intender.mc) is pursued in business hours:
;   preparation - find the parish church when none is known; read its job board when no
;                 application is in flight; apply for a vacancy he knows of, qualifies for and
;                 has not applied for, one at a time (apply-for);
;   performance - an offer in hand ({?job offered-to @self}, read off the offer letter in the
;                 home post) is taken up at the org's door (accept-job-offer). Taken on, the
;                 intent ends; turned away, it stands and he applies elsewhere.
; ----------------------------------------------------------------------------


(driver {@self intent {@self get-job}}:?intent
  (aspect labour)
  (rng-stream employment)
  (and
    (try
      (role ?job {?job offered-to @self}
        (when (and (hours k-business-open-hour k-business-close-hour)
                   -{@self accept-job-offer ?job /succ}
                   -{@self accept-job-offer ?job /fail}))
        (effects (maintain-proposal {@self accept-job-offer ?job}))))

    ; ONE application at a time, and none while an offer waits to be taken up.
    (try
      (lock)
      (belief -{? offered-to @self}
        (role ?org {?org workplace ?wp}
          (role ?job {?job org ?org}
                     {?job job-id ?}
                     -{? job ?job}
                     (select (score 1) (policy roulette))
            (when (and (hours k-business-open-hour k-business-close-hour)
                       (kind ?job): ?jk
                       (flip (table-match occupations job ?jk class-floor ?cf0) ?cf0 [k lower]): ?cf
                       (>= (cond
                             (case {@self class-situation [k upper]}  2)
                             (case {@self class-situation [k middle]} 1)
                             (case {@self class-situation [k lower]}  0)
                             (else -1)) (switch (kind ?cf)
                                          (on [k upper]  2)
                                          (on [k middle] 1)
                                          (else 0)))
                       -{@self apply-for ?job /succ}))
            (effects (maintain-proposal {@self apply-for ?job} /quit-trying-on-fail))))))

    (try
      (belief -{@self apply-for ? /pres}
        (role ?board [k church-building] (select (score (near @self ?board)) (policy roulette unknown-last))
          (when (and (hours k-business-open-hour k-business-close-hour)
                     (>= (days-since-last <{@self read-job-board ?board /succ}>:@o) k-board-visit-days)))
          (effects (maintain-proposal {@self read-job-board ?board})))))

    (try
      (role -?church [k church-building])
      (when (and (hours k-business-open-hour k-business-close-hour)
                 -{@self find-building [k church-building] ? /fail}))
      (effects (maintain-proposal {@self find-building [k church-building] (current-exterior @self)})))))

; The hours a place of business keeps: errands to a board, an office or a counter are
; picked between them.
(define-const k-business-open-hour 8)

(define-const k-business-close-hour 17)

; Days between a job-seeker's readings of the parish job board.
(define-const k-board-visit-days 30)
