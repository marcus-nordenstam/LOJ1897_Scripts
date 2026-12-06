; ----------------------------------------------------------------------------
; shift-customer (think) - @self holds the CUSTOMER's role in the shift held at the building he stands
; in, when its kind has customers (a pub, a shop: tables/activity-roles.mc) and he holds no worker's role
; there: the shift held at that venue as he knows it, which he knows by it alone. Its own act is the
; customer's (go-drink in a pub, buy in a shop).
; ----------------------------------------------------------------------------

(think shift-customer
  (role ?venue [k commercial-building] (spatial @self building ?venue)
                                       (has-role-at ?venue [k customer])
    (when (poll (not (works-on ?venue))))
    (effects (take-role (o [k shift] {@o venue ?venue}) [k customer]))
    (cease (leave-role-at ?venue [k customer]))))
