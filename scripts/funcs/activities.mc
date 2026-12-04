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

; (activity-with ?other) - an activity @self takes part in that ?other takes part in too, as @self
; knows it: one he holds a role in that offers talk, or one without roles that a running task of his
; is part of (an occasion: attending the wedding, eating the meal); @nothing when there is none.
(define-func activity-with (?other)
  (bind @nothing ?shared)
  (for-each ?part (every {@self take-part ? ?})
    (if (and (role-offers ?part.target ?part.auxiliary [k talk]) (present-at ?other ?part.target))
        (then (bind ?part.target ?shared) (break))))
  (if (unsubstantial ?shared)
      (then
        (for-each ?act (every {@self ? ? /pres} (where (is-a @o.label [k task])))
          (bind (act-activity ?act) ?activity)
          (if (and (is-object ?activity) (unsubstantial (any {@self take-part ?activity ?}))
                   (present-at ?other ?activity))
              (then (bind ?activity ?shared) (break))))))
  ?shared)

; (present-at ?other ?activity) - ?other takes part in ?activity by being where it is held, as @self
; knows it: on its premises, when it has some; else, an occasion, at the place it is held.
(define-func present-at (?other ?activity)
  (bind (any {?activity premises ?}) ?premises)
  (cond (case (is-belief ?premises) (within-place ?other ?premises.target))
        (case (is-a ?activity [k occasion]) (at-occasion-place ?other (occasion-place-of ?activity)))
        (else @false)))

; (works-on ?premises) - @self holds the worker's role in a shift held on ?premises.
(define-func works-on (?premises)
  (bind @false ?works)
  (for-each ?part (every {@self take-part ? [k worker]})
    (if (substantial (any {?part.target premises ?premises}))
        (then (bind @true ?works) (break))))
  ?works)
