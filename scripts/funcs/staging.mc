; What the stories and the gauntlets share: rooms and homes, standing people somewhere, making them.

; The errands that would take a man away from what a gauntlet judges.
(define-list errands
  want-read-mail-driver want-putter-driver feel-charitable-driver want-worship-driver
  want-attend-guest-driver want-eat-out-pub-driver want-eat-out-restaurant-driver want-provisions-driver
  gamble-urge-driver bored-gamble-driver plan-occasion-driver plan-impromptu-supper-driver)

; Nobody goes home, drinks or sleeps of himself, and the class he is made with stands: who is stood somewhere
; to be talked to is found there.
(define-list quiet-house classify-wealth want-drink-driver idle-go-home-driver sleep-driver)

; (dialogue-room-in-a-home ?room-kind ?not-in) - a room of a home outside the building ?not-in, where a man can stand:
; preferably one of ?room-kind.
(define-func (dialogue-room-in-a-home ?room-kind ?not-in)
  (bind ?rooms [])
  (for-each ?unit (env-entities residential-unit)
    (if (neq (spatial ?unit building /env) ?not-in)
        (then
          (for-each ?room (spatial ?unit rooms /env)
            (if (has-standing-spot ?room) (then (bind ?rooms (concat ?rooms ?room))))))))
  (check (not (empty ?rooms)))
  (head (preferably ?rooms ?room-kind)))

(define-func (dialogue-nationality ?h ?nat)
  (enter-mind ?h)
  (end-belief (any /most-substantial {@self nationality ?}))
  (begin-belief {@self nationality ?nat})
  (exit-mind))

; ?mother has carried ?father's child a full year: the child is due.
(define-func (introductions-at-term ?mother ?father)
  (set-attr ?mother pregnant-when (create-date (- (time year) 1) (time month) (time day)))
  (set-attr ?mother pregnant-by ?father))

; The n-th house in ?town, 0-based, as its first home, which has a street door of its own: a flat has
; none, and a chapel is a residential building that holds no home.
(define-func (movement-nth-home ?town ?n)
  (bind ?home @nothing)
  (bind ?seen 0)
  (for-each ?house (env-entities residential-building)
    (head (spatial ?house parts residential-unit /env)): ?unit
    (if (and (substantial ?unit) (not (is-a ?house apartment-building)) (eq (spatial ?house space /env) ?town))
        (then (if (= ?seen ?n) (then (bind ?home ?unit) (break)))
              (bind ?seen (+ ?seen 1)))))
  (check (substantial ?home))
  ?home)

; He has seen ?thing: it is in his mind as a thing of its kind, with its box.
(define-func (movement-teach ?man ?thing)
  (enter-mind ?man)
  (observe /omniscient ?thing)
  (exit-mind))

; ?man holds an almanac in his right hand, and knows he does.
(define-func (movement-hand-book ?man)
  (create-entity almanac (find-spot almanac /(at-or-near ?man))): ?book
  (spatial-write ?book gripped-by (spatial ?man right-hand /env) /env)
  (movement-teach ?man ?book))

; The door of ?place that opens onto ?street: an exit may be a window.
(define-func (movement-street-door ?place ?street)
  (bind ?front @nothing)
  (for-each ?door (spatial ?place exits /env)
    (if (and (is-a ?door door) (substantial (spatial ?door beyond ?street /env)))
        (then (bind ?front ?door) (break))))
  (check (substantial ?front))
  ?front)

; ?man stands in ?street, as near ?place's front door as he can.
(define-func (movement-stand-before-door ?man ?place ?street)
  (movement-street-door ?place ?street): ?door
  (relocate ?man (find-spot ?man /(on-floor-of ?street) /(near ?door))))

; Every door of ?place stands wide open.
(define-func (movement-open-doors ?place)
  (for-each ?door (spatial ?place exits /env)
    (if (is-a ?door door)
        (then (set-attr ?door opening-status ajar)
              (set-attr ?door open-amount 1.0)))))

; ?man stands in the room ?place's front door opens into from ?street, as near the door as he can.
(define-func (movement-stand-inside-door ?man ?place ?street)
  (movement-street-door ?place ?street): ?door
  (relocate ?man (find-spot ?man /(on-floor-of (spatial ?door beyond ?street /env)) /(near ?door))))

; (stand-before-home ?man) - ?man stands in the street before his own home's door.
(define-func (stand-before-home ?man)
  (spatial (spatial ?man unit /env) building /env): ?sbh-home
  (movement-stand-before-door ?man ?sbh-home (spatial ?sbh-home space /env)))

; (stand-in-public ?man) - ?man stands inside the street door of the world's first pub, else before his
; own home.
(define-func (stand-in-public ?man)
  (head (env-entities pub-building)): ?sip-pub
  (if (substantial ?sip-pub)
      (then (movement-stand-inside-door ?man ?sip-pub (spatial ?sip-pub space /env)))
      (else (stand-before-home ?man))))

; (stand-in-street ?man ?kind) - ?man stands in the street before the door of the world's first building
; of ?kind, else before his own home.
(define-func (stand-in-street ?man ?kind)
  (head (env-entities ?kind)): ?sis-place
  (if (substantial ?sis-place)
      (then (movement-stand-before-door ?man ?sis-place (spatial ?sis-place space /env)))
      (else (stand-before-home ?man))))

; What @self believes ?who holds in his right hand.
(define-func (movement-right-hand-holds ?who)
  (head (spatial (spatial ?who right-hand) grip)))

; ?who knows ?other by name and where he lives, ?home, every room of it, as a man who has called
; on a neighbour knows him.
(define-func (household-knows-home ?who ?other ?home)
  (enter-mind ?who)
  (observe /omniscient ?other): ?hk-other
  (observe /omniscient ?home): ?hk-home
  (for-each ?hk-room (spatial ?home rooms /env)
    (observe /omniscient ?hk-room))
  (begin-belief {?hk-other name (attr ?other name)})
  (begin-belief {?hk-other home ?hk-home})
  (exit-mind))

; (introduced-as ?hearer ?speaker ?job) - ?speaker introduced himself to ?hearer a moment ago by his
; job, of the kind ?job, and ?hearer took it as any heard line is taken (adopt-heard-content): what a
; test or a story presumes he has already told.
(define-func (introduced-as ?hearer ?speaker ?job)
  (enter-mind ?hearer)
  (adopt-heard-content (story-heard (observe /omniscient ?speaker) (formulaic authority-opening ?job)))
  (exit-mind))

; (make-named-human ?home ?gender ?name) - a lower-class man of ?gender named ?name, living in ?home.
(define-func (make-named-human ?home ?gender ?name)
  (make-human-from ?home [[attr value] [class-situation lower] [gender ?gender] [name ?name]]))

; ?man holds a job at the business ?org-name, whose workplace is ?place, on shift all day every day: in
; his own mind, an org known by its name and workplace.
(define-func (gauntlet-employ ?man ?place ?org-name)
  (enter-mind ?man)
  (o org ?org-name): ?org
  (begin-belief {?org name ?org-name})
  (begin-belief {?org workplace (observe /omniscient ?place)})
  (o job {org ?org}): ?job
  (begin-belief {?job org ?org})
  (begin-belief {@self job ?job})
  (begin-belief {?job working-hours (weekly [sunday monday tuesday wednesday thursday friday saturday] #6:00 #22:00)})
  (exit-mind))
