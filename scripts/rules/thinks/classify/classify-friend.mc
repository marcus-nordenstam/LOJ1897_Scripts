; ----------------------------------------------------------------------------
; classify-friend - a man @self likes or adores is his friend, because of that liking: whoever he
; is - a brother, a cousin, a workmate, his wife or his lover - but his own parent or child, a
; friendship between whom would be awkward (a step-parent or step-child counts as one; an in-law does
; not). One-sided: the other may not class him so. Bonds stack, so his wife may be his spouse and his
; friend at once. A man keeps at most k-friend-cap friends: at the cap no new friendship forms until
; one is lost, and friends he holds past it (from his making) are left as they are. When the liking goes - cooled by a wrong felt, or faded with long absence - the
; friendship goes with it, and he stays an acquaintance.
; ----------------------------------------------------------------------------

(think classify-friend
  (answer half-hourly)
  (and
    (try
      (role ?other {@self like-feeling ?other}:?warmth -{@self friend|parent|stepparent|child|stepchild ?other}
        (belief (< (count (every {@self friend ?})) k-friend-cap))
        (effects (begin-belief {@self friend ?other /(caused-by ?warmth)}))))
    (try
      (role ?other {@self friend ?other}:?friend (none {@self like-feeling ?other})
        (effects (end-belief ?friend))))
    (try
      (role ?other {@self friend ?other}:?friend {@self parent|stepparent|child|stepchild ?other}
        (effects (end-belief ?friend))))))
