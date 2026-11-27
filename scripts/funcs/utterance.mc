; (formulate-utterance ?draft ?listener) - [<line> <cost>]: the line @self says for the draft ?draft
; to ?listener, and what saying it costs what he holds at stake. Every draft is said as it is, at no cost.
(define-func formulate-utterance (?draft ?listener)
  [?draft 0])

(define-func vetted-line (?vetted)
  (nth 0 ?vetted))

(define-func vetted-cost (?vetted)
  (nth 1 ?vetted))
