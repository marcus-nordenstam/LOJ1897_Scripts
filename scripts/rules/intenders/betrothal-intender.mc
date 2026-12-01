; ----------------------------------------------------------------------------
; betrothal - the class-parity match: an unmarried man resolves to wed a woman of his class
; and age whom he fancies, an INTENT ({@self intent {@self wed ?bride}}) that stands until he is
; married. pursue-wed (drivers/wed-driver.mc) proposes to her, plans the wedding and weds.
; ----------------------------------------------------------------------------


(intender betrothal
  (cooldown 1 m try-once)
  (rng-stream marriages)

  ;; SELF-POV (telepathy purge CAT-3): @self the GROOM is the deliberator (the POV
  ;; NPC is bound, never enumerated; he uses a LIGHT @self template + inline gates -
  ;; the heavy unmarried_man template is for BINDING roles). He proposes to a bride
  ;; he KNOWS, judging her ONLY from his own knowledge: her repute / class as
  ;; banded in via the venue acquaintance channel, her chastity from the liaisons
  ;; HE has heard of ((count (every {?bride lover ? /ever})) - per-observer, never an
  ;; omniscient public reading), her availability as his own belief
  ;; ((any {?bride <label> ?}), permissive on the unknown).
  (belief {@self class-situation ?my-class}
              {@self age-band [k young-adult|middle-aged|mature|elderly]}
              {@self gender [k male]}
              -{@self spouse ?}
              -{@self repute [k scandalous]}
              -{@self repute [k disreputable]}
              {@self age-band ?peer_band}
    (role ?bride {?bride isa [k human], condition [k alive]}
                 {?bride gender [k female]}
                 {?bride age-band [k young-adult|middle-aged|mature|elderly]}
                 -{?bride spouse ?}
                 ;; Not already spoken-for (he avoids a woman he KNOWS is engaged or
                 ;; attached; a secret he has not heard does not stop the match).
                 (or -{?bride fiancee ?} {?bride fiancee @self})
                 (or -{@self fiancee ?} {@self fiancee ?bride})
                 {@self fancy|desire|crave ?bride}:?fancy
                 -{?bride lover ?}
                 ;; A fallen woman (divorced for adultery) is shut out absolutely.
                 -{?bride prototype [k fallen-woman]}
                 -{?bride repute [k scandalous]}
                 -{?bride repute [k disreputable]}
                 ;; (The chastity gate lives in (when) - per-observer, a count of the
                 ;; liaisons the groom himself has heard of; the (not (believes
                 ;; {?bride lover ?})) filter above already bars a known ONGOING lover.)
                 ;; Same class as the groom: the deliberating mind's belief that
                 ;; the bride's class-situation equals @self's own (dynamic-target
                 ;; shape-2, cacheable - like age-peers; NOT a cross-(target =)).
                 {?bride class-situation (any {@self class-situation}).target}
                 ;; Belief-pure perceived predicates - the near-age window and the
                 ;; blood-kin exclusion - stay role filters (cacheable), gating the
                 ;; bride candidate set directly. @self's band is bound in the @self
                 ;; role: an inline (any {@self age-band}).target does not resolve against
                 ;; the plural age-span belief.
                 {?bride age-span ?peer_band}
                 (none {@self (group-labels [k kin-group]) ?bride})

      ;; A lover of his own station keeps him out of the arranged market: such pairs wed
      ;; via love-match.
      (role -?lover [k human] {@self lover ?lover} {?lover class-situation ?my-class})

      ;; Only the non-cacheable gates stay live: the per-groom (chance) pacing and the
      ;; per-observer chastity count.
      (when (and (latch-eval (chance 0.0208))
                 ;; Not KNOWN to be disgraced: fewer than two liaisons the groom himself
                 ;; has heard of (per-observer chastity, any tense). A bride whose past he
                 ;; has not heard passes - the market gives the benefit of the doubt.
                 (< (count (every {?bride lover ? /ever})) 2)))

      (declare-utility want)
      (effects (maintain-intent {@self intent {@self wed ?bride}} /caused_by ?fancy)))))
