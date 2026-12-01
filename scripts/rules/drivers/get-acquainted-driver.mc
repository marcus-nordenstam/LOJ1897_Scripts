; ----------------------------------------------------------------------------
; get-acquainted-driver - a man @self holds in no bond is here, or in a talk with him, and @self does
; not know his name or what he does: @self gets to know him (tasks/get-acquainted-task.mc). Where that
; is done is the setting's (tables/propriety.mc): in a pub, at a social occasion, at work, and as a
; breach anywhere else. One at a time: the man he is talking with or already getting to know, else the
; nearest - a crowd is met one face after another, and nobody is dropped for one who stepped nearer.
; Only a man open to his hail (open-to-hail): one who
; turned his hail down is let be while he is in a talk; one another man is hailing waits his turn in
; the task's own claim. Seen to start, he need not stay in sight while @self walks to him.
; ----------------------------------------------------------------------------

(driver get-acquainted-driver
  (cooldown 1 d try-until-succ)
  (belief {@self age ?age}
    (role ?other (acquaint-candidates)
                 {?other isa [k human], condition [k alive]}
                 (neq ?other @self)
                 -{@self (closeness-labels acquaintance) ?other}
                 (or (in-same-talk @self ?other)
                     (and (or (and (spatial ?other co-located @self) (visible ?other))
                              {@self get-acquainted ?other})
                          (open-to-hail ?other)))
                 (not (knows-name-and-job ?other))
                 (select (score (acquaint-pick ?other)) (policy argmax unknown-last))
      (when (may-talk-with ?age ?other))
      (declare-utility want (below tell-gossip))
      (effects (maintain-proposal {@self get-acquainted ?other} /quit-trying-on-fail
                                  [/cost (pursuit-cost ?other)])))))

; What a man @self is talking with or already getting to know scores, above any proximity weight
; (near, funcs/venue.mc, tops at 1.1).
(define-const k-acquaint-pick-held 2.0)

; (acquaint-pick ?other) - how keen @self is to get to know ?other before the rest.
(define-func acquaint-pick (?other)
  (if (or (in-same-talk @self ?other) (substantial (any {@self get-acquainted ?other})))
      (then k-acquaint-pick-held)
      (else (near @self ?other))))

; (acquaint-candidates) - the men @self might get to know now: those in the space he is in, and any he
; is already getting to know, wherever they went.
(define-func acquaint-candidates ()
  (bind (spatial (spatial @self space) contents [k human]) ?here)
  (for-each ?get-acquainted (every {@self get-acquainted ?})
    (bind (concat ?here ?get-acquainted.target) ?here))
  ?here)
