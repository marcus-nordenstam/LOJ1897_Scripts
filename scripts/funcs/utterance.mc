; (formulate-utterance ?draft ?listener) - [<line> <cost>]: the line @self says for the draft ?draft
; to ?listener, and what saying it costs what he holds at stake. Every draft is said at no cost, naming
; each man in it as @self names him (with-name-forms), describing each place as he describes it to
; ?listener (with-descriptions, funcs/describe.mc), and in his own words (with-variation,
; funcs/variation.mc).
(define-func formulate-utterance (?draft ?listener)
  [(with-variation (with-descriptions (with-name-forms ?draft) ?listener)) 0])

; (with-name-forms ?draft) - ?draft carrying how @self names each man it names, in its name-forms rider:
; the man, his term of reference (term-of-reference, funcs/address.mc), and the word said after a title
; (name-after-title), @nothing when the term is no title.
(define-func with-name-forms (?draft)
  (bind [] ?forms)
  (for-each ?person (said-persons ?draft)
    (bind (term-of-reference ?person) ?term)
    (bind (cond (case (is-kind ?term) (name-after-title ?person ?term)) (else @nothing)) ?after)
    (bind (concat ?forms [[?person ?term ?after]]) ?forms))
  (cond (case (empty ?forms) ?draft)
        (else (set-msg-rider ?draft name-forms ?forms))))

(define-func vetted-line (?vetted)
  (nth 0 ?vetted))

(define-func vetted-cost (?vetted)
  (nth 1 ?vetted))
