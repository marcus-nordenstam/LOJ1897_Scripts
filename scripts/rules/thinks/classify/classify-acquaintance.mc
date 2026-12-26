; ----------------------------------------------------------------------------
; classify-acquaintance - a man @self knows enough of is an acquaintance of his: once what he holds
; of who the man is (knowing, funcs/acquaintance.mc) reaches k-acquaintance-knowing, seen or told,
; kin or stranger, the tie forms; it goes when forgetting takes the knowing below
; k-acquaintance-knowing less k-acquaintance-knowing-margin. Seeing a man often makes his face
; familiar, not the man known (familiar). One man a pass: the write begins the next.
; ----------------------------------------------------------------------------

(think classify-acquaintance
  (answer half-hourly)
  (and
    (try
      (role ?other {?other (flag-labels self-disclosable) ?} <a-human ?other>
                   -{@self acquaintance ?other} (neq ?other @self)
                   (>= (knowing ?other) k-acquaintance-knowing)
                   (select (policy first-match))
        (effects (begin-belief {@self acquaintance ?other}))))
    (try
      (role ?other {@self acquaintance ?other}:?acquaintance
                   (< (knowing ?other) (- k-acquaintance-knowing k-acquaintance-knowing-margin))
                   (select (policy first-match))
        (effects (end-belief ?acquaintance))))))
