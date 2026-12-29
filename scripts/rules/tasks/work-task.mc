; ----------------------------------------------------------------------------
; work ?wp - the day's WORK task (a bodyless umbrella, never an action), spawned by
; day-work (drivers/work-attendance-driver.mc) on the shift. Its running requirement (at-place,
; funcs/preconditions.mc) takes him to the workplace and holds him within its premises while it runs;
; its tries fan the shift into the held duties' tasks.
;
; IT IS HIS SHIFT'S OWN ACT: the worker's primary act (the shift's (.primary ..)), a role he holds from its
; start to its end, its driver naming the shift (job-shift, funcs/shifts.mc). A co-worker and a customer in the shift's venue
; take part in it too, so a talk begun by a hail between them is started within it, and never competes
; with his work (funcs/activities.mc).
;
; THE CONDITION THE TASK RUNS UNDER is its own and not any proposer's: while the shift is on
; or about to be. The job, its org and the shift window sit on the SPINE, where every rung
; reads them - the ?job role is CONSTRAINED to the job whose org's workplace IS ?wp (an actor
; holds plural jobs by design). The moment the window stops holding the task stops firing,
; and the (cease ..) is where it says what that meant: the day's work concluded.
;
;   a shop's counter    : behind it he stands, and serves who buys (serve-customer-task.mc).
;   spawn_recruit_staff : while the wage book shows an open staff line, or a notice of the
;                         org's still stands, begin the held recruit-staff duty performance
;                         (one drive at a time). The round concludes every day, so this
;                         re-spawns it each workday for as long as either is true.
; ----------------------------------------------------------------------------

(task {@self work ?wp}:?work
  (try-again-after 1 h)
  (belief-timeout 10 h)
  (construed-act toil-act)
  (tar ^structure|^org|^space)
  (running-requirements (at-place ?wp))
  (init (if (is-object (act-activity ?work)) (then (take-role (act-activity ?work) worker))))
  (cease (leave-role worker))
  (role ?job {@self job ?job}
    (role ?org {?job org ?org}
               {?org workplace ?wp}
      (bind ?hours (initially (current-shift ?job)))
      (when (on-shift ?hours))
      (cease (if (not (on-shift ?hours))
                 (then (set-outcome ?work /succ))))
      (and
        ; a shop with a counter to stand behind -> behind it, whenever nothing else calls him from it.
        (try
          (role ?behind ^behind-the-counter (within-place ?behind ?wp)
            (belief (within-space @self ?wp) (not (within-space @self ?behind)))
            (declare-utility fallback)
            (effects (maintain-proposal {@self enter-room ?behind}))))
        ; a customer buying goods of a kind he keeps there -> served them, once a purchase.
        (try
          (role ?customer ^human {?customer buy ?kind}:?buying (spatial ?customer co-located @self)
            (role ?behind ^behind-the-counter (within-place ?behind ?wp)
              (belief (none {@self serve-customer ?customer ?kind /succ} (where (happened-since @o ?buying)))
                      (goods-to-serve ?kind ?behind))
              (declare-utility 2)
              (effects (maintain-proposal {@self serve-customer ?customer ?kind})))))
        (try
          (lock)
          (rng-stream employment)
          (role ?duty-org <duty-to-recruit @self ?duty-org>
                     -{?duty-org isa household}
                     {?duty-org record ?}
            ; The BOOK is the headcount - an empty worker cell is an open post - so nothing here
            ; consults a config table the officer has no way of knowing. The standing-notice leg
            ; is what brings him back to take a filled post's advert down.
            (role ?reg {?duty-org employee-register ?reg}
              ; A MAN AT THE COUNTER keeps the book open too: the duty that ended the minute the
              ; last seat filled left the applicants still standing there unanswered, and a man
              ; holding an offer with nobody keeping the book comes back every day (measured).
              (poll (or (table-match (attr ?reg writing) worker @nothing)
                        {?duty-org display-ad ?}
                        (substantial (any {? accept-job-offer ?}))))
              (effects
                       (maintain-proposal {@self recruit-staff ?duty-org})))))))))
