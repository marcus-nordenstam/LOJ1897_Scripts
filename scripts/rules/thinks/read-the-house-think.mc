; ----------------------------------------------------------------------------
; read-the-house - in a house somebody lives in, @self takes stock, at the half-hour after the company in
; the room with him changes, of everyone he believes to be in its rooms, on his own board
; (bbk-house-present, boards/social.mc), written as what changed. The premises are one home, a unit or a
; building (place-holding). What reads it is thinks/pry-think.mc.
; ----------------------------------------------------------------------------

(think read-the-house
  (answer half-hourly)
  (belief (is-a (spatial @self building) residential-building)
    (bind ?space (spatial @self space))
    (bind ?company (spatial ?space contents human @self))
    (effects (read-the-house ?space ?company))))

(define-func read-the-house (?space ?company)
  (bind ?rth-present ?company)
  (for-each ?rth-room (spatial (place-holding ?space) rooms ?space)
    (bind ?rth-present (concat ?rth-present (spatial ?rth-room contents human @self))))
  (for-each ?rth-held (bb-read-keys @self bbk-house-present)
    (if (not (in-list ?rth-present ?rth-held)) (then (bb-clear-rec @self bbk-house-present ?rth-held))))
  (for-each ?rth-new ?rth-present
    (if (unsubstantial (bb-read-rec @self bbk-house-present ?rth-new /at))
        (then (bb-write-rec @self bbk-house-present ?rth-new /(at (time seconds)))))))
