; ----------------------------------------------------------------------------
; become-bearer (think) - a grown, decent man who sees a body not yet buried takes on bearing it to a church
; when his claim to is stronger than any on its board: one bearer to a body, one of the dead man's kin
; before anyone else. The bearer bears it (drivers/convey-corpse-driver.mc).
; ----------------------------------------------------------------------------

(think become-bearer
  (belief {@self politeness ?politeness}
          {@self age-band youth|young-adult|middle-aged|mature|elderly}
    (role ?corpse <dead ?corpse> <unburied ?corpse> (in-sight ?corpse)
      (bind ?claim (bearer-claim-of ?corpse))
      (belief (>= ?politeness k-bearer-politeness)
              (> ?claim (bearer-claim-held ?corpse)))
      (effects (bb-public-write ?corpse bbk-bearer @self)
               (bb-public-write ?corpse bbk-bearer-claim ?claim)))))

; (bearer-claim-of ?corpse) - @self's claim to bear ?corpse.
(define-func bearer-claim-of (?corpse)
  (flip (substantial (any {@self kinship ?corpse})) k-kin-bearer-claim k-bearer-claim))

; (bearer-claim-held ?corpse) - the claim ?corpse's bearer holds, 0 when it has none or @self knows him dead.
(define-func bearer-claim-held (?corpse)
  (bind ?held (bb-public-read ?corpse bbk-bearer-claim))
  (bind ?bearer (bb-public-read ?corpse bbk-bearer))
  (cond (case (unsubstantial ?held) 0)
        (case (and (substantial ?bearer) (substantial (any <dead ?bearer>))) 0)
        (else ?held)))

; How polite a man must be to bear a body, and how strong a claim to it anyone has, and the dead man's kin.
(define-const k-bearer-politeness 0.3)
(define-const k-bearer-claim 1)
(define-const k-kin-bearer-claim 2)
