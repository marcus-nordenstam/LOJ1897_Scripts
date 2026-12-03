; ----------------------------------------------------------------------------
; enter-building ?place - stand INSIDE ?place, a building or a unit, coming from outside it: he goes
; to stand by it, then crosses one of its doors - the step through takes him to the middle of the
; room beyond. Done when he stands in it and no cross of this one still runs - at once when he
; already does; every door he can cross failing, or none of it known once he stands by it, fails it.
; Its precondition is that he knows where ?place is (placed): a find achieves that.
; ----------------------------------------------------------------------------

(task {@self enter-building ?place}:?enter-building
  (exclusive-group pursuit)
  (belief-timeout 10 min)
  (tar @excl [k building|unit] @object)
  (preconditions (placed ?place))
  (success-cond (and (within-place @self ?place)
                     (unsubstantial (any {@self cross ? /caused_by ?enter-building}))))
  (preemptive-or
    (try (role ?door (spatial ?place exits)
                     (not (has-facet ?door nav_last_resort))
                     (in-near-room ?door)
                     -{@self cross ?door /fail /caused_by ?enter-building}
                     (select (score (near @self ?door)) (policy argmax unknown-last))
           (effects (maintain-proposal {@self cross ?door} /tolerate-fail))))
    (try (belief -{@self go-to ?place [k reach] /succ /caused_by ?enter-building}
                     -{@self go-to ?place [k reach] /fail /caused_by ?enter-building}
           (effects (maintain-proposal {@self go-to ?place [k reach]} /tolerate-fail))))
    (try (effects (set-outcome ?enter-building /fail)))))
