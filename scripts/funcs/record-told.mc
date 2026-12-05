; record-told - the one place a told row is spelled (chronicle/told.mc): for each clause the line
; ?line, said for the intent ?intent to those ?audience reaches, tells or asks, one row; a line that
; says no clause (a greeting, most questions) one row telling @nothing.
(define-func record-told (?intent ?line ?audience)
  (bind (caused-by ?intent {? ? ?}) ?cause)
  (bind (cond (case (is-belief ?cause) ?cause.label) (else @nothing)) ?path)
  (bind (hearers-of ?audience) ?hearers)
  (bind (cond (case (empty ?hearers) @nothing) (else (nth 0 ?hearers))) ?listener)
  (bind (matches ?line (qs ?..)) ?asked)
  (bind (cond (case (is-object ?listener) (floor (* 100.0 (stance-band ?listener [k warmth])))) (else 0)) ?warmth)
  (bind (cond (case (is-object ?listener) (floor (* 100.0 (stance-band ?listener [k trust])))) (else 0)) ?trust)
  (bind (said-clauses ?line) ?clauses)
  (if (empty ?clauses)
      (then (write-chronicle told speaker @self listener ?listener said-for ?path told @nothing asked ?asked
                             warmth ?warmth trust ?trust)))
  (for-each ?clause ?clauses
    (write-chronicle told speaker @self listener ?listener said-for ?path told ?clause.label asked ?asked
                     warmth ?warmth trust ?trust)))
