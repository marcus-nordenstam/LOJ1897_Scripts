; ----------------------------------------------------------------------------
; activity-roles.mc - each activity kind's ROLES held as {@self take-part <activity> <role>}, with each
; role's OWN ACT, and what each kind OFFERS (funcs/activities.mc).
;
; activity_roles - a role held by its own think, and its own act:
;   activity - the activity kind.
;   venue    - the kind of place it is held at.
;   role     - the activity-role (concepts.mon).
;   act      - the role's own act, its label.
; The roles whose own act names its activity itself are not rows: the guest's and the host's attend
; ?occ, the couple's wed, the eater's eat (meal-at), the talk participant's take-talk-spot ?talk, his
; say-goodbye and his lines (SAY), each by its (activity ..).
;
; activity_offers - the acts an activity kind offers, each a PART of it when every object of it is in it:
;   activity - the activity kind.
;   role     - the role it is offered to, [k activity-role] for every role.
;   offer    - an activity-part flag (concepts.mon), every act whose label carries it, or an act label.
;   part     - @true, or @false to take an act out of what the rows of its kind offer.
; An act no row offers is no part of the activity: doing it competes with his whole part in it, and
; doing it ends his part (leaving).
; ----------------------------------------------------------------------------

(define-table activity_roles
  (fields activity venue role act)
  ; A shift (thinks/shift-worker-think.mc, thinks/shift-customer-think.mc): its worker works it, wherever
  ; it is held; a pub's customer drinks there, a shop's buys there. A church, an office, a bank, a police
  ; station have no customer.
  (record [k shift] [k building] [k worker] work)
  (record [k shift] [k pub-building] [k customer] go-drink)
  (record [k shift] [k shop] [k customer] buy))

(define-table activity_offers
  (fields activity role offer part)
  ; A talk: speaking with whoever is in it, or whose hail is filed into it.
  (record [k talk] [k activity-role] [k conversation] @true)
  ; A meal at a table, a household's or any other: eating, and talk among those eating at it.
  (record [k meal] [k activity-role] [k conversation] @true)
  (record [k meal] [k activity-role] [k eating] @true)
  ; A wedding or a party: talk among its guests, and the feast.
  (record [k wedding] [k activity-role] [k conversation] @true)
  (record [k wedding] [k activity-role] [k eating] @true)
  (record [k dinner-party] [k activity-role] [k conversation] @true)
  (record [k dinner-party] [k activity-role] [k eating] @true)
  (record [k engagement-party] [k activity-role] [k conversation] @true)
  (record [k engagement-party] [k activity-role] [k eating] @true)
  (record [k birthday-party] [k activity-role] [k conversation] @true)
  (record [k birthday-party] [k activity-role] [k eating] @true)
  ; A shift: talk among whoever is in its venue, workers and customers; a pub's customer eats his supper
  ; there. A worker's lunch is its own meal, started within the shift (thinks/work-lunch-think.mc).
  (record [k shift] [k activity-role] [k conversation] @true)
  (record [k shift] [k customer] [k eating] @true))
