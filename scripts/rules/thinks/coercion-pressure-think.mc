; ----------------------------------------------------------------------------
; coercion-pressure - the threatened man's own dread. While he holds a threat told him
; ({?coercer terms @self (consequence ..)}), he feels exposure-risk pressure toward the
; coercer, caused by the threat, its weight scaled by his class's stake; when the threat ends
; the pressure loses its cause and fades.
; ----------------------------------------------------------------------------

(think coercion-pressure
  (belief {@self class-situation ?class}
    (role ?coercer {?coercer isa [k human], condition [k alive]}
                   {?coercer terms @self ?}:?threat
      (effects
        (mint-pressure-caused [k exposure-risk] ?coercer (* 1440.0 (class-stake ?class)) ?threat)))))
