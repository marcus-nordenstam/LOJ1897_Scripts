; record-told - the one place a told row is spelled (chronicle/told.mc): for each content relation the line
; ?line, said for the intent ?intent to those ?audience reaches, tells or asks, one row; a line that
; says no content relation (a greeting, most questions) one row telling @nothing.
(define-func (record-told ?intent ?line ?audience)
  (bind ?cause (caused-by ?intent {? ? ?}))
  (bind ?path (cond (case (is-belief ?cause) ?cause.label) (else @nothing)))
  (bind ?hearers (hearers-of ?audience))
  (bind ?listener (cond (case (empty ?hearers) @nothing) (else (nth 0 ?hearers))))
  (bind ?asked (matches ?line (qs ?..)))
  (bind ?warmth (cond (case (is-object ?listener) (floor (* 100.0 (stance-band ?listener warmth)))) (else 0)))
  (bind ?trust (cond (case (is-object ?listener) (floor (* 100.0 (stance-band ?listener trust)))) (else 0)))
  (bind ?content-relations (said-content-relations ?line))
  (if (empty ?content-relations)
      (then (write-chronicle told speaker @self listener ?listener said-for ?path told @nothing asked ?asked
                             warmth ?warmth trust ?trust)))
  (for-each ?content-relation ?content-relations
    (write-chronicle told speaker @self listener ?listener said-for ?path told ?content-relation.label asked ?asked
                     warmth ?warmth trust ?trust)))
