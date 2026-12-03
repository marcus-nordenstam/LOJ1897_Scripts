; ----------------------------------------------------------------------------
; Terms, held (intenders/terms-intender.mc carries them out). Unmet, they lapse: an absence
; condition the moment it is false (lapse-terms), a presence one when its deadline passes and
; nothing has met it (lapse-unmet-terms). Standing terms never lapse by time.
; ----------------------------------------------------------------------------

(think lapse-terms
  (role ?hearer {?hearer isa [k human]}
                {@self terms ?hearer (consequence (none ?) ?outcome ?deadline)}:?terms
    (when (not (eval (terms-condition ?terms))))
    (effects (end-belief ?terms))))

(think lapse-unmet-terms
  (role ?hearer {?hearer isa [k human]}
                {@self terms ?hearer (consequence (every ?) ?outcome ?deadline)}:?terms
    (when (neq ?deadline @ongoing)
          (due (after ?deadline) 0 0)
          (empty (eval (terms-condition ?terms))))
    (effects (end-belief ?terms))))

; A coercer never sees the victim's pay end: he knows he was paid by the coins he pocketed when
; the victim gave, within the threat's window.
(think learn-terms-paid
  (role ?victim {?victim isa [k human]}
                {@self terms ?victim (consequence -{?victim pay @self /succ /during ?window} ?outcome ?deadline)}
    (when (and (any {@self receive ?victim /succ /during ?window}):?receive
               {@self pocket-coins ? /succ /caused_by ?receive}
               -{?victim pay @self /succ /during ?window}))
    (effects
      (bind (time seconds) ?paid)
      (begin-belief {?victim pay @self /succ /i ?paid ?paid}))))
