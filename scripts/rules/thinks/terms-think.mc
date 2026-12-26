; ----------------------------------------------------------------------------
; Terms, held (intenders/terms-intender.mc carries them out). Unmet, they lapse: an absence
; condition the moment it is false (lapse-terms), a presence one when its deadline passes and
; nothing has met it (lapse-unmet-terms). Standing terms never lapse by time.
; ----------------------------------------------------------------------------

(think lapse-terms
  (role ?hearer {@self terms ?hearer (consequence (none ?) ?outcome ?deadline)}:?terms
    (when (poll (not (eval (terms-condition ?terms)))))
    (effects (end-belief ?terms))))

(think lapse-unmet-terms
  (role ?hearer {@self terms ?hearer (consequence (every ?) ?outcome ?deadline)}:?terms
    (when (neq ?deadline @ongoing)
          (due (after ?deadline) 0 0)
          (poll (empty (eval (terms-condition ?terms)))))
    (effects (end-belief ?terms))))

; A man who demanded a payment sees the payment made, never what it counted out or what it was for:
; he knows his demand met by the coins he was handed, within the window, counted as he asked. His
; terms are met, and end.
(think learn-terms-paid
  (role ?victim {@self terms ?victim (consequence -{?victim pay @self <a-coin-pile ?count> /succ /(during ?window)} ?outcome ?deadline)}:?terms
    (when (and (any {@self receive ?victim /succ /(during ?window)}):?receive
               (any {@self pocket-coins ? /succ /(caused-by ?receive)}):?pocket-coins
               (matches ?pocket-coins.target <a-coin-pile ?count>)))
    (effects (end-belief ?terms))))

; The hearer judges terms told him by how they came out (judge-terms, funcs/terms.mc): kept when the
; outcome followed exactly when the condition held - he learned of the outcome when it was called for,
; or its time passed without it, k-terms-overdue-hours past the deadline, when it was not - else
; broken. Either way his copy ends. He learns of
; the outcome outcome by outcome: the maker naming his liaison to his face (learn-terms-exposed), the
; maker cutting him off, as he comes to know it (learn-terms-disinherited), a payment made him (learn-terms-repaid). Standing terms are judged by no one deadline.
(think learn-terms-exposed
  (lint-waive say-search)
  (role ?maker {?maker terms @self ?}
               {?maker terms @self (consequence ? {?maker expose @self} ?deadline)}:?terms
    (when (neq ?deadline @ongoing)
          {?maker SAY (msg {@you lover ?}) @self /past})
    (effects (judge-terms ?terms ?maker (terms-called-for ?terms)))))

(think learn-terms-disinherited
  (role ?maker {?maker terms @self ?}
               {?maker terms @self (consequence ? {?maker disinherit @self} ?deadline)}:?terms
    (when (neq ?deadline @ongoing)
          {?maker disinherit @self /ever})
    (effects (judge-terms ?terms ?maker (terms-called-for ?terms)))))

(think learn-terms-repaid
  (role ?maker {?maker terms @self ?}
               {?maker terms @self (consequence ? {?maker pay @self ?} ?deadline)}:?terms
    (when (neq ?deadline @ongoing)
          {?maker pay @self ? /succ /ever})
    (effects (judge-terms ?terms ?maker (terms-called-for ?terms)))))

(think judge-terms-overdue
  (role ?maker {?maker terms @self ?}
               {?maker terms @self (consequence ? ? ?deadline)}:?terms
    (when (neq ?deadline @ongoing)
          (due (after (terms-judged-at ?deadline)) 0 0))
    (effects (judge-terms ?terms ?maker (not (terms-called-for ?terms))))))
