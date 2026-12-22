; ----------------------------------------------------------------------------
; tryst-lead-think - the man leads the tryst: his lover shares his building but they are not alone
; together (apart, or his spouse is in the room), so he picks a room he believes holds nobody but
; the two of them and puts it on her public board (boards/affair.mc) - the wink or the hand that
; says follow me. He keeps to the room he already named while it stays free, then to the one he is
; in, so she is not sent from room to room; tryst-slip-driver takes them both there.
; ----------------------------------------------------------------------------

(think tryst-lead-think
  (belief {@self age-band young-adult|middle-aged|mature|elderly}
              {@self gender male}
              {@self lover ?}
    (role ?paramour (spatial ?paramour co-located-building @self)
                    {?paramour isa human, condition alive}
                    {@self lover ?paramour}
                    -{@self spouse ?paramour}
                    (or (not (spatial ?paramour co-located @self)) (spouse-co-located))
      (role ?room (spatial (spatial @self building) rooms)
                  (not (spatial ?room contents human @self ?paramour))
                  (select (score (tryst-room-rank ?room ?paramour)) (policy argmax))
        (when (neq (bb-public-read ?paramour bbk-tryst) ?room))
        (effects (bb-public-write ?paramour bbk-tryst ?room))))))

; (tryst-room-rank ?room ?paramour) - how well the free room ?room suits @self's tryst with ?paramour:
; the room already on her board, then the room he is in, then any other.
(define-func tryst-room-rank (?room ?paramour)
  (cond (case (eq (bb-public-read ?paramour bbk-tryst) ?room) 3.0)
        (case (spatial @self space ?room) 2.0)
        (else 1.0)))
