; ----------------------------------------------------------------------------
; find-building - the venue-discovery search. A seek rule PROPOSES (maintain-proposal)
; the {@self find-building <kind> ?region} task; its rungs cover the region one
; structure at a time: go to the closest structure he has not observed, and look at it there.
; It succeeds once he knows the sought building - a kind's, one whose address he holds; a place's,
; where it stands (placed) - and fails ONLY once every structure in the region is observed without it.
; Searching STRUCTURES, not the sought kind, keeps it non-telepathic.
; A HOME IN A HOUSE OF SEVERAL - 8a Dirty Lane, told by its address - is not told by the house: the
; house at its premises found - or, for a kind of unit, the house he has seen one in - he goes to stand by it and reads the door of each home in it he does
; not know the address of, and the one at the address is the sought one. Read them all without it,
; and the address he was told names no home there: the search fails.
; ----------------------------------------------------------------------------

; ?sought is found: a kind's building whose address he holds, a place he knows where it stands.
(define-func find-building-done (?sought)
  (flip (is-kind ?sought) (substantial (find-building-found ?sought)) (placed ?sought)))

; The house he has seen at the premises of ?sought's address, when it is not ?sought itself: the
; house he reads the doors of. @nothing for a kind, or before he has seen one.
(define-func find-building-house (?sought)
  (bind ?house (flip (is-kind ?sought) (house-of-unread ?sought) (find-building-found ?sought)))
  (flip (and (substantial ?house) (neq ?house ?sought)) ?house @nothing))

; The house of a unit of kind ?kind he has seen and whose address he has not read, a shop he passed;
; @nothing when he has seen none, and for a kind of building.
(define-func house-of-unread (?kind)
  (bind ?house @nothing)
  (if (is-a ?kind unit)
    (then
      (for-each ?known (every {? isa ?kind})
        (bind ?unit ?known.subject)
        (if (and (observed ?unit) (not (is-address (address ?unit))))
          (then
            (bind ?house (tolerate (spatial ?unit building)))
            (break))))))
  ?house)

; The homes of ?house whose address @self has not read.
(define-func unread-homes (?house)
  (bind ?unread [])
  (for-each ?unit (spatial ?house parts unit)
    (if (not (is-address (address ?unit)))
        (then (bind ?unread (concat ?unread [?unit])))))
  ?unread)

(task {@self find-building ?sought ?region}:?find-building
  (belief-timeout 2 h)
  ; The frontier IS the exception: covering unexplored ground means asking the world what
  ; is out there that @self has not seen yet. Signed off deliberately.
  (lint-waive env-read-outside-action)
  (tar ?)
  (aux ?)
  (flags preparatory)
  (success-cond (find-building-done ?sought))
  (preemptive-or
    (try
      (belief (find-building-house ?sought): ?house
              (substantial ?house)
              {@self go-to ?house reach /succ /(caused-by ?find-building)}
              (not (empty (unread-homes ?house))))
      (effects (for-each ?unit (unread-homes ?house) (observe ?unit))))
    (try
      (belief (find-building-house ?sought): ?house
              (substantial ?house)
              {@self go-to ?house reach /succ /(caused-by ?find-building)})
      (effects (set-outcome ?find-building /fail)))
    (try
      (belief (find-building-house ?sought): ?house
              (substantial ?house))
      (effects (maintain-proposal {@self go-to ?house reach})))
    (try
      (belief (initially (closest-unobserved building ?region): ?dest)
              (substantial ?dest)
              (observed ?dest /not))
      (poll (travel-spot (spatial ?dest bounds /env)): ?spot)
      (belief {@self go-to ?spot on-spot /succ /(caused-by ?find-building)})
      (effects (observe ?dest)))
    (try
      (belief (initially (closest-unobserved building ?region): ?dest)
              (substantial ?dest)
              (observed ?dest /not))
      (poll (travel-spot (spatial ?dest bounds /env)): ?spot)
      (effects
        (check (is-spot ?spot))
        (maintain-proposal {@self go-to ?spot on-spot})))
    (try
      (belief (unsubstantial (closest-unobserved building ?region)))
      (effects (set-outcome ?find-building /fail)))))
