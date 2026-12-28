; ----------------------------------------------------------------------------
; give-birth ?father - a woman at term bears ?father's child, names it, and makes it known to its
; father and to each of her other living children: she delivers (GIVE-BIRTH) the child who will
; live in her home, holds the child hers
; and ?father its father, christens it (CHRISTEN) and holds its name, and her pregnancy is over. The
; introductions are a decision made for her - one intent for the father and one per other child
; (drivers/introductions-driver.mc), with more utility than anything she has going. The child is kept under the task's own key, so a restart reads it
; back instead of delivering a second. Proposed by deliver-driver (drivers/births-driver.mc).
; ----------------------------------------------------------------------------

(task {@self give-birth ?father}:?give-birth
  (try-again-after 10 min)
  (belief-timeout 12 h)
  (tar ^human)
  (sequence
    ; She is brought to bed in her home's kitchen, where the household keeps its table, so the
    ; child is born where they will be together.
    (stage
      (role ?home {@self home ?home})
      (bind ?kitchen (spatial ?home room kitchen))
      (effects
        (if (and (not (bb-any ?give-birth bbk-child)) (not (spatial @self space ?kitchen)))
            (then (maintain-proposal {@self enter-room ?kitchen})))))
    (stage
      (effects
        (if (bb-any ?give-birth bbk-child)
            (then (bind ?child (bb-read ?give-birth bbk-child)))
            (else (maintain-proposal {@self GIVE-BIRTH ?home}:?GIVE-BIRTH
                    /(postlude (bind ?child (bb-read ?GIVE-BIRTH bbk-created))
                               (bb-write ?give-birth bbk-child ?child)))))))

    (stage
      (effects
        (bind ?bond (kin-label child ?child))
        (begin-belief {@self ?bond ?child})
        (bind ?fathered (kin-label parent ?father))
        (begin-belief {?child ?fathered ?father})))

    ; Its father's surname when she knows his name, else hers.
    (stage
      (bind ?family-name (flip (substantial (name ?father)) (name ?father) (name @self)))
      (effects
        (if (unsubstantial (name ?child))
            (then (maintain-proposal {@self CHRISTEN ?child ?family-name}:?CHRISTEN
                    /(postlude (begin-belief {?child name (bb-read ?CHRISTEN bbk-name)})))))))

    (stage
      (effects
        (for-each ?bore (every {@self child ?})
          (bind ?sibling ?bore.target)
          (if (and (neq ?sibling ?child) (unsubstantial (any <dead ?sibling>)))
              (then (begin-intent {@self intent {@self introduce ?child ?sibling}}
                                  /(utility crisis 1000)))))
        (if (unsubstantial (any <dead ?father>))
            (then (begin-intent {@self intent {@self introduce ?child ?father}}
                                /(utility crisis 1000))))
        (set-outcome ?give-birth /succ)))))
