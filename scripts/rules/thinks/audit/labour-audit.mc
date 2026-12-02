; ----------------------------------------------------------------------------
; labour-audit - the cross-task expectations of the labour aspect. Each rule admits ONE
; pathological state that no single task can see from inside itself, and does nothing but
; count it: (expect @false ..) is one count per (rule, message) in the --lint-profile dump,
; rendered by merlin-lint as expectation-failed. No proposals, no beliefs written, and the
; whole file is skipped unparsed by a shipping build (audit). Each is judged on an event of one
; belief: the officer's duty, judged again each day while she holds it, or the act it is about.
; ----------------------------------------------------------------------------

; AN APPLICATION NO RUNG CAN ANSWER. Read from the OFFICER's side, because she is the one
; who can see it: she holds his application, has not answered it, and NEITHER rung that
; answers an applicant can admit him. The offer rung wants a seat promised to nobody; the
; rejection rung wants a seat somebody holds. A seat that is promised AND held by nobody
; satisfies neither, so he waits for ever - not because she is busy, but because nothing in
; the corpus can ever reach him. The promise is spent by an acceptance and by nothing else,
; so an offeree who never presents himself strands every later applicant behind him.
;
; NOT a waiting-time test. The rungs answer one man at a time by design, so a man waiting
; his turn is ordinary, and a calendar threshold measures hsim's cadence rather than the
; corpus: at one simulated day a month, sixty days is two days of the officer's working
; life. This admits the SHAPE that cannot resolve, whatever the clock says.
(audit audit-application-unanswerable
  (aspect labour)
  (on-begin {@self duty-to ?org recruit-staff}:?duty-to)
  (every-seconds 86400)
  (role ?p {?p apply-for ?job /succ}
    (when (and (substantial (any {?job org ?org}))
               (unsubstantial (any {@self draft-verdict ?p ?job /succ}))
               (unsubstantial (any {? job ?job}))
               (substantial (any {?job offered-to ?}))))
    (effects
      (debug-print "labour audit: ?p applied for ?job - promised to another and held by nobody, so no rung answers him")
      (expect @false "labour: an application no rung can answer - its seat is promised to another and held by nobody"))))

; HIRED AND NEVER WORKED. A job held thirty days with no day's work concluded SINCE the hire: the
; last work ended before the job began, or there was none. Judged once, thirty days on.
(audit audit-hired-never-worked
  (aspect labour)
  (on-begin {@self job ?job}:?held)
  (after-seconds 2592000)
  (bind (/ (seconds-between (time seconds) (start-time ?held)) 86400.0) ?held-days)
  (when (>= (days-since-last-float <{@self work ? /succ}>:@o) ?held-days))
  (effects
    (debug-print "labour audit: @self has held ?job ?held-days days and concluded no day's work since")
    (expect @false "labour: held a job a month or more and concluded no day's work since the hire")))

; OFFERS OUTSTANDING AGAINST OPEN SEATS, per org the officer recruits for. An offer is a
; letter in the post and no reservation, so more offers than seats is a policy, not a bug -
; the count is what the policy gets ruled on; the expectation names the day it is exceeded.
; Taken again each day she holds the duty.
(audit audit-offers-vs-seats
  (aspect labour)
  (on-begin {@self duty-to ?org recruit-staff}:?duty-to)
  (every-seconds 86400)
  (effects
    (bind 0 ?offers)
    (bind 0 ?open)
    (for-each ?job-of-org (every {? org ?org})
      (bind ?job-of-org.subject ?j)
      (if (and {?j job-id ?} -{? job ?j})
          (then (bind (+ ?open 1) ?open)
                (if {?j offered-to ?} (then (bind (+ ?offers 1) ?offers))))))
    (debug-print "labour audit: offers outstanding ?offers against open seats ?open")
    (expect (<= ?offers ?open) "labour: more offers outstanding than open seats")))

; TWO VERDICTS FOR ONE MAN ABOUT ONE SEAT. The officer answered the same application twice.
(audit audit-two-verdicts-one-man
  (aspect labour)
  (on-end {@self draft-verdict ?p ?job}:?draft-verdict)
  (when (>= (count (every {@self draft-verdict ?p ?job /succ})) 2))
  (effects (expect @false "labour: two verdicts drafted for one applicant about one seat")))

; TWO APPLICATIONS IN FLIGHT. pursue-get-job admits one at a time; a second means the lock
; or the /pres gate has failed.
(audit apply-for-audit-two-in-flight
  (aspect labour)
  (on-begin {@self apply-for ?}:?apply-for)
  (when (>= (count (every {@self apply-for ? /pres})) 2))
  (effects (expect @false "labour: two applications in flight at once")))
