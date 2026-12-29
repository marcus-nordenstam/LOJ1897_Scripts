; ----------------------------------------------------------------------------
; enter-building ?place - stand INSIDE ?place, a building or a unit, coming from outside it: he goes
; into the space one of its doors opens from - the street, a landing - and crosses that door.
; Knowing none of its doors, he goes through the halls he knows of the building it is in, then to
; stand by it, until he sees one. Done when he stands in it and no cross of this one still runs - at
; once when he already does; every door failing, or none seen, fails it.
; Its precondition is that he knows where ?place is (placed): a find achieves that.
; ----------------------------------------------------------------------------

; @self knows a door out of ?place, windows left out.
(define-func enter-building-knows-door (?place)
  (bind ?knows @false)
  (for-each ?door (spatial ?place exits)
    (if (not (has-flag ?door nav-last-resort))
        (then (bind ?knows @true) (break))))
  ?knows)

(task {@self enter-building ?place}:?enter-building
  (try-again-after 1 h)
  (flags happening)
  (belief-timeout 10 min)
  (tar @excl ^building|^unit)
  (preconditions (placed ?place))
  (success-cond (and (within-place @self ?place)
                     (unsubstantial (any {@self cross ? /(caused-by ?enter-building)}))))
  (preemptive-or
    (try (role ?door (spatial ?place exits)
                     (not (has-flag ?door nav-last-resort))
                     (in-near-room ?door)
                     -{@self cross ?door /fail /(caused-by ?enter-building)}
                     (select (score (near @self ?door)) (policy argmax unknown-last))
           (effects (maintain-proposal {@self cross ?door} /tolerate-fail))))
    (try (role ?door (spatial ?place exits)
                     (not (has-flag ?door nav-last-resort))
                     (substantial (spatial ?door beyond ?place))
                     (not (within-space @self (spatial ?door beyond ?place)))
                     -{@self cross ?door /fail /(caused-by ?enter-building)}
                     -{@self enter-room (spatial ?door beyond ?place) /fail /(caused-by ?enter-building)}
                     (select (score (near @self ?door)) (policy argmax unknown-last))
           (effects (maintain-proposal {@self enter-room (spatial ?door beyond ?place)} /tolerate-fail))))
    (try (role ?hall (spatial (spatial ?place building) rooms)
                     (not (enter-building-knows-door ?place))
                     (unsubstantial (tolerate (spatial ?hall unit)))
                     -{@self enter-room ?hall /succ /(caused-by ?enter-building)}
                     -{@self enter-room ?hall /fail /(caused-by ?enter-building)}
                     (select (score (near @self ?hall)) (policy argmax unknown-last))
           (effects (maintain-proposal {@self enter-room ?hall} /tolerate-fail))))
    (try (belief -{@self go-to ?place reach /succ /(caused-by ?enter-building)}
                     -{@self go-to ?place reach /fail /(caused-by ?enter-building)}
           (effects (maintain-proposal {@self go-to ?place reach} /tolerate-fail))))
    (try (effects (set-outcome ?enter-building /fail)))))
