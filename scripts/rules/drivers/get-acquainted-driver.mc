; ----------------------------------------------------------------------------
; get-acquainted-driver - a stranger his last reading of the room found (thinks/read-the-room-think.mc:
; inside a social activity, where it costs him nothing, while he is free, as he joins it, every twenty
; minutes and as a man joins his talk) - a man he is not acquainted with, whose name or work he does
; not know, and has not already tried today - is whom @self gets to know
; (tasks/get-acquainted-task.mc), one at a time. He sets out to only when he is still here
; (acquaint-here), no other man's hail already holds him (his own hail of @self is no other man's), and
; @self holds nobody busy (awaiting-acquaintance); once he has, he goes on while the man is here, still a
; stranger, no man he is averse to (averse-to), and talking with him or open to his hail.
; What he saw is what his own eyes took in; nobody is looked at afresh. Tried today: a man who turned his
; hail down (open-to-hail), or one a get-acquainted of his failed with; one only outbid is tried again.
; One who turned him down busy owes him a hail back (owe-hail-back, funcs/talk.mc), and while @self holds
; him busy he reads nobody in the room.
; ----------------------------------------------------------------------------

(driver get-acquainted-driver
  (belief {@self age ?age}
    (role ?other (bb-read-keys @self bbk-room-stranger)
                 (acquaint-here ?other)
                 (not (knows-name-job-interests ?other))
                 (not (acquaint-failed-today ?other))
                 (or (in-same-talk @self ?other) (open-to-hail ?other))
                 (initially -{@self acquaintance ?other})
                 (initially (not (awaiting-acquaintance)))
                 (initially (unsubstantial (sync-read hail ?other)))
      (belief (not (averse-to ?other)) (initially (may-talk-with ?age ?other)))
      (declare-utility want (below tell-gossip))
      (effects (maintain-proposal {@self get-acquainted ?other} /quit-trying-on-fail
                                  /(cost (pursuit-cost ?other)))))))

; (acquaint-here ?other) - ?other is where @self may get to know him: in @self's space, and in sight on
; his latest look. Both the setting out and the going on read it, so a man who walks over to a
; stranger keeps at it until the stranger leaves his sight or space.
(define-func acquaint-here (?other)
  (and (in-sight ?other) (spatial ?other space (spatial @self space))))

; (awaiting-acquaintance) - a man @self set out to get to know within k-acquaint-retry-days turned
; him down for what he had going, and @self holds him busy still (holds-busy, funcs/talk.mc).
(define-func awaiting-acquaintance ()
  (bind ?awaiting (substantial (any {@self get-acquainted ? /past} (where (and (bb-any @o.target bbk-acquaint-tried)
                       (holds-busy @o.target))))))
  ?awaiting)

; How long a get-acquainted that failed keeps @self from trying the man again.
(define-const k-acquaint-retry-days 1)

; (acquaint-failed-today ?other) - a get-acquainted of @self's with ?other failed within
; k-acquaint-retry-days.
(define-func acquaint-failed-today (?other)
  (bind ?tried (bb-read ?other bbk-acquaint-tried))
  (and (is-belief ?tried) (matches ?tried {@self get-acquainted ?other /fail /ever})))
