; ----------------------------------------------------------------------------
; classify-neighbour - a man whose home stands within k-neighbour-metres of @self's own is his
; neighbour, whatever street it is on: the house next door, a flat in the same building, the house
; across the way. Both homes and where they stand are @self's own knowledge - the homes he holds for
; each, their distance from his spatial memory. A man who shares @self's home is no neighbour. The
; tie goes when either home changes or no longer stands that near. It is no tie group's: a neighbour
; never met is still no acquaintance.
; ----------------------------------------------------------------------------

(think classify-neighbour
  (answer half-hourly)
  (and
    (try
      (role ?other <a-human ?other> {?other home ?} -{@self neighbour ?other} (neq ?other @self)
        (belief (neighbour-of ?other))
        (effects (begin-belief {@self neighbour ?other}))))
    (try
      (role ?other {@self neighbour ?other}:?neighbour
        (belief (not (neighbour-of ?other)))
        (effects (end-belief ?neighbour))))))

; (neighbour-of ?other) - the home @self holds for ?other is not his own and stands within
; k-neighbour-metres of it, as his spatial memory places the two.
(define-func neighbour-of (?other)
  (bind (pick (any /most-substantial {@self home ?home}) /(substantial-pick ?home)) ?mine)
  (bind (pick (any /most-substantial {?other home ?home-2}) /(substantial-pick ?home-2)) ?theirs)
  (bind @false ?near)
  (if (and (substantial ?mine) (substantial ?theirs) (neq ?mine ?theirs))
      (then
        (bind (distance ?mine ?theirs) ?apart)
        (bind (and (substantial ?apart) (<= ?apart k-neighbour-metres)) ?near)))
  ?near)
