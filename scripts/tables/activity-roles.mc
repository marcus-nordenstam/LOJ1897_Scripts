; ----------------------------------------------------------------------------
; activity_roles.mc - what each role of an activity kind OFFERS (funcs/activities.mc): an act a man's
; role offers is part of the activity he holds it in, and [k talk] makes a talk he has with another
; who takes part in it started within it. How he comes to hold a role is its own think's.
;
;   activity - the activity kind.
;   role     - the activity-role (concepts.mon).
;   offers   - an act label, or [k talk].
; ----------------------------------------------------------------------------

(define-table activity_roles
  (fields activity role offers)
  ; A shift (thinks/shift-worker-think.mc, thinks/shift-customer-think.mc): its worker works it and
  ; talks with whoever is on its premises, customers and co-workers; a customer drinks, buys and talks
  ; with the worker and the other customers there.
  (record [k shift] [k worker] work)
  (record [k shift] [k worker] [k talk])
  (record [k shift] [k customer] go-drink)
  (record [k shift] [k customer] buy)
  (record [k shift] [k customer] [k talk]))
