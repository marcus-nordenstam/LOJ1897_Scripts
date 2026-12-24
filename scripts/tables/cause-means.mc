; What can have caused a death of each kind of violence (funcs/cases.mc, means-fits): a thing carrying
; the flag a row names, a thing of the kind it names, or, where it names human, the killer himself.
(define-table cause-means (fields cause means)
  (record stabbing    pierce)
  (record slashing    slash)
  (record beating     bludgeon)
  (record beating     human)
  (record gunshot     firearm)
  (record poisoning   toxin)
  (record smothering  human)
  (record suffocation human)
  (record drowning    human))

; What deed, done to a man, causes a death of each kind of violence: the cause a lethal action writes on the corpse
; (funcs/combat.mc kill-blow, act-cause) and the deed a witness tells that can have caused one (funcs/cases.mc,
; act-fits), by its label. A deed of no row - a kill, a hurt - says nothing of how.
(define-table cause-acts (fields cause act)
  (record beating     PUNCH)
  (record gunshot     SHOOT)
  (record suffocation STRANGLE))
