; ----------------------------------------------------------------------------
; Terms, held. {@self terms ?hearer (consequence <condition> <outcome> <deadline>)} is the
; maker's commitment: its outcome becomes his intent when its condition holds in his mind. The
; deadline is a told time, the condition met by its end. An absence -{..} is judged once it has
; passed (carry-out-terms); a presence (every {..}), the acts
; that meet it, as each happens, every one answered once (carry-out-met-terms). Unmet, terms
; lapse (thinks/terms-think.mc); carried out, they are spent (reflexes/spent-terms.mc), standing
; terms - an @ongoing deadline - excepted. Carrying them out is an undertaking he committed himself
; to when he spoke, an errand: a chat with the man on the way does not put it off.
;
; The hearer holds the same conditional, told him, and judges it as a man judges an ultimatum: what
; the outcome would bring on him, as surely as he believes the maker (terms-weight, funcs/terms.mc),
; against what meeting the demand inside its condition costs him. When the outcome weighs more he
; complies - the demand becomes his intent, caused by the terms, pressing more as the deadline nears,
; so he plays for time while it is far (comply-with-terms-pay); when it weighs less he refuses, and
; lets the outcome come.
; ----------------------------------------------------------------------------

(intender carry-out-terms
  (cooldown 1 d try-until-succ)
  (role ?hearer {?hearer isa [k human], condition [k alive]}
                {@self terms ?hearer (consequence (none ?) ?outcome ?deadline)}:?terms
    (when (due (after ?deadline) 0 0)
          (eval (terms-condition ?terms)))
    (declare-utility errand)
    (effects (maintain-intent {@self intent ?outcome} /caused_by ?terms))))

(intender carry-out-met-terms
  (role ?hearer {?hearer isa [k human], condition [k alive]}
                {@self terms ?hearer (consequence (every ?) ?outcome ?deadline)}:?terms
    (when (poll (unanswered-met (eval (terms-condition ?terms)) ?outcome):?met))
    (declare-utility errand)
    (effects (maintain-intent {@self intent ?outcome} /caused_by ?terms ?met))))

; A man told to pay by a deadline pays, while it has not passed, if what the maker threatens weighs more
; with him than the coins.
(intender comply-with-terms-pay
  (role ?maker {?maker isa [k human], condition [k alive]}
               {?maker terms @self (consequence -{@self pay ?maker /succ /during ?window} ?outcome ?deadline)}:?terms
    (when (not (due (after ?deadline) 0 0))
          (eval (terms-condition ?terms))
          (> (terms-weight ?maker ?outcome) (money-cost-util (carrying-cash-pile-count @self) k-blackmail-coins)))
    (declare-utility errand)
    (declare-urgency (urgency-ramp (deadline-end ?deadline) k-terms-lead-hours k-terms-urgency-floor))
    (effects (maintain-intent {@self intent {@self pay ?maker k-blackmail-coins}} /caused_by ?terms))))

; A daughter told she will be disinherited unless she weds the man her father chose resolves
; to wed him, caused by the threat.
(intender comply-with-threat-wed
  (role ?father {?father isa [k human], condition [k alive]}
                {?father terms @self (consequence -{@self wed ?groom /during ?window} ?outcome ?deadline)}:?threat
    (declare-utility obligation)
    (effects (maintain-intent {@self intent {@self wed ?groom}} /caused_by ?threat))))
