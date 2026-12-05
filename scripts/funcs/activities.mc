; ----------------------------------------------------------------------------
; activities.mc - the ACTIVITIES a man takes part in: where each is held (its VENUE), the ROLES its kind
; has and each role's OWN ACT, and what each kind OFFERS.
;
; Every activity is held at a venue, {<activity> venue <place>}: an occasion's is prescribed, a shift's
; is the workplace building, a meal's the table it is eaten at (the room, where it holds none), a talk's
; the smallest space holding its participants when it began (talk-venue, funcs/talk.mc).
; An activity kind has ROLES: how each is held (a role's own think, or his own act of it) and its OWN
; ACT - attending the wedding, attending the talk, eating at the meal, working the shift
; (tables/activity-roles.mc). An own act is the activity's: its (activity ..) names it, or, for a role
; held as {@self take-part <activity> <role>}, the roles table does (role-activity, asked by task
; selection). Each kind OFFERS acts (activity_offers): by their part - the activity-part flags
; (conversation, eating) an act's label carries (its (flags ..)) - and by label, a row of @false taking
; one out. An act is a
; PART of an activity he takes part in when the activity offers it and every object of it is in the
; activity (part-of, asked by task selection for a task that is no activity's own act): a man by taking
; part in it as @self knows it, a thing by lying within its venue. An activity is a part the same way,
; live: a talk of an activity offering conversation, while every man in it takes part in that one too
; (within-activity). A part competes with the activity's other parts, never with its own acts or those
; of what it is part of; an act that is no part of it competes with his whole part in it, and winning
; ends it.
; ----------------------------------------------------------------------------

; (take-role ?activity ?role) - @self takes part in ?activity in ?role, unless he does already.
(define-func take-role (?activity ?role)
  (if (unsubstantial (any {@self take-part ?activity ?role}))
      (then (begin-belief {@self take-part ?activity ?role}))))

; (leave-role ?activity ?role) - @self takes part in ?activity in ?role no more.
(define-func leave-role (?activity ?role)
  (for-each ?part (every {@self take-part ? ?role})
    (if (eq ?part.target ?activity)
        (then (end-belief ?part)))))

; (leave-role-at ?venue ?role) - @self takes part in no activity held at ?venue in ?role.
(define-func leave-role-at (?venue ?role)
  (for-each ?part (every {@self take-part ? ?role})
    (if (eq (venue-of ?part.target) ?venue)
        (then (end-belief ?part)))))

; (venue-of ?activity) - where ?activity is held, as @self holds it, or @nothing.
(define-func venue-of (?activity)
  (bind (any {?activity venue ?}) ?vo-venue)
  (flip (is-belief ?vo-venue) ?vo-venue.target @nothing))

; (role-activity ?label ?target ?aux) - the activity @self holds a role in whose own act is the act ?label
; on ?target and ?aux, every object of it in the activity; @nothing when none is.
(define-func /role-activity role-activity (?label ?target ?aux)
  (bind @nothing ?ra-own)
  (for-each ?ra-part (every {@self take-part ? ?})
    (if (and (role-own-act ?ra-part.target ?ra-part.auxiliary ?label)
             (objects-in ?target ?aux ?ra-part.target))
        (then (bind ?ra-part.target ?ra-own) (break))))
  ?ra-own)

; (role-own-act ?activity ?role ?label) - the act ?label is the own act of ?role in ?activity, as the
; roles table has it for its kind and the kind of its venue.
(define-func role-own-act (?activity ?role ?label)
  (bind (venue-of ?activity) ?roa-venue)
  (bind @false ?roa-own)
  (for-each-row activity_roles [/activity ?roa-kind] [/venue ?roa-venue-kind] [/role ?roa-role] [/act ?roa-act]
    (if (and (eq ?roa-act ?label) (eq ?roa-role ?role) (is-a ?activity ?roa-kind)
             (is-object ?roa-venue) (is-a ?roa-venue ?roa-venue-kind))
        (then (bind @true ?roa-own) (break))))
  ?roa-own)

; (has-role-at ?venue ?role) - an activity held at ?venue has the role ?role: a row of activity_roles
; for the kind of ?venue.
(define-func has-role-at (?venue ?role)
  (bind @false ?hra-has)
  (for-each-row activity_roles [/venue ?hra-kind] [/role ?hra-role]
    (if (and (eq ?hra-role ?role) (is-a ?venue ?hra-kind))
        (then (bind @true ?hra-has) (break))))
  ?hra-has)

; (part-of ?label ?target ?aux) - the deepest activity @self takes part in that the act ?label on ?target
; and ?aux is a part of: it offers the act, and every object of it is in it. @false when one he takes
; part in offers the act but its objects are in none of them - a question put to a man at none, the
; search for him: doing it takes him out; @nothing when none offers it.
(define-func /part-of part-of (?label ?target ?aux)
  (bind (offered-anywhere ?label) ?po-offered)
  (bind (flip ?po-offered (activity-among ?label [?target ?aux] @nothing) @nothing) ?po-part)
  (cond (case (substantial ?po-part) ?po-part)
        (case (and ?po-offered (substantial (activity-among ?label [] @nothing))) @false)
        (else @nothing)))

; (offered-anywhere ?label) - some activity kind offers the act ?label to some role (activity_offers).
(define-func offered-anywhere (?label)
  (bind @false ?oa-offered)
  (for-each-row activity_offers [/offer ?oa-row] [/part ?oa-part]
    (if (and ?oa-part (offer-names ?oa-row ?label))
        (then (bind @true ?oa-offered) (break))))
  ?oa-offered)

; (activity-with ?other) - the deepest activity @self takes part in that offers conversation and that
; ?other takes part in too, as @self knows it: a talk the two begin is started within it.
(define-func activity-with (?other)
  (activity-among [k conversation] [?other] @nothing))

; (activity-holding ?place) - the deepest activity @self takes part in that offers eating and is held
; where ?place, a table or a room, lies, as @self knows it: a meal at a table there is started within it.
(define-func activity-holding (?place)
  (activity-among [k eating] [?place] @nothing))

; (activity-among ?offer ?objects ?besides) - the deepest activity @self takes part in as he knows it - a
; role he holds (a guest's or host's: his obligation to attend an occasion that is on), the talk he is in,
; or one a running task of his is the own act or a part of - that offers ?offer (an act label, an
; activity-part flag, or an activity's kind) and holds every one of ?objects (objects-in), and is not ?besides,
; one of its kind or one started within it; @nothing when there is none.
(define-func activity-among (?offer ?objects ?besides)
  (bind @nothing ?aa-deepest)
  (for-each ?aa-part (every {@self take-part ? ?})
    (bind (deeper-fitting ?aa-part.target ?offer ?objects ?besides ?aa-deepest) ?aa-deepest))
  (for-each ?aa-bound (every {@self obligation {@self attend ?} ?})
    (bind ?aa-bound.target ?aa-attend)
    (bind ?aa-attend.target ?aa-occ)
    (bind (any {?aa-occ held-on ?}) ?aa-on)
    (if (and (is-belief ?aa-on) (due ?aa-on.target 0 0))
        (then (bind (deeper-fitting ?aa-occ ?offer ?objects ?besides ?aa-deepest) ?aa-deepest))))
  (bind (what-talk @self) ?aa-talk)
  (if (substantial ?aa-talk)
      (then (bind (deeper-fitting ?aa-talk ?offer ?objects ?besides ?aa-deepest) ?aa-deepest)))
  (for-each ?aa-act (every {@self ? ? /pres} (where (is-a @o.label [k task])))
    (bind (act-activity ?aa-act) ?aa-activity)
    (if (is-object ?aa-activity)
        (then (bind (deeper-fitting ?aa-activity ?offer ?objects ?besides ?aa-deepest) ?aa-deepest))))
  ?aa-deepest)

; (deeper-fitting ?activity ?offer ?objects ?besides ?than) - ?activity when he is at it (takes-part: a man
; on his way to his shift is not yet at it), it offers ?offer, holds ?objects, is not ?besides, one of its
; kind or one started within it, and is deeper than ?than (deeper-activity); else ?than.
(define-func deeper-fitting (?activity ?offer ?objects ?besides ?than)
  (bind ?than ?df-deepest)
  (if (and (not (one-with ?activity ?besides)) (takes-part @self ?activity) (offers ?activity ?offer)
           (objects-in ?objects ?activity))
      (then (bind (deeper-activity ?activity ?than) ?df-deepest)))
  ?df-deepest)

; (one-with ?activity ?other) - ?activity is ?other, one of its kind, or one started within it; never
; when ?other is @nothing.
(define-func one-with (?activity ?other)
  (and (substantial ?other)
       (or (eq ?activity ?other) (is-a ?activity (kind ?other)) (started-within-of ?activity ?other))))

; (within-activity ?activity) - the activity ?activity is PART OF now, as @self holds it, which task
; selection follows up to the one part of none, its lineage: two top-tasks never compete when one's
; activity is the other's or in its lineage; two siblings within one parent do. An activity whose kind
; carries an activity-part flag (a talk, a meal, an exchange) and whose men taking part he knows is part
; of the deepest activity he takes part in that offers it and that every one of them takes part in - the
; supper two men in a talk sit down to eat at, the talk a thing is handed over in - and of none while
; there is none; any other is part of the one it was started within (started-within).
(define-func /activity-parent within-activity (?activity)
  (bind (activity-men ?activity) ?wa-participants)
  (bind (started-within ?activity) ?wa-within)
  (if (and (has-flag (kind ?activity) conversation eating) (> (count ?wa-participants) 0))
      (then (bind (activity-among (kind ?activity) ?wa-participants ?activity) ?wa-within)))
  ?wa-within)

; (offers ?activity ?offer) - ?activity offers ?offer, an act label, an activity-part flag or an
; activity's kind, to @self in the role he holds in it: a row of activity_offers for its kind, for every
; role ([k activity-role]) or his, naming the label or an activity-part flag it carries, and no row of
; @false naming the label.
(define-func offers (?activity ?offer)
  (bind (any {@self take-part ?activity ?}) ?of-held)
  (bind (flip (is-belief ?of-held) ?of-held.auxiliary [k activity-role]) ?of-role)
  (bind @false ?of-offered)
  (bind @false ?of-excluded)
  (for-each-row activity_offers [/activity ?of-kind] [/role ?of-row-role] [/offer ?of-row] [/part ?of-part]
    (if (and (is-a ?activity ?of-kind) (or (eq ?of-row-role [k activity-role]) (eq ?of-row-role ?of-role))
             (offer-names ?of-row ?offer))
        (then (bind (or ?of-offered ?of-part) ?of-offered)
              (bind (or ?of-excluded (not ?of-part)) ?of-excluded))))
  (and ?of-offered (not ?of-excluded)))

; (offer-names ?row ?offer) - an offer row ?row names ?offer: the same label or part, or an
; activity-part flag the label or the kind ?offer carries.
(define-func offer-names (?row ?offer)
  (cond (case (is-kind ?row)
              (flip (is-kind ?offer) (or (is-a ?offer ?row) (has-flag ?offer ?row)) (has-flag ?offer ?row)))
        (case (is-kind ?offer) @false)
        (else (eq ?row ?offer))))

; (objects-in ?objects ?activity) - every one of ?objects, the args of an act or the men taking part in
; an activity, is in ?activity (object-in).
(define-func objects-in (?objects ?activity)
  (bind @true ?oi-in)
  (for-each ?oi-object ?objects
    (if (not (object-in ?oi-object ?activity))
        (then (bind @false ?oi-in) (break))))
  ?oi-in)

; (object-in ?x ?activity) - ?x, an arg of an act, is in ?activity as @self knows it: @self, a man taking
; part in it (takes-part), the activity itself or one started within it or named by one of its own
; states (its host, its org), a thing held where its holder is, or a thing within its place
; (within-venue). An arg that is no object - a kind, a clause, a number, nothing - is none of the act's
; objects; task selection passes only the fields that hold objects, never what an act is ABOUT
; (find-out's fact: a @pattern field).
(define-func object-in (?x ?activity)
  (bind (flip (is-object ?x) (tolerate (spatial ?x held-by)) @nothing) ?oi-holder)
  (cond (case (not (is-object ?x)) @true)
        (case (eq ?x @self) @true)
        (case (is-a ?x [k human]) (takes-part ?x ?activity))
        (case (eq ?x ?activity) @true)
        (case (is-a ?x [k activity]) (started-within-of ?x ?activity))
        (case (substantial (any {?activity ? ?x})) @true)
        (case (is-object ?oi-holder) (object-in ?oi-holder ?activity))
        (else (within-venue ?x (activity-place ?activity)))))

; (activity-place ?activity) - where things of ?activity lie: an occasion's place (a household's meal is held
; at its kitchen table, a wedding in its house), any other's venue.
(define-func activity-place (?activity)
  (flip (is-a ?activity [k occasion]) (occasion-place-of ?activity) (venue-of ?activity)))

; (started-within-of ?inner ?activity) - ?inner was started within ?activity, however deep, as @self
; holds it.
(define-func started-within-of (?inner ?activity)
  (bind (started-within ?inner) ?swo-within)
  (bind @false ?swo-found)
  (repeat k-max-activity-depth
    (if (and (not ?swo-found) (substantial ?swo-within))
        (then (bind (eq ?swo-within ?activity) ?swo-found)
              (bind (started-within ?swo-within) ?swo-within))))
  ?swo-found)

; (within-venue ?x ?venue) - ?x, a thing or a space, is ?venue or lies within it, as @self knows where it
; is: in its room for a table or a room, within it for a building or a unit.
(define-func within-venue (?x ?venue)
  (cond (case (unsubstantial ?venue) @false)
        (case (eq ?x ?venue) @true)
        (case (is-a ?venue [k table]) (within-venue ?x (tolerate (spatial ?venue space))))
        (case (is-a ?venue [k room]) (spatial ?x space ?venue))
        (case (is-a ?venue [k exterior-space]) (spatial ?x space ?venue))
        (else (within-place ?x ?venue))))

; (takes-part ?other ?activity) - ?other takes part in ?activity, as @self knows it: a talk's participant,
; or one whose hail is filed into it, which makes him one while it stands; an exchange's giver or the man
; offered; else by being where it is held (present-at).
(define-func takes-part (?other ?activity)
  (cond (case (is-a ?activity [k talk]) (or (in-talk ?other ?activity) (hailing-into ?other ?activity)))
        (case (is-a ?activity [k exchange]) (in-list (exchange-men ?activity) ?other))
        (else (present-at ?other ?activity))))

; (activity-men ?activity) - the men taking part in ?activity as @self knows them: an exchange's by its
; offer record (exchange-men, funcs/exchange.mc), any other's by its participants.
(define-func activity-men (?activity)
  (flip (is-a ?activity [k exchange]) (exchange-men ?activity) (every <{?activity participant @o /pres}>)))

; (hailing-into ?hailer ?talk) - a hail of ?hailer's stands in ?talk.
(define-func hailing-into (?hailer ?talk)
  (bind @false ?hi-hailing)
  (for-each ?hi-hailed (bb-public-members ?talk bbk-hail)
    (if (eq (bb-public-read-rec ?talk bbk-hail ?hi-hailed hailer) ?hailer)
        (then (bind @true ?hi-hailing) (break))))
  ?hi-hailing)

; (deeper-activity ?activity ?than) - ?activity when ?than is @nothing or ?activity is part of more
; activities than ?than (activity-depth), as @self holds them; else ?than.
(define-func deeper-activity (?activity ?than)
  (flip (or (unsubstantial ?than) (> (activity-depth ?activity) (activity-depth ?than))) ?activity ?than))

; (activity-depth ?activity) - how many activities ?activity is part of, each part of the next, as @self
; holds them (within-activity).
(define-func activity-depth (?activity)
  (bind 0 ?depth)
  (bind (within-activity ?activity) ?within)
  (repeat k-max-activity-depth
    (if (substantial ?within)
        (then (bind (+ ?depth 1) ?depth)
              (bind (within-activity ?within) ?within))))
  ?depth)

; How many links of a lineage (within-activity) or a provenance (started-within) are followed.
(define-const k-max-activity-depth 8)

; (present-at ?other ?activity) - ?other, a man, takes part in ?activity by being where it is held, as
; @self knows it: a meal at a table by eating at it (dines-at, funcs/table-meals.mc); any other occasion
; by being at the place it is held; a shift by standing within its venue.
(define-func present-at (?other ?activity)
  (cond (case (is-table-meal ?activity) (dines-at ?other ?activity))
        (case (is-a ?activity [k occasion]) (at-occasion-place ?other (occasion-place-of ?activity)))
        (else (within-venue ?other (venue-of ?activity)))))

; (works-on ?venue) - @self holds the worker's role in a shift held at ?venue, or at a unit of it (a
; shopkeeper's shop in its building).
(define-func works-on (?venue)
  (bind @false ?works)
  (for-each ?part (every {@self take-part ? [k worker]})
    (bind (venue-of ?part.target) ?wo-venue)
    (if (and (is-object ?wo-venue) (or (eq ?wo-venue ?venue) (within-place ?wo-venue ?venue)))
        (then (bind @true ?works) (break))))
  ?works)
