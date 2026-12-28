; ----------------------------------------------------------------------------
; deduce-exposed - a man threatened with exposure, faced with his liaison by one he kept it from, puts
; it down to the man who threatened him: that man exposed him. Nothing else tells him so; while nobody
; faces him with it he does not know it happened.
; ----------------------------------------------------------------------------

(think deduce-exposed
  (lint-waive say-search)
  (role ?maker {?maker terms @self (consequence ? {?maker expose @self} ?)}:?terms
    (role ?kept {?kept SAY (msg {@you lover ?partner}) @self /past}:?SAY
                {@self lover ?partner}:?affair
                (select (policy first-match))
      (belief (holds-item (concealed-from ?affair) ?kept)
              (> (start-time ?SAY) (start-time ?terms))
              -{?maker expose @self /ever})
      (effects (begin-belief {?maker expose @self /succ})))))
