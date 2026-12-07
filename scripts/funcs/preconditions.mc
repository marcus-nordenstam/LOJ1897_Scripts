; ----------------------------------------------------------------------------
; The preconditions a task may name in its (preconditions ..) - what must hold for it to start - or
; its (running-requirements ..) - what must hold to start and go on holding while it runs - each
; declared once with the act that achieves it. A task proposed while one does not hold waits, the
; act that achieves it proposed as its preparation, and starts once it holds; a running requirement
; that stops holding has its achieve proposed under the running task, which fails should that fail
; with the requirement unmet. An act of
; the task's own never breaks one: the clerk's walk to the church board is his work's, and his work's
; place is judged again once nothing of its own runs, when he walks back to it.
; ----------------------------------------------------------------------------

; He knows where ?x is: a box for it, seen or remembered, or the space it is in. A spot or a kind is
; nowhere to find.
(precondition placed (?x)
  (condition (flip (is-object ?x)
               (or (substantial (tolerate (spatial ?x bounds)))
                   (substantial (tolerate (spatial ?x space))))
               @true))
  (achieve
    (cond (case (is-a ?x [k human])
                {@self find-person ?x})
          (case (or (is-a ?x [k building]) (is-a ?x [k unit]))
                {@self find-building ?x (current-exterior @self)})
          (case (is-a ?x [k space])
                {@self find-room ?x (place-holding ?x)})
          (else {@self find-thing ?x}))))

; (sought-in-vain ?who ?since) - @self searched for ?who and failed to find him since ?since, an act or
; intent of his, began.
(define-func sought-in-vain (?who ?since)
  (bind (start-time ?since) ?began)
  (bind @false ?vain)
  (for-each ?find-person (every {@self find-person ?who ? /fail /ever})
    (if (>= (start-time ?find-person) ?began)
        (then (bind @true ?vain) (break))))
  ?vain)

; He stands inside ?place, a building or a unit.
(precondition inside (?place)
  (condition (within-place @self ?place))
  (achieve {@self enter-building ?place}))

; He is at ?place - in it, a room, or within it, a building or a unit.
(precondition at-place (?place)
  (condition (or (within-place @self ?place) (spatial @self space ?place)))
  (achieve (cond (case (is-a ?place [k room]) {@self enter-room ?place})
                 (else {@self enter-building ?place}))))

; He is in the room of whom he talks to in ?talk (what-focus), or talks to nobody there: he follows
; whom he talks to out of it.
(precondition in-focus-room (?talk)
  (condition (focus-room-held ?talk))
  (achieve {@self enter-room (spatial (what-focus ?talk) space)}))

; He is within earshot of ?who: a hail stands only while the man hailed can be heard answering.
(precondition hearing-of (?who)
  (condition (in-earshot ?who [k speech]))
  (achieve {@self go-to ?who [k talk-distance]}))

; He sees ?who within earshot of him: nobody hails a man he cannot see, and earshot is judged where
; ?who stands.
(precondition sees-within-earshot (?who)
  (condition (poll (and (visible ?who) (in-earshot ?who [k speech]))))
  (achieve {@self go-to ?who [k talk-distance]}))

; He knows a room of kind ?kind in ?place, a building or a unit. A building kind is no such question.
(precondition knows-room-of (?kind ?place)
  (condition (flip (is-object ?place) (is-room-known ?kind ?place) @true))
  (achieve {@self find-room ?kind ?place}))

; He stands in a room of kind ?kind in ?bldg, a building or a unit, or in a building of the kind ?bldg.
(precondition stands-in-room-of (?kind ?bldg)
  (condition (and (stands-in-room ?kind)
              (flip (is-kind ?bldg) (stands-in-building ?bldg) (within-place @self ?bldg))))
  (achieve {@self enter-room-kind ?kind ?bldg}))

; He knows ?thing, an object or any thing of a kind, in ?place, a building or a unit. Nowhere known
; to look is no such question.
(precondition knows-thing-in (?thing ?place)
  (condition (flip (substantial ?place) (find-thing-known ?thing ?place) @true))
  (achieve {@self find-thing ?thing ?place}))

; He knows a building of kind ?kind. Anything but a kind is no such question.
(precondition knows-building-of (?kind)
  (condition (flip (is-kind ?kind) (substantial (find-building-found ?kind)) @true))
  (achieve {@self find-building ?kind (current-exterior @self)}))

; His hail of ?partner would be made in the talk he is in, or he is in none: a man is in one talk at a
; time. Leaving his talk for the hail is his goodbye's, proposed as the hail's preparation
; (tasks/say-goodbye-task.mc); until he has taken his leave, the hail waits.
(precondition in-one-talk (?partner)
  (condition (poll (or (unsubstantial (what-talk @self))
                       (eq (what-talk-has-line ?partner @nothing) (what-talk @self))))))

; His hail of ?partner would not take him back into a talk he took his leave of for a purpose that still
; runs (left-for, funcs/talk.mc): a goodbye holds him to what it named. Until that is done or
; has failed, the hail waits.
(precondition not-back-into (?partner)
  (condition (poll (unsubstantial (left-for (what-talk-has-line ?partner @nothing))))))

; (focus-room ?talk) - the room whom @self talks to in ?talk stands in, or @nothing.
(define-func focus-room (?talk)
  (bind (what-focus ?talk) ?focus)
  (flip (substantial ?focus) (tolerate (spatial ?focus space)) @nothing))

; (focus-room-held ?talk) - @self talks to nobody in ?talk, or stands in the room whom he talks to does.
(define-func focus-room-held (?talk)
  (bind (focus-room ?talk) ?room)
  (or (unsubstantial ?room) (spatial @self space ?room)))

; @self stands in a building of kind ?kind, as he believes it.
(define-func stands-in-building (?kind)
  (tolerate (spatial @self building)): ?here
  (and (substantial ?here) (is-a ?here ?kind)))

; What the search was for, once @self knows where it stands: a building of the sought KIND
; whose address he holds, or the house he has seen at the sought PLACE's premises. @nothing
; while it is still out there.
(define-func find-building-found (?sought)
  (bind @nothing ?found)
  (cond (case (is-kind ?sought)
          (if (any {?sought address}): ?kind-address
            (then (bind ?kind-address.subject ?found))))
        (case (any {?sought address}): ?address
          (bind (seen-premises-at (address-premises ?address.target)) ?found)))
  ?found)

; He knows ?thing - in ?place when one is given. An object must be seen there: one known only by
; report is still nowhere he can walk to.
(define-func find-thing-known (?thing ?place)
  (flip (substantial ?place)
        (and (flip (is-object ?thing) (perceived ?thing) @true)
             (within-place ?thing ?place))
        (placed ?thing)))
