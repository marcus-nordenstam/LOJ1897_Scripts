; ----------------------------------------------------------------------------
; shift-customer (think) - @self holds the CUSTOMER's role in the shift held at the building he stands
; in, when the shift has customers at a venue of its kind (the shift's (.role customer ..), ontology/
; concepts.mon: a pub, a shop) and he holds no worker's role there: the shift held at that venue as he
; knows it, which he knows by it alone. His own act there is the one the role names for its kind
; (go-drink in a pub, buy in a shop).
; ----------------------------------------------------------------------------

(think shift-customer
  (role ?venue ^commercial-building (spatial @self building ?venue)
                                       (activity-role-at shift customer ?venue)
    (when (poll (not (works-on ?venue))))
    (effects (take-role (o shift {@o venue ?venue}) customer))
    (cease (leave-role-at ?venue customer))))
