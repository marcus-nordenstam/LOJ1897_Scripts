; ----------------------------------------------------------------------------
; bereaved - a man who grieves one whose death he has learned of (feel-for-misfortune, reflexes/
; reactions-reflex.mc: grief is his own feeling, never the death's) goes to the body while it lies unburied,
; whatever else he is doing: a crisis, so a father told at a wedding that his daughter is dead leaves it
; for her. He goes once: reaching her, or finding he cannot, ends it, as does learning she is buried.
; ----------------------------------------------------------------------------

(driver bereaved-driver
  (role ?dead {?dead condition [k dead]}:?death -{?dead internment [k buried]}
    (belief ?grief {@self emotion [k grief] ?dead /caused_by ?death}:?grief
            -{@self go-to ?dead ? /succ /ever /caused_by ?grief}
            -{@self go-to ?dead ? /fail /ever /caused_by ?grief}
      (declare-utility crisis)
      (effects (maintain-proposal {@self go-to ?dead [k reach]} /caused_by ?grief)))))
