; Every member of a household owes it his place at its table, a standing duty.
(think household-table
  (role ?household [k household] {@self member-of ?household}
    (effects (maintain-belief {@self duty-to ?household keep-table}))))
