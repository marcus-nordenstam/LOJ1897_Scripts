; ----------------------------------------------------------------------------
; report - what a man reports of a crime (Merlin docs/plans/crime_report_plan.md 3.2), told to the
; player when the world has one, written for the record when it has none (tasks/report-crime-task.mc).
; Its content is what he holds and nothing else; how it is said is his voice's.
; ----------------------------------------------------------------------------

; (report-of ?focus) - the report @self makes of ?focus: his find of ?focus where he came on it, with
; the state he found it in, else the crime ?focus did to him. @nothing when he holds neither.
(define-func report-of (?focus)
  (bind (any {@self DISCOVER ?focus /ever}) ?find)
  (bind (any {?focus (flag-labels reportable-crime) @self /ever}) ?crime)
  (bind (clausify ?find) ?found)
  (bind (clausify (any {?focus condition ?})) ?state)
  (bind (clausify ?crime) ?done)
  (cond (case (substantial ?find) (msg /utterable ?found ?state))
        (case (substantial ?crime) (msg /utterable ?done))
        (else @nothing)))

; (report-told ?report ?listener) - @self takes ?listener to know every fact ?report says: a fact he
; holds no word of is untold.
(define-func report-told (?report ?listener)
  (bind @true ?told)
  (for-each ?fact (said-clauses ?report)
    (if (not (knows-of ?listener (clausify ?fact)))
        (then (bind @false ?told) (break))))
  ?told)
