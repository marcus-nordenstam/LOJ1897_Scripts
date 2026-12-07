; ----------------------------------------------------------------------------
; get-acquainted-driver - the nearest stranger @self has seen within k-acquaint-perceived-seconds - a
; man he holds in no bond, whose name or work he does not know, and has not already tried today - is
; whom @self gets to know (tasks/get-acquainted-task.mc). Where that is done is the setting's
; (tables/propriety.mc): in a pub, at a social occasion, at work, and as a breach anywhere else. One at
; a time: a man he has set out to get to know he goes on getting to know while the man is still here,
; still a stranger, and talking with him or open to his hail - another man's hail of him he waits out, as his
; own hail does (sync, tasks/hail-task.mc); else he sets out to get to know the nearest here
; (acquaint-here), tested nearest first and no further than the first who will do: not a man he is
; averse to (averse-to), nor one another man's hail
; already holds - his own hail of @self is no other man's. What he saw is what his own eyes took in; nobody is looked at afresh. Tried today: a
; man who turned his hail down (open-to-hail), or one a get-acquainted of his failed with; one only
; outbid is tried again. One who turned him down busy owes him a hail back (owe-hail-back, funcs/talk.mc),
; and while @self holds him busy he waits for it rather than try the next stranger (awaiting-acquaintance).
; ----------------------------------------------------------------------------

(driver get-acquainted-driver
  (cooldown 1 d try-until-succ)
  (belief {@self age ?age}
    (preemptive-or
      (try
        (belief {@self get-acquainted ?stranger}:?get-acquainted
          (when (acquaint-here ?stranger) (not (knows-name-job-interests ?stranger)) (not (averse-to ?stranger))
                (or (in-same-talk @self ?stranger) (open-to-hail ?stranger)))
          (declare-utility want (below tell-gossip))
          (effects (maintain-proposal {@self get-acquainted ?stranger} /quit-trying-on-fail
                                      [/cost (pursuit-cost ?stranger)]))))
      (try
        (when (unsubstantial (any {@self get-acquainted ?})) (poll (not (awaiting-acquaintance))))
        (role ?other (spatial (spatial @self space) contents [k human] /nearest
                              /perceived-within k-acquaint-perceived-seconds)
                     {?other isa [k human], condition [k alive]}
                     (neq ?other @self)
                     (acquaint-here ?other)
                     -{@self (labels-named-under [k acquaintance-ties]) ?other}
                     (not (knows-name-job-interests ?other))
                     (not (acquaint-failed-today ?other))
                     (not (averse-to ?other))
                     (unsubstantial (sync-read hail ?other))
                     (or (in-same-talk @self ?other) (open-to-hail ?other))
                     (select (policy first-match))
          (when (may-talk-with ?age ?other))
          (declare-utility want (below tell-gossip))
          (effects (maintain-proposal {@self get-acquainted ?other} /quit-trying-on-fail
                                      [/cost (pursuit-cost ?other)])))))))

; How lately a man must have been seen to be one @self may set out to get to know.
(define-const k-acquaint-perceived-seconds 300)

; (acquaint-here ?other) - ?other is where @self may get to know him: in @self's space, seen within
; k-acquaint-perceived-seconds, and in sight on his latest look. Both the setting out and the going on
; read it, so a man who walks over to a stranger keeps at it until the stranger leaves his sight or space.
(define-func acquaint-here (?other)
  (bind @false ?here)
  (for-each ?seen (spatial (spatial @self space) contents [k human] /perceived-within k-acquaint-perceived-seconds)
    (if (eq ?seen ?other)
        (then (bind @true ?here) (break))))
  (and ?here (in-sight ?other)))

; (awaiting-acquaintance) - a man @self set out to get to know within k-acquaint-retry-days turned
; him down for what he had going, and @self holds him busy still (holds-busy, funcs/talk.mc).
(define-func awaiting-acquaintance ()
  (bind @false ?awaiting)
  (for-each ?get-acquainted (every {@self get-acquainted ? /past})
    (if (and (< (elapsed /days ?get-acquainted) k-acquaint-retry-days)
             (holds-busy ?get-acquainted.target))
        (then (bind @true ?awaiting) (break))))
  ?awaiting)

; How long a get-acquainted that failed keeps @self from trying the man again.
(define-const k-acquaint-retry-days 1)

; (acquaint-failed-today ?other) - a get-acquainted of @self's with ?other failed within
; k-acquaint-retry-days.
(define-func acquaint-failed-today (?other)
  (bind @false ?failed)
  (for-each ?get-acquainted (every {@self get-acquainted ?other /fail /ever})
    (if (< (elapsed /days ?get-acquainted) k-acquaint-retry-days)
        (then (bind @true ?failed) (break))))
  ?failed)
