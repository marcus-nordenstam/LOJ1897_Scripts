; ----------------------------------------------------------------------------
; Threats, held. {@self threaten ?victim (consequence <condition> <outcome> <deadline>)} is the
; coercer's commitment: at the deadline, if its condition still holds in his mind (he has not
; seen it met), its outcome becomes his intent and the intent's pursuit carries it out
; (carry-out-threat). Seen met before then, it lapses (lapse-threat). Carried out, it is spent
; (reflexes/spent-threat.mc).
; ----------------------------------------------------------------------------

(think lapse-threat
  (role ?victim {?victim isa [k human]}
                {@self threaten ?victim (consequence ?condition ?outcome ?deadline)}:?threat
    (when (not (eval ?condition)))
    (effects (end-belief ?threat))))

; A coercer never sees the victim's pay end: he knows he was paid by the coins he pocketed when
; the victim gave, within the threat's window.
(think learn-threat-paid
  (role ?victim {?victim isa [k human]}
                {@self threaten ?victim (consequence -{?victim pay @self /succ /during ?told ?deadline} ?outcome ?deadline)}
    (when (and (any {@self receive ?victim /succ /during ?told ?deadline}):?receive
               {@self pocket-coins ? /succ /caused_by ?receive}
               -{?victim pay @self /succ /during ?told ?deadline}))
    (effects
      (bind (time seconds) ?paid)
      (begin-belief {?victim pay @self /succ /i ?paid ?paid}))))
