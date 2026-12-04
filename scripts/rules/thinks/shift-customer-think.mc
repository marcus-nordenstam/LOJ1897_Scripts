; ----------------------------------------------------------------------------
; shift-customer (think) - @self holds the CUSTOMER's role in the shift of the business premises he
; stands in, a commercial building, while he holds no worker's role there: the shift held on those
; premises as he knows it, which he knows by them alone. What the role offers is the shift's
; (tables/activity-roles.mc, funcs/activities.mc).
; ----------------------------------------------------------------------------

(think shift-customer
  (role ?premises [k commercial-building] (spatial @self building ?premises)
    (when (poll (not (works-on ?premises))))
    (effects (take-role (o [k shift] {@o premises ?premises}) [k customer]))
    (cease (leave-role-on ?premises [k customer]))))
