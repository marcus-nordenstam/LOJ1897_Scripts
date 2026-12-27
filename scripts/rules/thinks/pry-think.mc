; A witness anywhere in the house (a servant on the stairs, a co-resident in the next room) who has
; about it a married host, at home, and an opposite-gender visitor, who is not, the host's spouse
; absent, accrues suspicion of the host - in the WITNESS's OWN mind only (single POV). No write into
; any other mind. The house is read whole, not one room, so a tryst behind a closed door is still
; witnessed by the household around it. Who is about is what @self last read there
; (thinks/read-the-house-think.mc). One visitor is enough to suspect a host.
(think pry
  (answer half-hourly)
  (cooldown 1 m try-once)
  (rng-stream incidents)
  (belief {@self age-band young-adult|middle-aged|mature|elderly}
    (role ?host (bb-read-keys @self bbk-house-present) <living-human ?host>
                (spatial ?host co-located-building @self) (at-home ?host)
                {?host spouse ?host-spouse, gender ?host-gender}
                (not (spatial ?host-spouse co-located-building @self))
      (role ?visitor (bb-read-keys @self bbk-house-present) <living-human ?visitor>
                     (spatial ?visitor co-located-building @self)
                     (!= ?visitor ?host)
                     (not (at-home ?visitor))
                     -{?visitor gender ?host-gender}
                     (select (policy first-match))
        (effects
          (feel-stance ?host trust (- 0.0 (* 0.4 (+ 1.0 (flip (< (stance-band ?host warmth) 0.0)
                                                                (- 0.0 (stance-band ?host warmth))
                                                                0.0))))))))))
