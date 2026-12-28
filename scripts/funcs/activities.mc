; ----------------------------------------------------------------------------
; activities.mc - the ACTIVITIES a man takes part in: where each is held (its VENUE), and what its kind
; declares (ontology/concepts.mon): its PRIMARY acts and what it ALLOWS.
;
; Every activity is held at a venue, {<activity> venue <place>}: an occasion's is prescribed, a shift's
; is the workplace, a meal's the table it is eaten at (the room, where it holds none), a talk's
; the smallest space holding its participants when it began (talk-venue, funcs/talk.mc).
; An activity kind declares its PRIMARY acts, (.primary ..), per role where it has roles held as
; {@self take-part <activity> <role>} - attending the wedding, attending the talk, eating at the meal,
; working the shift - and what it ALLOWS, (.allows ..): acts, and child activities, which allow what
; they allow and their primary acts too. An act never computes its activity: it knows it from what
; spawned it - its proposer names it (/(activity ?x): the meal driver the meal, the stay-in-talk
; drivers the talk, the work driver the shift his worker's role is in), or it is the task above it's.
; A top-task named by none is a PART of the activity he takes part in that RUNS when it starts and
; allows it, every object of it in it (part-of, asked by task selection of that one activity); allowed
; but done to one outside it, it leaves it; task selection adds the third test, that it takes no
; motor from the activity's primary act now. An activity is a part of another live: a talk of an
; activity allowing talk, while every man in it takes part in that one too (within-activity). A part
; competes with the activity's other parts, never with its own acts or those of what it is part of;
; an act that is no part of it competes with his whole part in it, and winning ends it.
; ----------------------------------------------------------------------------

; (take-role ?activity ?role) - @self takes part in ?activity in ?role, unless he does already.
(define-func take-role (?activity ?role)
  (if (unsubstantial (any {@self take-part ?activity ?role}))
      (then (begin-belief {@self take-part ?activity ?role}))))

; (leave-role ?role) - @self takes part in nothing in ?role any more.
(define-func leave-role (?role)
  (for-each ?part (every {@self take-part ? ?role})
    (end-belief ?part)))

; (leave-role-at ?venue ?role) - @self takes part in no activity held at ?venue in ?role.
(define-func leave-role-at (?venue ?role)
  (for-each ?part (every {@self take-part ? ?role})
    (if (eq (venue-of ?part.target) ?venue)
        (then (end-belief ?part)))))

; (venue-of ?activity) - where ?activity is held, as @self holds it, or @nothing.
(define-func venue-of (?activity)
  (bind ?vo-venue (any /most-substantial {?activity venue ?}))
  (flip (is-belief ?vo-venue) ?vo-venue.target @nothing))

; (role-in ?activity) - the role @self holds in ?activity, or @nothing.
(define-func role-in (?activity)
  (bind ?ri-held (any /most-substantial {@self take-part ?activity ?}))
  (flip (is-belief ?ri-held) ?ri-held.auxiliary @nothing))

; (part-of ?activity ?label ?target ?aux) - whether the act ?label on ?target and ?aux is a part of
; ?activity, the running activity task selection picked for it: @true when ?activity allows it (to
; @self in the role he holds in it, at its venue) and every object of it is in it; @false when it
; allows it but an object of it is outside - doing it takes him out of ?activity; @nothing when it
; does not allow it.
(define-func /part-of part-of (?activity ?label ?target ?aux)
  (cond (case (not (activity-allows ?activity ?label (role-in ?activity) (venue-of ?activity))) @nothing)
        (case (objects-in [?target ?aux] ?activity) @true)
        (else @false)))

; A PART IS HELD FROM ITS ONE BEGINNING TO ITS ONE END. Where an act is the whole of it - the attending of
; an occasion, the work of a shift, a give and its receive, the reporting of a crime - it is that act, from
; its start to its end, however it ends. Where a man stays on beside or after the act - in a talk, at the
; table when he has eaten, in the pub between two glasses - it is a belief of his, and it ends at the first
; of: an act that leaves the activity starts (leave-part, which the engine asks once, on that start); the
; activity is over; he can be in it no longer (thinks/talk-over-think.mc, thinks/linger-think.mc,
; thinks/shift-customer-think.mc).

; (leave-part ?activity ?act) - the act ?act, which leaves the running activity ?activity, starts: @self
; takes part in ?activity no more.
(define-func /leave-part leave-part (?activity ?act)
  (if (is-a ?activity talk)
      (then (clear-participant ?activity))
      (else (for-each ?part (every {@self take-part ?activity ?})
              (end-belief ?part)))))

; (leave-act ?activity ?act) - the act by which @self takes his leave of the running activity ?activity
; before he does ?act outside it: his goodbye to a talk he has his leave to take of (leave-due,
; funcs/talk.mc); @nothing for an activity he leaves by going. Before each selection the engine asks it
; of each act not yet begun that would end his part in an activity, and proposes what it answers as that
; act's preparation, the act waiting until he has taken his leave (tasks/say-goodbye-task.mc).
(define-func /leave-act leave-act (?activity ?act)
  (flip (and (is-a ?activity talk) (leave-due ?activity)) {@self say-goodbye ?activity ?act} @nothing))

; (taking-part) - the activities @self takes part in now beyond his running acts, as a list: those he
; holds a role in ({@self take-part <activity> <role>}: a shift's worker or customer, a meal's diner) and
; the talks he is a participant of. With the activities his running acts are in, it is what task
; selection's test 0 ranges over.
(define-func /taking-part taking-part ()
  (concat (every <{@self take-part @o ?}>) (every <{@o participant @self}>)))

; (held-role ?role) - the activity @self holds the role ?role in, as he holds it, or @nothing: the
; shift whose worker or customer he is.
(define-func held-role (?role)
  (bind ?hr-part (any /most-substantial {@self take-part ? ?role}))
  (flip (is-belief ?hr-part) ?hr-part.target @nothing))

; (within-activity ?activity) - the activity ?activity is PART OF now, as @self holds it, which task
; selection follows up to the one part of none, its lineage: two top-tasks never compete when one's
; activity is the other's or in its lineage; two siblings within one parent do. It is the activity it
; was started within (started-within: the one the hail or the first bite that began it was a part of),
; while every man he knows takes part in it takes part in that one too - the supper two men in a talk
; sat down at, while both still sit at it; an exchange is part of the talk he is in while its giver
; and the man offered are both in it.
(define-func /activity-parent within-activity (?activity)
  (bind ?wa-within (flip (is-a ?activity exchange) (what-talk @self) (started-within ?activity)))
  (flip (and (substantial ?wa-within) (objects-in (activity-men ?activity) ?wa-within)) ?wa-within @nothing))

; (objects-in ?objects ?activity) - every one of ?objects, the args of an act or the men taking part in
; an activity, is in ?activity (object-in).
(define-func objects-in (?objects ?activity)
  (bind ?oi-in @true)
  (for-each ?oi-object ?objects
    (if (not (object-in ?oi-object ?activity))
        (then (bind ?oi-in @false) (break))))
  ?oi-in)

; (object-in ?x ?activity) - ?x, an arg of an act, is in ?activity as @self knows it: @self, a man taking
; part in it (takes-part), the activity itself or one started within it or named by one of its own
; states (its host, its org), a thing held where its holder is, or a thing within its place
; (within-venue). An arg that is no object - a kind, a content relation, a number, nothing - is none of the act's
; objects; task selection passes only the fields that hold objects, never what an act is ABOUT
; (find-out's fact: a @pattern field; the dead man a report is of: a @thing field).
(define-func object-in (?x ?activity)
  (bind ?oi-holder (flip (is-object ?x) (tolerate (spatial ?x held-by)) @nothing))
  (cond (case (not (is-object ?x)) @true)
        (case (eq ?x @self) @true)
        (case (is-a ?x human) (takes-part ?x ?activity))
        (case (eq ?x ?activity) @true)
        (case (is-a ?x activity) (started-within-of ?x ?activity))
        (case (substantial (any {?activity ? ?x})) @true)
        (case (is-object ?oi-holder) (object-in ?oi-holder ?activity))
        (else (within-venue ?x (activity-place ?activity)))))

; (activity-place ?activity) - where things of ?activity lie: an occasion's place (a household's meal is held
; at its kitchen table, a wedding in its house), any other's venue.
(define-func activity-place (?activity)
  (flip (is-a ?activity occasion) (occasion-place-of ?activity) (venue-of ?activity)))

; (started-within-of ?inner ?activity) - ?inner was started within ?activity, however deep, as @self
; holds it.
(define-func started-within-of (?inner ?activity)
  (bind ?swo-within (started-within ?inner))
  (bind ?swo-found @false)
  (repeat k-max-activity-depth
    (if (and (not ?swo-found) (substantial ?swo-within))
        (then (bind ?swo-found (eq ?swo-within ?activity))
              (bind ?swo-within (started-within ?swo-within)))))
  ?swo-found)

; (within-venue ?x ?venue) - ?x, a thing or a space, is ?venue or lies within it, as @self knows where it
; is: in its room for a table or a room, within it for a building or a unit.
(define-func within-venue (?x ?venue)
  (cond (case (unsubstantial ?venue) @false)
        (case (eq ?x ?venue) @true)
        (case (is-a ?venue table) (within-venue ?x (tolerate (spatial ?venue space))))
        (case (is-a ?venue room) (spatial ?x space ?venue))
        (case (is-a ?venue exterior-space) (spatial ?x space ?venue))
        (else (within-place ?x ?venue))))

; (takes-part ?other ?activity) - ?other takes part in ?activity, as @self knows it: a talk's participant,
; or one whose hail is filed into it, which makes him one while it stands; an exchange's giver or the man
; offered; a crime report's participant, its reporter or the law; else by being where it is held
; (present-at).
(define-func takes-part (?other ?activity)
  (cond (case (is-a ?activity talk) (or (in-talk ?other ?activity) (hailing-into ?other ?activity)))
        (case (is-a ?activity exchange) (in-list (exchange-men ?activity) ?other))
        (case (is-a ?activity crime-report) (substantial (any {?activity participant ?other})))
        (case (is-a ?activity impromptu-socializing) (socializing-with ?other ?activity))
        (else (present-at ?other ?activity))))

; (activity-men ?activity) - the men taking part in ?activity as @self knows them: an exchange's by its
; offer record (exchange-men, funcs/exchange.mc), any other's by its participants.
(define-func activity-men (?activity)
  (flip (is-a ?activity exchange) (exchange-men ?activity) (every <{?activity participant @o /pres}>)))

; (hailing-into ?hailer ?talk) - a hail of ?hailer's stands in ?talk.
(define-func hailing-into (?hailer ?talk)
  (bind ?hi-hailing @false)
  (for-each ?hi-hailed (bb-public-members ?talk bbk-hail)
    (if (eq (bb-public-read-rec ?talk bbk-hail ?hi-hailed /hailer) ?hailer)
        (then (bind ?hi-hailing @true) (break))))
  ?hi-hailing)

; How many links of a lineage (within-activity) or a provenance (started-within) are followed.
(define-const k-max-activity-depth 8)

; (present-at ?other ?activity) - ?other, a man, takes part in ?activity by being where it is held, as
; @self knows it: a meal at a table by eating at it (dines-at, funcs/table-meals.mc); any other occasion
; by being at the place it is held; a shift by standing within its venue.
(define-func present-at (?other ?activity)
  (cond (case (is-table-meal ?activity) (dines-at ?other ?activity))
        (case (is-a ?activity occasion) (at-occasion-place ?other (occasion-place-of ?activity)))
        (else (within-venue ?other (venue-of ?activity)))))

; (make-shift ?act ?within) - the shift @self's running own act of it ?act is in, which its driver named
; none for: a customer's (go-drink, buy) where he stands in a building whose kind gives a shift
; customers and holds no worker's role there - the shift held at that venue as he knows it, whose
; customer's role he takes; else the one he holds a worker's role in; @nothing before he is there.
; (make-impromptu-socializing ?act ?within) - the impromptu socializing @self's catch-up or tell-gossip ?act
; makes as it starts when it is part of no activity, its own while it runs. @nothing within
; an activity, of which ?act is then a part.
(define-func make-impromptu-socializing (?act ?within)
  (flip (is-object ?within) @nothing (share-object (o /invent impromptu-socializing))))

; (socializing-with ?other ?activity) - ?other takes part in the impromptu socializing ?activity: a running
; catch-up or tell-gossip of @self's is about him and is that activity's own act.
(define-func socializing-with (?other ?activity)
  (substantial (any {@self catch-up|tell-gossip ?other} (where (eq (act-activity @o) ?activity)))))

(define-func make-shift (?act ?within)
  (bind ?ms-venue (place-holding (tolerate (spatial @self space))))
  (bind ?ms-shift (held-role worker))
  (if (and (not (eq ?act.label work)) (substantial ?ms-venue)
           (serves-customers ?ms-venue) (not (works-on ?ms-venue)))
      (then (o shift {@o venue ?ms-venue}): ?ms-joined
            (take-role ?ms-joined customer)
            (bind ?ms-shift ?ms-joined)))
  ?ms-shift)

; (serves-customers ?venue) - ?venue is a business's premises, a building or a unit, and a shift there
; has customers.
(define-func serves-customers (?venue)
  (and (or (is-a ?venue commercial-building) (is-a ?venue commercial-unit))
       (activity-role-at shift customer ?venue)))

; (works-on ?venue) - @self holds the worker's role in a shift held at ?venue.
(define-func works-on (?venue)
  (substantial (any <working-in @self ? (where (eq (venue-of @o.target) ?venue))>)))
