; ----------------------------------------------------------------------------
; affair-consummate (hot think) - (a) TAKING the opportunity to consummate an
; affair whenever the two lovers can be ALONE together, however they came to share a
; building: an engineered tryst (affair_rendezvous), co-attending an occasion, a
; shared workplace, or a live-in staff paramour under the same roof.
;
; Two rungs, the seek -> act shape of a fight:
;   tryst-slip-driver     - a lover is in my BUILDING but we are not yet privately together
;                    (apart, or together with the spouse in the room). Go to the vacant
;                    room the man picked and put on the woman's board (tryst-lead-think):
;                    he leads, she follows, and each waits there once in it. This is the
;                    missing step: the household all clusters in the entrance room, so
;                    privacy must be SOUGHT.
;   affair-consummate-driver - alone in a room with the lover (no spouse present) -> the
;                    durative HAVE-SEX-WITH act (consummate_action.mc, ~45 min), whose
;                    running holds them there long enough to land and to be caught.
;
; A per-day cooldown keeps one co-presence bout to a single tryst. Utility 95 clears
; the routine aspects (work 80, meals ~85) - lovers break away for it - but sits below
; the sleep-emergency / fight bands.
; ----------------------------------------------------------------------------


; SEEK: a lover shares my building but we are not yet alone together. Go to the room
; the man named on her board (thinks/tryst-lead-think.mc) - he leads, she follows - and
; wait there once in it. Fire while apart, OR while together with the spouse in the room
; (the cue to peel away).
(driver tryst-slip-driver
  (cooldown 1 d try-once)
  (belief {@self age-band young-adult|middle-aged|mature|elderly}
              {@self lover ?}
    (role ?paramour (spatial ?paramour co-located-building @self)
                    {?paramour isa human, condition alive}
                    {@self lover ?paramour}
                    -{@self spouse ?paramour}
                    (or (not (spatial ?paramour co-located @self)) (spouse-co-located))
      (role ?room (spatial (spatial @self building) rooms)
                  (not (spatial @self space ?room))
        (when (eq (tryst-room ?paramour) ?room))
        (declare-utility want always-pick)
        (effects (maintain-proposal {@self enter-room ?room}))))))

; (tryst-room ?paramour) - the room the man named for @self's tryst with ?paramour, on the woman's board.
(define-func tryst-room (?paramour)
  (bb-public-read (flip (substantial (any {@self gender male})) ?paramour @self) bbk-tryst))

; ACT: alone in a room with the lover -> consummate. ?paramour is a live third-party
; lover @self BELIEVES shares his room (the location co-location role filter).
(driver affair-consummate-driver
  (cooldown 1 d try-once)
  (belief {@self age-band young-adult|middle-aged|mature|elderly}
              {@self lover ?}
    (role ?paramour (spatial ?paramour co-located @self /env)
                    {?paramour isa human, condition alive}
                    {@self lover ?paramour}
                    -{@self spouse ?paramour}
      ; Discretion: not in the same ROOM as the wronged spouse; an unmarried cheater has
      ; none, so the gate passes them through.
      (when (not (spouse-co-located)))
      (declare-utility want always-pick)
      (effects
        (maintain-proposal {@self HAVE-SEX-WITH ?paramour})))))

; Is the deliberator's spouse in the room with him? The unmarried have none to be.
(define-func spouse-co-located ()
  (any {@self spouse ?spouse=@nothing})
  (and (substantial ?spouse) (spatial ?spouse co-located @self)))
