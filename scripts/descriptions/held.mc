(define-description <holds-now ?who ?label ?what>
  {?who ?label ?what /pres})

(define-description <ever-held ?who ?label ?what>
  {?who ?label ?what /ever})

(define-description <ever-held-from ?who ?label ?what ?sources>
  {?who ?label ?what /ever /(sources ?sources)})
