; What can have caused a death of each kind of violence (funcs/cases.mc, means-fits): a thing carrying
; the flag a row names, a thing of the kind it names, or, where it names human, the killer himself.
(define-table cause_means (fields cause means)
  (record stabbing    pierce)
  (record slashing    slash)
  (record beating     bludgeon)
  (record beating     human)
  (record gunshot     firearm)
  (record poisoning   toxin)
  (record smothering  human)
  (record suffocation human)
  (record drowning    human))
