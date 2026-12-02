; ----------------------------------------------------------------------------
; confess (intender) - THE CONFESSION (Merlin docs/plans/deception_plan.md, step 7, RULED Marcus
; 2026-12-01: 7.1 (a); to the player alone; weighed against the crime's own penalty). A man who feels
; guilt for a crime of his, talking with the player who holds the core of it - his presence at its spot in
; its hour and a thing of his there (link-opportunity, link-means, funcs/links.mc) - confesses when the
; burden he would set down (burden-carried, funcs/secrets.mc) outweighs what confessing still costs him:
; what the law brings on him for it (exposure-cost) as far as the player does not already hold the rest of
; it (cornered-share, funcs/utterance.mc). A theft and a murder set different bars for the same guilt; the
; cold man, who feels no guilt, carries nothing and never confesses. Only a line said for this intent tells
; the truth of a crime (confessing, funcs/utterance.mc). NPCs never hear it: the player alone, since a
; man who confesses to his friends would play the case for him.
; ----------------------------------------------------------------------------

(intender confess
  (belief ?guilt {@self emotion [k guilt] ?crime}:?guilt
    (role ?talk {?talk participant @self}
      (role ?player {?talk participant ?player} (is-player ?player)
        (when (crime-act ?crime)
              (poll (link-opportunity ?player ?crime))
              (poll (link-means ?player ?crime))
              (poll (> (burden-carried ?crime) (confession-cost ?crime ?player))))
        (declare-utility want (- (burden-carried ?crime) (confession-cost ?crime ?player)))
        (effects
          (maintain-intent {@self intent {@self SAY (msg /utterable [] ?crime) ?player}} /caused_by ?guilt))))))

; (confession-cost ?crime ?listener) - what confessing ?crime to ?listener still costs @self: what the
; law brings on him for it (exposure-cost) as far as ?listener does not hold it already - the share of
; the four links he holds is lost whatever is said.
(define-func confession-cost (?crime ?listener)
  (* (exposure-cost ?crime ?listener) (- 1.0 (cornered-share [?crime] ?listener))))
