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

; The hearer judges terms told him by how they came out (judge-terms, funcs/terms.mc): kept when the
; outcome followed exactly when the condition held - he learned of the outcome when it was called for,
; or its time passed without it, k-terms-overdue-hours past the deadline, when it was not - else
; broken. Either way his copy ends. He learns of
; the outcome outcome by outcome: the maker naming his liaison to his face (learn-terms-exposed), the
; maker telling him he is cut off (learn-terms-disinherited), a payment made him (learn-terms-repaid). Standing terms are judged by no one deadline.
(think learn-terms-exposed
  (lint-waive say-search)
  (role ?maker {?maker isa [k human]}
               {?maker terms @self (consequence ? {?maker expose @self} ?deadline)}:?terms
    (when (neq ?deadline @ongoing)
          {?maker SAY (msg {@you lover ?}) @self /past})
    (effects (judge-terms ?terms ?maker (terms-called-for ?terms)))))

(think learn-terms-disinherited
  (lint-waive say-search)
  (role ?maker {?maker isa [k human]}
               {?maker terms @self (consequence ? {?maker disinherit @self} ?deadline)}:?terms
    (when (neq ?deadline @ongoing)
          {?maker SAY (msg {@i disinherit @you}) @self /past})
    (effects (judge-terms ?terms ?maker (terms-called-for ?terms)))))

(think learn-terms-repaid
  (role ?maker {?maker isa [k human]}
               {?maker terms @self (consequence ? {?maker pay @self ?} ?deadline)}:?terms
    (when (neq ?deadline @ongoing)
          {?maker pay @self ? /succ /ever})
    (effects (judge-terms ?terms ?maker (terms-called-for ?terms)))))

(think judge-terms-overdue
  (role ?maker {?maker isa [k human]}
               {?maker terms @self (consequence ? ? ?deadline)}:?terms
    (when (neq ?deadline @ongoing)
          (due (after (terms-judged-at ?deadline)) 0 0))
    (effects (judge-terms ?terms ?maker (not (terms-called-for ?terms))))))
