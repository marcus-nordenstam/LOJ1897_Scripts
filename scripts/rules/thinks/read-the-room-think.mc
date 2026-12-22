; ----------------------------------------------------------------------------
; read-the-room - THE THREEFOLD DESIGN for get-acquainted (Marcus 2026-12-22): the right situation,
; reading the situation, the drive on the reading's results. A man sets out to get to know a stranger
; only where it costs him nothing (impropriety: where it is done - tables/propriety.mc: a pub, an
; occasion, his work - or anywhere, when nothing holds him back) and while he is free - getting to know
; nobody, waiting on no man's hail back. There he reads the room once every k-read-room-seconds, and the
; talk the moment he joins one (thinks/read-the-talk-think.mc): the strangers in his talk, else those he
; has seen here within k-acquaint-perceived-seconds, whom he does not know and may meet. The reading goes on his own board (boards/social.mc), and get-acquainted-driver
; casts on it alone; anywhere else the reading is empty, and a room of men he knows costs nothing.
; ----------------------------------------------------------------------------

(think read-the-room
  (belief {@self age ?}
    (when (room-reading-stale))
    (effects (read-the-room))))

; How often @self reads the room: twenty minutes.
(define-const k-read-room-seconds 1200)

; (room-reading-stale) - what @self would read in the room now differs from his last reading. Asked
; once every k-read-room-seconds.
(define-func /recheck k-read-room-seconds room-reading-stale ()
  (bind (room-strangers) ?rr-now)
  (bind (bb-read-keys @self bbk-room-stranger) ?rr-held)
  (bind (neq (count ?rr-now) (count ?rr-held)) ?rr-stale)
  (for-each ?rr-stranger ?rr-now
    (if (not (in-list ?rr-held ?rr-stranger)) (then (bind @true ?rr-stale) (break))))
  ?rr-stale)

; (read-the-room) - @self writes down what he reads in the situation now (room-strangers), his last
; reading replaced.
(define-func read-the-room ()
  (bb-clear @self bbk-room-stranger)
  (for-each ?rd-stranger (room-strangers)
    (bb-write-rec @self bbk-room-stranger ?rd-stranger /(at (time seconds)))))

; (room-strangers) - the strangers @self finds worth getting to know where he is, nearest first: in a
; talk, those in it; else those he has seen here within k-acquaint-perceived-seconds. None unless getting
; acquainted costs him nothing here (impropriety: it is done here, or nothing holds him back), he is
; getting to know nobody, and he waits on no man's hail back.
(define-func room-strangers ()
  (bind [] ?rs-found)
  (bind (what-talk @self) ?rs-talk)
  (if (and (= (impropriety get-acquainted) 0.0) (unsubstantial (any {@self get-acquainted ?}))
           (not (awaiting-acquaintance)))
      (then
        (for-each ?rs-other (flip (substantial ?rs-talk) (talk-participants ?rs-talk)
                                  (spatial (spatial @self space) contents human /nearest
                                           /perceived-within k-acquaint-perceived-seconds))
          (if (and (neq ?rs-other @self) (unsubstantial (any {@self acquaintance ?rs-other}))
                   (not (knows-name-job-interests ?rs-other)) (not (acquaint-failed-today ?rs-other))
                   (not (averse-to ?rs-other)))
              (then (bind (concat ?rs-found [?rs-other]) ?rs-found))))))
  ?rs-found)
