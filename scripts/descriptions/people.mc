(define-description <living-human ?who>
  {?who isa human, condition alive})

(define-description <held-alive ?who>
  {?who condition alive})

(define-description <a-human ?who>
  {?who isa human})

(define-description <a-woman ?who>
  {?who gender female})

(define-description <a-man ?who>
  {?who gender male})

(define-description <an-adult ?who>
  {?who age-band young-adult|middle-aged|mature|elderly})

(define-description <grown ?who>
  {?who age-band youth|young-adult|middle-aged|mature|elderly})

(define-description <an-infant ?who>
  {?who age-band infant})
