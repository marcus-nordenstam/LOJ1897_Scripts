; ----------------------------------------------------------------------------
; confess (intender) - THE CONFESSION (Merlin docs/plans/deception_plan.md, step 7, RULED 7.1 (a), Marcus
; 2026-12-01). A man who feels guilt for a crime of his, talking with someone who holds the core of it -
; his presence at its spot in its hour and a thing of his there (link-opportunity, link-means,
; funcs/links.mc) - knows that whatever he says now the thing is out, and his guilt decides: he intends
; to tell that man what he did. Only a line said for this intent tells the truth of a crime (the vet,
; funcs/utterance.mc, confessing); the cold man, who feels no guilt, has no such intent and clams up.
; ----------------------------------------------------------------------------

(intender confess
  (role ?crime {@self emotion [k guilt] ?crime}:?guilt
               (crime-act ?crime)
    (role ?talk {?talk participant @self}
      (role ?officer {?talk participant ?officer} (neq ?officer @self)
        (when (and (link-opportunity ?officer ?crime) (link-means ?officer ?crime)))
        (declare-utility want (* k-confession-utility (clamp (emotion-intensity ?guilt) 0.0 1.0)))
        (effects
          (maintain-intent {@self intent {@self SAY (msg /utterable [] ?crime) ?officer}} /caused_by ?guilt))))))

; What his guilt, felt whole, makes telling the man who holds the core of it worth.
(define-const k-confession-utility 300.0)
