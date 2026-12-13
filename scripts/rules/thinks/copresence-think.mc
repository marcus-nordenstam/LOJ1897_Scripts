; ----------------------------------------------------------------------------
; copresence (think) - being around a man deepens what @self already feels for him: a man whose face
; is familiar to him (familiar, funcs/acquaintance.mc), whatever he knows of him, who shares a place
; with him - his home, the workplace of the org he works for, a club he belongs to
; (shared-places, funcs/friendship.mc) - where he spent k-copresence-hours or more of the last day, he
; feels warmer toward when he leans warm, colder when he leans cold, by k-copresence-warmth, once a day
; however many places they share; one he feels nothing for stays so, since company alone starts no
; liking. The hours are read off his own memories, never the world. Taken once a day.
; ----------------------------------------------------------------------------

(think copresence
  (cooldown 1 d try-once)
  (cease-after-fire)
  (belief {@self name ?}
    (effects
      (bind (concat) ?felt)
      (for-each ?shared (shared-places)
        (if (>= (hours-at (nth 0 ?shared)) k-copresence-hours)
            (then
              (for-each ?other (nth 1 ?shared)
                (bind (stance ?other [k warmth]) ?lean)
                (if (and (neq ?other @self) (not (in-list ?felt ?other)) (neq ?lean 0.0)
                         (familiar ?other))
                    (then
                      (feel-stance ?other [k warmth] (flip (> ?lean 0.0) k-copresence-warmth (- 0.0 k-copresence-warmth)))
                      (bind (concat ?felt [?other]) ?felt))))))))))
