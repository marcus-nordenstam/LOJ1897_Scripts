; ----------------------------------------------------------------------------
; Terms, held. {@self terms ?hearer (consequence <condition> <outcome> <deadline>)} is the
; maker's commitment: its outcome becomes his intent when its condition holds in his mind. The
; deadline is a told time, the condition met by its end. An absence -{..} is judged once it has
; passed (carry-out-terms); a presence (every {..}), the acts
; that meet it, as each happens, every one answered once (carry-out-met-terms). Unmet, terms
; lapse (thinks/terms-think.mc); carried out, they are spent (reflexes/spent-terms.mc), standing
; terms - an @ongoing deadline - excepted.
;
; The victim holds the same conditional, told him, and answers it (answer-threat-pay,
; comply-with-threat-wed): the demand inside its condition is what he can do to avoid the
; outcome. Its utility is authored here today; projecting the outcome's cost is a later step.
; ----------------------------------------------------------------------------

(intender carry-out-terms
  (cooldown 1 d try-until-succ)
  (role ?hearer {?hearer isa [k human], condition [k alive]}
                {@self terms ?hearer (consequence (none ?) ?outcome ?deadline)}:?terms
    (when (due (after ?deadline) 0 0)
          (eval (terms-condition ?terms)))
    (declare-utility want)
    (effects (maintain-intent {@self intent ?outcome} /caused_by ?terms))))

(intender carry-out-met-terms
  (role ?hearer {?hearer isa [k human], condition [k alive]}
                {@self terms ?hearer (consequence (every ?) ?outcome ?deadline)}:?terms
    (when (poll (unanswered-met (eval (terms-condition ?terms)) ?outcome):?met))
    (declare-utility want)
    (effects (maintain-intent {@self intent ?outcome} /caused_by ?terms ?met))))

; A daughter told she will be disinherited unless she weds the man her father chose resolves
; to wed him, caused by the threat.
(intender comply-with-threat-wed
  (role ?father {?father isa [k human], condition [k alive]}
                {?father terms @self (consequence -{@self wed ?groom /during ?window} ?outcome ?deadline)}:?threat
    (declare-utility obligation)
    (effects (maintain-intent {@self intent {@self wed ?groom}} /caused_by ?threat))))
