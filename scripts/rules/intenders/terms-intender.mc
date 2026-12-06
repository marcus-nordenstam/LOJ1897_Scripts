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
; The hearer LIVES UNDER the terms told him for as long as they stand (live-under-terms): each day,
; and whenever what moves the balance moves - his trust in the maker, his coins, how much he wants
; the act - he weighs what the outcome would bring on him, as surely as he believes the maker
; (terms-weight, funcs/terms.mc), against what complying costs him. The condition's polarity says
; what complying is. A demand, -{@self X}: while the outcome weighs more than doing X costs
; (compliance-cost), X is his intent, caused by the terms, pressing more as the deadline nears, so
; he plays for time while it is far; else he refuses and lets the outcome come. A man who misses the
; deadline still means to comply while the terms stand - a delay, an honest mistake. A prohibition,
; {@self X}: while the outcome weighs more than he wants X (act-want), he holds back from it,
; {@self forgo X}, and no driver pursues an intent to X; once that lapses - the terms lapse, the maker
; dies, or he comes to want X more - the intent he kept goes ahead.
; ----------------------------------------------------------------------------

(intender carry-out-terms
  (cooldown 1 d try-until-succ)
  (role ?hearer {@self terms ?hearer (consequence (none ?) ?outcome ?deadline)}:?terms
                -{?hearer condition [k dead]}
    (when (due (after ?deadline) 0 0)
          (eval (terms-condition ?terms)))
    (declare-utility errand)
    (effects (maintain-intent {@self intent ?outcome} /caused_by ?terms))))

(intender carry-out-met-terms
  (role ?hearer {@self terms ?hearer (consequence (every ?) ?outcome ?deadline)}:?terms
                -{?hearer condition [k dead]}
    (when (poll (unanswered-met (eval (terms-condition ?terms)) ?outcome):?met))
    (declare-utility errand)
    (effects (maintain-intent {@self intent ?outcome} /caused_by ?terms ?met))))

(intender live-under-terms
  (cooldown 1 d try-once)
  (role ?maker {?maker terms @self ?}
               {?maker terms @self (consequence ? ?outcome ?deadline)}:?terms
               -{?maker condition [k dead]}
    (and
      (try
        (when (> (terms-weight ?maker ?outcome) (compliance-cost (terms-act ?terms)))
              (poll (terms-demand ?terms)
                    (eval (terms-condition ?terms))
                    (> (terms-weight ?maker ?outcome) (compliance-cost (terms-act ?terms)))))
        (declare-utility errand)
        (declare-urgency (urgency-ramp (deadline-end ?deadline) k-terms-lead-hours k-terms-urgency-floor))
        (effects (maintain-intent {@self intent (terms-act ?terms)} /caused_by ?terms)))
      (try
        (when (not (due (after ?deadline) 0 0))
              (> (terms-weight ?maker ?outcome) (act-want (terms-act ?terms)))
              (poll (not (terms-demand ?terms))
                    (> (terms-weight ?maker ?outcome) (act-want (terms-act ?terms)))))
        (declare-utility errand)
        (effects (maintain-belief {@self forgo (terms-condition-act ?terms) /caused_by ?terms}))))))
