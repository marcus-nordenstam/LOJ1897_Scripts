(define-description <duty-to-recruit ?who ?org>
  {?who duty-to ?org recruit-staff})

(define-description <duty-to-write-will ?who ?heir>
  {?who duty-to ?heir write-will})

(define-description <obliged-to-attend ?who ?occasion ?cause>
  {?who obligation {?who attend ?occasion} ?cause})

(define-description <obliged-to-worship ?who ?church>
  {?who obligation {?who attend-church-service} ?church})

(define-description <obliged-to-bury ?who ?corpse ?cause>
  {?who obligation {?who bury ?corpse} ?cause})

(define-description <obliged-to-report ?who ?crime ?cause>
  {?who obligation {?who report-crime ?crime} ?cause})

(define-description <intends-to-say ?who ?line ?whom>
  {?who intent {?who SAY ?line ?whom}})

(define-description <obliged-to-say ?who ?line ?whom ?cause>
  {?who obligation {?who SAY ?line ?whom} ?cause})

; <unburied ?corpse> - ?corpse's body is not yet in the ground.
(define-description <unburied ?corpse>
  {?corpse internment unburied})
