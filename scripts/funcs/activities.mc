; ----------------------------------------------------------------------------
; activities.mc - the ROLES by which a man takes part in an activity, and its PREMISES.
;
; An activity kind has ROLES. A man holds one as {@self take-part <activity> <role>}, taken and left
; by the role's own think, which says how he comes to hold it (the shift's: thinks/shift-worker-think.mc,
; thinks/shift-customer-think.mc). A role OFFERS acts (activity_roles, tables/activity-roles.mc): an
; act his role offers is part of the activity (role-activity, which task selection asks of every act
; that declares no (activity ..)), so it never competes with the activity's other acts; a role that
; offers [k talk] starts a talk he has with another who takes part in the activity within it
; (activity-with, note-talk-within in funcs/talk.mc).
; An activity kind may declare PREMISES, {<activity> premises <building>} (the shift's, concepts.mon):
; whoever is on them takes part in it, as @self knows where each man is (present-at).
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

; (leave-role-on ?premises ?role) - @self takes part in no activity held on ?premises in ?role.
(define-func leave-role-on (?premises ?role)
  (for-each ?part (every {@self take-part ? ?role})
    (if (substantial (any {?part.target premises ?premises}))
        (then (end-belief ?part)))))

; (role-activity ?label) - the activity @self takes part in whose role he holds there offers the act
; ?label; @nothing when none does.
(define-func /role-activity role-activity (?label)
  (bind @nothing ?offering)
  (for-each ?part (every {@self take-part ? ?})
    (if (role-offers ?part.target ?part.auxiliary ?label)
        (then (bind ?part.target ?offering) (break))))
  ?offering)

; (role-offers ?activity ?role ?offer) - the role ?role in ?activity offers ?offer, an act label or
; [k talk].
(define-func role-offers (?activity ?role ?offer)
  (and (table-match activity_roles role ?role offers ?offer activity ?ro-kind)
       (is-a ?activity ?ro-kind)))

; (activity-with ?other) - the deepest activity @self takes part in that ?other takes part in too, as
; @self knows it (activity-among): by a role of his that offers talk, or by a running task of his.
(define-func activity-with (?other)
  (activity-among ?other [k talk]))

; (activity-holding ?place) - the deepest activity @self takes part in that is held where ?place, a room
; or a building, lies, as @self knows it (activity-among): on its premises or at its place.
(define-func activity-holding (?place)
  (activity-among ?place @nothing))

; (activity-among ?party ?offer) - the deepest activity @self takes part in that ?party, a man or a
; place, is in as @self knows it (present-at): one he holds a role in that offers ?offer, any role when
; ?offer is @nothing, or one without roles that a running task of his is part of (an occasion: attending
; the wedding, eating the meal); @nothing when there is none.
(define-func activity-among (?party ?offer)
  (bind @nothing ?shared)
  (for-each ?part (every {@self take-part ? ?})
    (if (and (or (unsubstantial ?offer) (role-offers ?part.target ?part.auxiliary ?offer))
             (present-at ?party ?part.target))
        (then (bind (deeper-activity ?part.target ?shared) ?shared))))
  (for-each ?act (every {@self ? ? /pres} (where (is-a @o.label [k task])))
    (bind (act-activity ?act) ?activity)
    (if (and (is-object ?activity) (unsubstantial (any {@self take-part ?activity ?}))
             (present-at ?party ?activity))
        (then (bind (deeper-activity ?activity ?shared) ?shared))))
  ?shared)

; (deeper-activity ?activity ?than) - ?activity when ?than is @nothing or ?activity was started within
; more activities than ?than, as @self holds them; else ?than.
(define-func deeper-activity (?activity ?than)
  (flip (or (unsubstantial ?than) (> (activity-depth ?activity) (activity-depth ?than))) ?activity ?than))

; (activity-depth ?activity) - how many activities ?activity was started within, each within the next,
; as @self holds them (started-within, funcs/talk.mc).
(define-func activity-depth (?activity)
  (bind 0 ?depth)
  (bind (started-within ?activity) ?within)
  (repeat k-max-activity-depth
    (if (substantial ?within)
        (then (bind (+ ?depth 1) ?depth)
              (bind (started-within ?within) ?within))))
  ?depth)

; How many activities deep one may be started within another, as task selection follows them.
(define-const k-max-activity-depth 8)

; (present-at ?other ?activity) - ?other takes part in ?activity, or lies in it, by being where it is
; held, as @self knows it: on its premises, when it has some; a meal at a table, eating at it
; (dines-at, funcs/table-meals.mc); else, an occasion, at the place it is held.
(define-func present-at (?other ?activity)
  (bind (any {?activity premises ?}) ?premises)
  (cond (case (is-belief ?premises) (within-place ?other ?premises.target))
        (case (is-table-meal ?activity) (dines-at ?other ?activity))
        (case (is-a ?activity [k occasion]) (at-occasion-place ?other (occasion-place-of ?activity)))
        (else @false)))

; (works-on ?premises) - @self holds the worker's role in a shift held on ?premises, or on a unit of
; them (a shopkeeper's shop in its building).
(define-func works-on (?premises)
  (bind @false ?works)
  (for-each ?part (every {@self take-part ? [k worker]})
    (bind (any {?part.target premises ?}) ?wo-premises)
    (if (and (is-belief ?wo-premises)
             (or (eq ?wo-premises.target ?premises) (within-place ?wo-premises.target ?premises)))
        (then (bind @true ?works) (break))))
  ?works)
