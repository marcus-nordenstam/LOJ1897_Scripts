; ----------------------------------------------------------------------------
; classify-friend - a man @self likes or adores is his friend, because of that liking: whoever he
; is - a brother, a cousin, a workmate, his wife or his lover - but his own parent or child, a
; friendship between whom would be awkward (a step-parent or step-child counts as one; an in-law does
; not). One-sided: the other may not class him so. Bonds stack, so his wife may be his spouse and his
; friend at once. When the liking goes - cooled by a wrong felt, or faded with long absence - the
; friendship goes with it, and he stays an acquaintance.
; ----------------------------------------------------------------------------

(think classify-friend
  (and
    (try
      (role ?other {@self like|adore ?other}:?warmth -{@self friend|parent|stepparent|child|stepchild ?other}
        (effects (begin-belief {@self friend ?other /caused_by ?warmth}))))
    (try
      (role ?other {@self friend ?other}:?friend (none {@self like|adore ?other})
        (effects (end-belief ?friend))))
    (try
      (role ?other {@self friend ?other}:?friend {@self parent|stepparent|child|stepchild ?other}
        (effects (end-belief ?friend))))))
