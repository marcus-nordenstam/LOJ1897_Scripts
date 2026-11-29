; Every man defers to a law officer: he answers him what a man answers the police (the defers-to
; bond's police closeness). A crime behind him changes what he says, never whether he answers
; (Merlin docs/plans/deception_plan.md, "Every man takes up an officer's hail").
(think defer-to-law
  (role ?officer {?officer job [k law-officer]}
    (effects (maintain-belief {@self defers-to ?officer}))))
