(define-func dialogue-room-in-a-home (?room-kind ?not-in)
  (bind @nothing ?found)
  (for-each ?b (env-entities [k residential-building])
    (if (neq ?b ?not-in)
        (then
          (for-each ?unit (spatial ?b parts [k unit] /env)
            (for-each ?room (spatial ?unit rooms /env)
              (if (eq (kind ?room) ?room-kind)
                  (then (bind ?room ?found) (break))))
            (if (substantial ?found) (then (break))))))
    (if (substantial ?found) (then (break))))
  (check (substantial ?found))
  ?found)

(define-func dialogue-nationality (?h ?nat)
  (enter-mind ?h)
  (end-belief (any {@self nationality ?}))
  (begin-belief {@self nationality ?nat})
  (exit-mind))

; ?mother has carried ?father's child a full year: the child is due.
(define-func introductions-at-term (?mother ?father)
  (set-attr ?mother pregnant-when (create-date (- (time year) 1) (time month) (time day)))
  (set-attr ?mother pregnant-by ?father))

; The n-th residential building in ?town that holds a unit, 0-based, as its unit: a chapel is a
; residential building too, and has none.
(define-func movement-nth-home (?town ?n)
  (bind @nothing ?home)
  (bind 0 ?seen)
  (for-each ?house (env-entities [k residential-building])
    (head (spatial ?house parts [k unit] /env)): ?unit
    (if (and (substantial ?unit) (eq (spatial ?house space /env) ?town))
        (then (if (= ?seen ?n) (then (bind ?unit ?home) (break)))
              (bind (+ ?seen 1) ?seen))))
  (check (substantial ?home))
  ?home)

; He has seen ?thing: it is in his mind as a thing of its kind, with its box.
(define-func movement-teach (?man ?thing)
  (enter-mind ?man)
  (observe ?thing)
  (exit-mind))

; ?man holds an almanac in his right hand, and knows he does.
(define-func movement-hand-book (?man)
  (create-entity [k almanac] (find-spot [k almanac] [/at_or_near ?man])): ?book
  (spatial-write ?book gripped-by (spatial ?man right-hand /env) /env)
  (movement-teach ?man ?book))

; The door of ?place that opens onto ?street: an exit may be a window.
(define-func movement-street-door (?place ?street)
  (bind @nothing ?front)
  (for-each ?door (spatial ?place exits /env)
    (if (and (is-a ?door [k door]) (substantial (spatial ?door beyond ?street /env)))
        (then (bind ?door ?front) (break))))
  (check (substantial ?front))
  ?front)

; ?man stands in ?street, as near ?place's front door as he can.
(define-func movement-stand-before-door (?man ?place ?street)
  (movement-street-door ?place ?street): ?door
  (relocate ?man (find-spot ?man [/on_floor_of ?street] [/near ?door])))

; Every door of ?place stands wide open.
(define-func movement-open-doors (?place)
  (for-each ?door (spatial ?place exits /env)
    (if (is-a ?door [k door])
        (then (set-attr ?door opening-status [k ajar])
              (set-attr ?door open-amount 1.0)))))

; ?man stands in the room ?place's front door opens into from ?street, as near the door as he can.
(define-func movement-stand-inside-door (?man ?place ?street)
  (movement-street-door ?place ?street): ?door
  (relocate ?man (find-spot ?man [/on_floor_of (spatial ?door beyond ?street /env)] [/near ?door])))

; (stand-before-home ?man) - ?man stands in the street before his own home's door.
(define-func stand-before-home (?man)
  (spatial (spatial ?man unit /env) building /env): ?sbh-home
  (movement-stand-before-door ?man ?sbh-home (spatial ?sbh-home space /env)))

; (stand-in-public ?man) - ?man stands inside the street door of the world's first pub, else before his
; own home.
(define-func stand-in-public (?man)
  (head (env-entities [k pub-building])): ?sip-pub
  (if (substantial ?sip-pub)
      (then (movement-stand-inside-door ?man ?sip-pub (spatial ?sip-pub space /env)))
      (else (stand-before-home ?man))))

; (stand-in-street ?man ?kind) - ?man stands in the street before the door of the world's first building
; of ?kind, else before his own home.
(define-func stand-in-street (?man ?kind)
  (head (env-entities ?kind)): ?sis-place
  (if (substantial ?sis-place)
      (then (movement-stand-before-door ?man ?sis-place (spatial ?sis-place space /env)))
      (else (stand-before-home ?man))))

; What @self believes ?who holds in his right hand.
(define-func movement-right-hand-holds (?who)
  (head (spatial (spatial ?who right-hand) grip)))

; ?who knows ?other by name and where he lives, ?home, every room of it, as a man who has called
; on a neighbour knows him.
(define-func household-knows-home (?who ?other ?home)
  (enter-mind ?who)
  (observe ?other): ?hk-other
  (observe ?home): ?hk-home
  (for-each ?hk-room (spatial ?home rooms /env)
    (observe ?hk-room))
  (begin-belief {?hk-other name (attr ?other name)})
  (begin-belief {?hk-other home ?hk-home})
  (exit-mind))

; (introduced-as ?hearer ?speaker ?job) - ?speaker introduced himself to ?hearer a moment ago by his
; job, of the kind ?job, and ?hearer took it as any heard line is taken (adopt-heard-content): what a
; test or a setup presumes he has already told.
(define-func introduced-as (?hearer ?speaker ?job)
  (enter-mind ?hearer)
  (adopt-heard-content (debug-heard (observe ?speaker) (formulaic opening-phrase authority ?job)))
  (exit-mind))

; (make-named-human ?home ?gender ?name) - a lower-class man of ?gender named ?name, living in ?home.
(define-func make-named-human (?home ?gender ?name)
  (make-human ?home [k lower] ?gender): ?mnh-man
  (set-attr ?mnh-man name ?name)
  ?mnh-man)

(define-const k-lane-width-m 6.0)

; (build-terrace ?kind ?count ?near ?clearance ?radius ?street) - ?count houses of ?kind side by side on
; the free land nearest ?near, ?clearance clear of every structure and road, and a lane named ?street
; along their fronts. A house made on the land stands as the land is turned, its front to +z.
(define-func build-terrace (?kind ?count ?near ?clearance ?radius ?street)
  (kind-size ?kind): ?bt-size
  (nth 0 ?bt-size): ?bt-width
  (nth 2 ?bt-size): ?bt-depth
  (* ?count ?bt-width /float): ?bt-row
  (free-land ?bt-row (+ ?bt-depth k-lane-width-m) ?near ?clearance ?radius): ?bt-centre
  (check (substantial ?bt-centre))
  (head (env-entities [k land])): ?bt-land
  (bind (/ (- ?bt-width ?bt-row) 2.0) ?bt-x)
  (repeat ?count
    (create-entity ?kind (offset-spot ?bt-centre ?bt-x (/ k-lane-width-m -2.0)) ?bt-land)
    (bind (+ ?bt-x ?bt-width) ?bt-x))
  (create-entity [k road]
                 [(offset-spot ?bt-centre (/ ?bt-row -2.0) (/ ?bt-depth 2.0))
                  (offset-spot ?bt-centre (/ ?bt-row 2.0) (/ ?bt-depth 2.0))]
                 ?bt-land k-lane-width-m ?street))
