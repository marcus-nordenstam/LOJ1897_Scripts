; ----------------------------------------------------------------------------
; notice-friend (think) - the friends about @self whom he may talk with and is not averse to, on his own
; board (bbk-room-friend, boards/social.mc) while each is in a talk with him, or in sight and open to his
; hail: what catch-up and
; tell-gossip drive on. A friend is noticed wherever he is met, inside a social activity or in the street,
; where the reading of the room (thinks/read-the-room-think.mc) reads nobody.
; ----------------------------------------------------------------------------

(think notice-friend
  (belief {@self age ?age}
    (for-each-role ?friend {@self friend ?friend} <living-human ?friend>
                           (or (in-sight ?friend) (in-same-talk @self ?friend))
                           (may-talk-with ?age ?friend)
                           (top k-friends-noticed (score (stance ?friend warmth)))
      (belief (not (averse-to ?friend))
              (or (in-same-talk @self ?friend) (open-to-hail ?friend)))
      (effects (bb-write-rec @self bbk-room-friend ?friend /(at (time seconds))))
      (cease (bb-clear-rec @self bbk-room-friend ?friend)))))

; The most friends one man notices about him at once.
(define-const k-friends-noticed 8)
