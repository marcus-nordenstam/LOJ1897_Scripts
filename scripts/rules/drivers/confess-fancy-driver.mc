; ----------------------------------------------------------------------------
; confess-fancy-driver (driver) - the deliberation that grounds reciprocal courtship
; WITHOUT telepathy.
;
; THE PROBLEM: a love match needs MUTUAL fancy, but a suitor cannot read his
; beloved's heart. THE FIX: whoever fancies someone TELLS THEM - when they are
; together. This driver casts the pair, composes the message and begins the
; intent to SAY it to ?target (drivers/say-driver.mc pursues it), and hearing
; it delivers {@self fancy ?target} into ?target's
; mind, sourced to the spoken {@self SAY ...}. Now each suitor reads the OTHER
; side's fancy from his OWN belief (love-match / court / lovers gate on (believes
; {?beloved fancy @self})) - never a cross-mind read.
;
; PRIVATE by co-presence: ?target shares @self's location (the co-location role filter) - a confession needs
; the two together (and only carries to them and whoever else is in the room).
;
; `fancy` only forms opposite-sex (the crush-forms gate), so no gender filter is
; needed.
; ----------------------------------------------------------------------------


(driver confess-fancy-driver
  (cooldown 1 m try-until-succ)
  (rng-stream marriages)

  ; @self fancies someone and is free to court (cheap @self pre-gate; the
  ; specific pair is the ?target stance gate below).
  ; grown = marriageable-age; @self's own isa/condition (from any_human) are
  ; no-ops for the deliberating self, so drop them from the cached self-gate.
  (belief {@self age-band [k youth|young-adult|middle-aged|mature|elderly]}
              -{@self spouse ?}
              {@self fancy ?}
    ; ?target is the specific person @self is attracted to (attraction at least
    ; the `fancy` band - the same gate court / love-match read).
    (role ?target {?target isa [k human], condition [k alive]}
                  {?target age-band [k youth|young-adult|middle-aged|mature|elderly]}
                  {@self fancy|desire|crave ?target}
                  (spatial ?target co-located @self)

      ; Begun, not maintained: co-presence decides whether he says it, and once begun the line is
      ; said wherever the listener walks - the tell follows him, or fails if it cannot.
      (lint-waive begin-proposal)
      (declare-utility want)

      (effects
        (nl-utterable-msg "I fancy you"): ?msg
        (begin-intent {@self intent {@self SAY ?msg ?target}})))))
