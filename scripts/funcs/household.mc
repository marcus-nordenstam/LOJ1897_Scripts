; ----------------------------------------------------------------------------
; household.mc - the household, ONE shared object per home (share-object), whose public board is
; its record: bbk-member (boards/household.mc) holds every member, bbk-home the home it is. A man
; belongs to the household of the home he lives in: he finds it from the home (household-at), and
; founds it when the home has none. He knows himself a member, {@self member-of <household>},
; beside his record. Membership follows the home: take-home is the one way in after bring-up, and
; dying takes a man off every board ((die ..)); its last member gone, the home goes off the board
; with him (/lasts-while), and the world lets the household go.
; ----------------------------------------------------------------------------

; (household-of ?person) - the household whose board holds ?person, or @nothing.
(define-func household-of (?person)
  (bind @nothing ?household)
  (for-each ?one (bb-public-every ? bbk-member ?person)
    (bind ?one ?household)
    (break))
  ?household)

; (household-at ?unit) - the household of the home ?unit, or @nothing.
(define-func household-at (?unit)
  (bind @nothing ?household)
  (for-each ?one (bb-public-every ? bbk-home ?unit)
    (bind ?one ?household)
    (break))
  ?household)

; (join-home-household ?unit ?role) - @self, who lives in ?unit, is a member of its household as
; ?role, or founds it as its head when it has none.
(define-func join-home-household (?unit ?role)
  (bind (household-at ?unit) ?jh-household)
  (bind ?role ?jh-role)
  (if (unsubstantial ?jh-household)
      (then
        (bind (share-object (o /invent [k household])) ?jh-household)
        (bb-public-write ?jh-household bbk-home ?unit)
        (bind head ?jh-role)))
  (join-household ?jh-household ?jh-role))

; (join-household ?household ?role) - @self is a member of ?household, as ?role.
(define-func join-household (?household ?role)
  (bb-public-write-rec ?household bbk-member @self (/role ?role /claim (cook-claim-of ?role)))
  (begin-belief {@self member-of ?household}))

; (leave-household ?household) - @self is a member of ?household no more, nor its cook.
(define-func leave-household (?household)
  (bb-public-clear-rec ?household bbk-member @self)
  (if (cooks-for ?household)
      (then (bb-public-clear ?household bbk-cook)))
  (end-belief {@self member-of ?household}))

; (cooks-for ?household) - ?household's board names @self its cook.
(define-func cooks-for (?household)
  (eq (bb-public-read ?household bbk-cook) @self))

; (cook-claim-of ?role) - @self's claim, as ?role, to cook for his household: what he knows of
; himself, written on his record so every member reads the one number.
(define-func cook-claim-of (?role)
  (bind (substantial (any {@self gender [k female]})) ?cc-woman)
  (cond (case (and ?cc-woman (eq ?role spouse)) (cook-wife-claim))
        (case (and ?cc-woman (eq ?role child)) (cook-daughter-claim))
        (case ?cc-woman (cook-woman-claim))
        (case (eq ?role head) (cook-head-claim))
        (else 0)))

; (cook-claim ?household) - @self should cook for ?household: nobody does, or his claim is the
; stronger; an equal claim leaves the cook it has.
(define-func cook-claim (?household)
  (bind (bb-public-read ?household bbk-cook) ?cc-cook)
  (or (unsubstantial ?cc-cook)
      (and (neq ?cc-cook @self)
           (> (bb-public-read-rec ?household bbk-member @self claim)
              (bb-public-read-rec ?household bbk-member ?cc-cook claim)))))

; (take-home ?unit ?role) - @self comes to live in ?unit: he leaves his old home and its household,
; and joins ?unit's household as ?role (join-home-household). Every way a man comes to live
; somewhere after bring-up is this one func.
(define-func take-home (?unit ?role)
  (household-of @self): ?th-old
  (if (substantial ?th-old)
      (then (leave-household ?th-old)))
  (end-belief {@self home ?})
  (begin-belief {@self home ?unit})
  (join-home-household ?unit ?role))

; (wed-into-home ?husband) - @self, a bride, comes to live in ?husband's home and household, as
; spouse, when she knows where he lives and does not live there already.
(define-func wed-into-home (?husband)
  (bind (any {?husband home ?}) ?wh-lives)
  (if (and (substantial ?wh-lives) (unsubstantial (any {@self home ?wh-lives.target})))
      (then (take-home ?wh-lives.target spouse))))

; (betrothed-to ?other) - @self is wed to ?other, or pledged to wed him.
(define-func betrothed-to (?other)
  (or (substantial (any {@self spouse ?other}))
      (substantial (any {@self obligation {@self wed ?other} ?other}))))

; (found-household ?h) - ?h, at bring-up, joins his home's household - as spouse when he is
; betrothed to a man he knows lives there, else as lodger - or founds it as its head.
(define-func found-household (?h)
  (enter-mind ?h)
  (bind lodger ?fh-role)
  (any ?fh-home {@self home ?fh-home}): ?fh-home
  (for-each ?fh-lives (every {? home ?fh-home})
    (if (and (neq ?fh-lives.subject @self) (betrothed-to ?fh-lives.subject))
        (then (bind spouse ?fh-role) (break))))
  (join-home-household ?fh-home ?fh-role)
  (exit-mind))

; (table-rise-hour) - the hour the household rises from the table it keeps now: an hour past its
; breakfast hour in the morning, past its supper hour in the evening.
(define-func table-rise-hour ()
  (+ (flip (< (time hour) (household-lunch-hour)) (household-breakfast-hour) (household-supper-hour))
     (household-table-hours)))

; found-households - every founder joins or founds his home's household.
(define-func found-households ()
  (for-each ?h (env-entities [k human])
    (found-household ?h)))
