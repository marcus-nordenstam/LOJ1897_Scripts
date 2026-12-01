; ----------------------------------------------------------------------------
; classify-friend - a man @self has warmed to (like or adore) and talked with within
; k-friend-contact-days is his friend, as long as he holds no wrong of that man's against him and does
; not repute him scandalous. One-sided: the other may not class him so. Kin, family and the one he is
; betrothed to are no friends of this kind: their closeness is their bond's. When any of it no longer
; holds the friendship lapses and he stays an acquaintance - drift, when they stop meeting, with the
; warmth held.
; ----------------------------------------------------------------------------

(think classify-friend
  (and
    (try
      (role ?other {@self like|adore ?other}:?warmth -{@self friend|fiancee ?other} -{?other repute [k scandalous]}
        (when (poll (not (kin-or-family ?other)) (in-touch ?other) (not (wronged-by ?other))))
        (effects (begin-belief {@self friend ?other /caused_by ?warmth}))))
    (try
      (role ?other {@self friend ?other}:?friend
        (when (poll (or (none {@self like|adore ?other})
                        (not (in-touch ?other))
                        (wronged-by ?other)
                        (substantial (any {?other repute [k scandalous]}))
                        (kin-or-family ?other))))
        (effects (end-belief ?friend))))
    (try
      (role ?other {@self friend ?other}:?friend {@self fiancee ?other}
        (effects (end-belief ?friend))))))

; How long after their last talk a friendship lasts with no other.
(define-const k-friend-contact-days 120)

; (in-touch ?other) - @self and ?other took part in a talk that ended no more than
; k-friend-contact-days ago, or one he is in now.
(define-func in-touch (?other)
  (bind @false ?touch)
  (for-each ?his (every {? participant ?other /ever})
    (bind (any {?his.subject participant @self /ever}) ?mine)
    (if (and (is-belief ?mine) (<= (elapsed /days ?mine) k-friend-contact-days))
        (then (bind @true ?touch) (break))))
  ?touch)

; (kin-or-family ?other) - @self holds ?other kin, or of his immediate family.
(define-func kin-or-family (?other)
  (substantial (any {@self (group-labels [k kin-group] [k immediate-family-group]) ?other})))

; (wronged-by ?other) - @self remembers an act of ?other's done against him. A line said against him is
; felt, not held against him here: it moves his warmth (reflexes/stance-coupling.mc).
(define-func wronged-by (?other)
  (bind @false ?wronged)
  (for-each ?act (every {?other ? @self /ever})
    (if (act-against ?act) (then (bind @true ?wronged) (break))))
  ?wronged)
