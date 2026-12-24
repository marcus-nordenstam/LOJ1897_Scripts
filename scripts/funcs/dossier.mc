; ----------------------------------------------------------------------------
; dossier (define-func /dossier) - what a host's panel shows of @self, each [<heading> <value>]: his
; gender and age, the class he takes himself for and the job he holds, @nothing where he holds none.
; ----------------------------------------------------------------------------
(define-func /dossier dossier ()
  (any /most-substantial {@self class-situation ?class=@nothing})
  (any /most-substantial {@self job ?job=@nothing})
  [[gender (attr @self gender)] [age (attr @self age)] [class-situation ?class] [job ?job]])
