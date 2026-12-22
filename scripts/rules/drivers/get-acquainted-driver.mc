; ----------------------------------------------------------------------------
; get-acquainted-driver - a stranger his last reading of the room found (thinks/read-the-room-think.mc:
; where it costs him nothing, while he is free, once every twenty minutes, and his talk as he joins it) - a
; man he is not acquainted with, whose name or work he does not know, and has not already tried today - is
; whom @self gets to know
; (tasks/get-acquainted-task.mc). One at a time: while he is getting to know a man, he goes on
; with him (drivers/go-on-acquainting-driver.mc) and sets out for nobody else; else he sets out to get to
; know one the reading found who is still here (acquaint-here): not a man he is averse
; to (averse-to), nor one another man's hail already holds - his own hail of @self is no other man's.
; What he saw is what his own eyes took in; nobody is looked at afresh. Tried today: a man who turned his
; hail down (open-to-hail), or one a get-acquainted of his failed with; one only outbid is tried again.
; One who turned him down busy owes him a hail back (owe-hail-back, funcs/talk.mc), and while @self holds
; him busy he reads nobody in the room (awaiting-acquaintance).
; ----------------------------------------------------------------------------

(driver get-acquainted-driver
  (cooldown 1 d try-until-succ)
  (belief {@self age ?age}
    (role ?other (bb-read-keys @self bbk-room-stranger)
                 (acquaint-here ?other)
                 -{@self acquaintance ?other}
                 (not (knows-name-job-interests ?other))
                 (not (acquaint-failed-today ?other))
                 (not (averse-to ?other))
                 (not (awaiting-acquaintance))
                 (unsubstantial (sync-read hail ?other))
                 (or (in-same-talk @self ?other) (open-to-hail ?other))
      (when (unsubstantial (any {@self get-acquainted ?})) (may-talk-with ?age ?other))
      (declare-utility want (below tell-gossip))
      (effects (maintain-proposal {@self get-acquainted ?other} /quit-trying-on-fail
                                  /(cost (pursuit-cost ?other)))))))

; How lately a man must have been seen to be one @self may set out to get to know.
(define-const k-acquaint-perceived-seconds 300)

; (acquaint-here ?other) - ?other is where @self may get to know him: in @self's space, seen within
; k-acquaint-perceived-seconds, and in sight on his latest look. Both the setting out and the going on
; read it, so a man who walks over to a stranger keeps at it until the stranger leaves his sight or space.
(define-func acquaint-here (?other)
  (bind @false ?here)
  (for-each ?seen (spatial (spatial @self space) contents human /perceived-within k-acquaint-perceived-seconds)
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
