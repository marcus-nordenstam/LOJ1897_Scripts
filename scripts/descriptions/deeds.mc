(define-description <ever-crime ?who ?victim>
  {?who (flag-labels reportable-crime) ?victim /ever})

(define-description <ever-stole ?who ?what>
  {?who steal ?what /ever})

(define-description <wrote ?who ?doc ?what>
  {?who WRITE ?doc ?what /succ})

(define-description <has-read ?who ?doc>
  {?who READ ?doc /succ})

(define-description <applied-for ?who ?job>
  {?who apply-for ?job /succ})

(define-description <invited ?host ?guest ?occasion>
  {?host invite-guest ?guest ?occasion /succ})

(define-description <walked-for ?who ?where ?cause>
  {?who WALK|RUN ?where /succ /(caused-by ?cause)})

(define-description <made-smalltalk ?who ?whom ?cause>
  {?who SAY (msg /smalltalk ?..) ?whom /succ /(caused-by ?cause)})

(define-description <ever-played ?who>
  {?who PLAY-GAME /ever})

(define-description <last-ate ?who ?what ?where>
  {?who EAT ?what ?where /past /most-recent})
