; ----------------------------------------------------------------------------
; read-the-room - THE THREEFOLD DESIGN for the social drives: the right situation, reading the situation, the drive on the reading's results. A man reads
; the room only while he takes part in a social activity ((.flags social): a talk, an occasion, a shift,
; impromptu socializing), the first time in each and then once every k-read-room-seconds. One reading
; writes onto his own board (boards/social.mc) what changed in it: the strangers worth getting to know
; (get-acquainted-driver) and those in his talk he fancies (flirt-fancy-driver). Anywhere else nothing
; is read. A friend is noticed wherever he is met (thinks/notice-friend-think.mc).
; ----------------------------------------------------------------------------

(think read-the-room
  (role ?activity (or {@self take-part|attend ?activity} {?activity participant @self})
                  (has-flag ?activity social)
    (bind ?read-at (last-reading ?activity))
    (when (or (unsubstantial ?read-at) (>= (elapsed /seconds ?read-at) k-read-room-seconds)))
    (effects (read-the-room))))

; How often @self reads the room: twenty minutes.
(define-const k-read-room-seconds 1200)

; How lately a man must have been seen to be one @self may set out to get to know.
(define-const k-acquaint-perceived-seconds 300)

; (last-reading ?activity) - when @self last read the room of ?activity, @nothing when he has not since he
; took part in it or since a man joined it, a talk.
(define-func last-reading (?activity)
  (bind ?read-at (bb-read-rec @self bbk-room-read ?activity /at))
  (flip (and (substantial ?read-at)
             (unsubstantial (any {?activity participant ?} (where (not (happened-since ?read-at @o))))))
        ?read-at @nothing))

; (read-the-room) - @self reads the situation now: the men in his talk and those he has seen here within
; k-acquaint-perceived-seconds. Each finding is written as what changed: a man no longer found is
; cleared, one newly found written, one still found left as he was; and every social activity he takes
; part in is noted as read now.
(define-func read-the-room ()
  (bind ?rr-talk (what-talk @self))
  (bind ?rr-talkers (flip (substantial ?rr-talk) (talk-participants ?rr-talk) []))
  (bind ?rr-seen (spatial (spatial @self space) contents human /nearest /perceived-within k-acquaint-perceived-seconds))
  (bind ?rr-strangers (room-strangers (flip (substantial ?rr-talk) ?rr-talkers ?rr-seen)))
  (for-each ?rr-held (bb-read-keys @self bbk-room-stranger)
    (if (not (in-list ?rr-strangers ?rr-held)) (then (bb-clear-rec @self bbk-room-stranger ?rr-held))))
  (for-each ?rr-new ?rr-strangers
    (if (unsubstantial (bb-read-rec @self bbk-room-stranger ?rr-new /at))
        (then (bb-write-rec @self bbk-room-stranger ?rr-new /(at (time seconds))))))
  (bind ?rr-fancies (fancies-in ?rr-talkers))
  (for-each ?rr-held (bb-read-keys @self bbk-room-fancy)
    (if (not (in-list ?rr-fancies ?rr-held)) (then (bb-clear-rec @self bbk-room-fancy ?rr-held))))
  (for-each ?rr-new ?rr-fancies
    (if (unsubstantial (bb-read-rec @self bbk-room-fancy ?rr-new /at))
        (then (bb-write-rec @self bbk-room-fancy ?rr-new /(at (time seconds))))))
  (bb-clear @self bbk-room-read)
  (for-each ?rr-activity (taking-part)
    (if (has-flag ?rr-activity social)
        (then (bb-write-rec @self bbk-room-read ?rr-activity /(at (time seconds)))))))

; (room-strangers ?men) - of ?men, nearest first, the strangers @self finds worth getting to know: none
; unless getting acquainted costs him nothing here (impropriety: it is done here, or nothing holds him
; back) and he waits on no man's hail back. While he is getting to know a man, it is that man alone.
(define-func room-strangers (?men)
  (bind ?rs-found [])
  (bind ?rs-now (any {@self get-acquainted ?}))
  (cond
    (case (is-belief ?rs-now) (bind ?rs-found [?rs-now.target]))
    (case (and (= (impropriety get-acquainted) 0.0) (not (awaiting-acquaintance)))
      (for-each ?rs-other ?men
        (if (and (neq ?rs-other @self) (unsubstantial (any {@self acquaintance ?rs-other}))
                 (not (knows-name-job-interests ?rs-other)) (not (acquaint-failed-today ?rs-other))
                 (not (averse-to ?rs-other)) (not (in-list ?rs-found ?rs-other)))
            (then (bind ?rs-found (concat ?rs-found [?rs-other])))))))
  ?rs-found)

; (fancies-in ?talkers) - of the men in @self's talk, those he fancies, desires or craves.
(define-func fancies-in (?talkers)
  (bind ?fi-found [])
  (for-each ?fi-other ?talkers
    (if (and (neq ?fi-other @self) (substantial (any {@self fancy|desire|crave ?fi-other})))
        (then (bind ?fi-found (concat ?fi-found [?fi-other])))))
  ?fi-found)
