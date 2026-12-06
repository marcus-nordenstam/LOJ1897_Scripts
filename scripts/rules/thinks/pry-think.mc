
; A witness anywhere in the BUILDING (a servant on the stairs, a co-resident in the
; next room) who sees an opposite-gender visitor with a married host, the host's
; spouse absent from the house, accrues suspicion of the host - in the WITNESS's OWN
; mind only (single POV). No write into any other mind. Building-scoped (not room)
; so a tryst behind a closed door is still witnessed by the household around it.
; One visitor is enough to suspect a host, so each host is one activation.
(think pry
  (cooldown 1 m try-once)
  (rng-stream incidents)
  (belief {@self age-band [k young-adult|middle-aged|mature|elderly]}
    (role ?host {?host isa [k human], condition [k alive]} (spatial ?host co-located-building @self)
                {?host spouse ?host_spouse, gender ?host_gender}
                (!= ?host @self)
                (not (spatial ?host_spouse co-located-building @self))
      (role ?visitor {?visitor isa [k human], condition [k alive]} (spatial ?visitor co-located-building @self)
                     (!= ?visitor ?host)
                     (!= ?visitor @self)
                     (!= ?visitor ?host_spouse)
                     -{?visitor gender ?host_gender}
                     (select (policy first-match))
        (effects
          (feel-stance ?host [k trust] (- 0.0 (* 0.4 (+ 1.0 (flip (< (stance-band ?host [k warmth]) 0.0)
                                                                (- 0.0 (stance-band ?host [k warmth]))
                                                                0.0))))))))))
