; What can have caused a death of each kind of violence (funcs/cases.mc, means-fits): a thing carrying
; the flag a row names, a thing of the kind it names, or, where it names [k human], the killer himself.
(define-table cause_means (fields cause means)
  (record [k stabbing]    pierce)
  (record [k slashing]    slash)
  (record [k beating]     bludgeon)
  (record [k beating]     [k human])
  (record [k gunshot]     [k firearm])
  (record [k poisoning]   [k toxin])
  (record [k smothering]  [k human])
  (record [k suffocation] [k human])
  (record [k drowning]    [k human]))
