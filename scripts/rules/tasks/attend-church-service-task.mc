; ----------------------------------------------------------------------------
; attend-church-service - a service of his church, in the nave of a church. Raised by want-worship,
; sunday-observance and rehabilitation from the hour before a service begins. It requires that he
; stands in a nave for as long as it runs (stands-in-room-of), which enter-room-kind achieves and
; again whenever something takes him out; there he WORSHIPs, from taking his place until the
; service ends. Its drivers let it go as the service ends, and it is done if he worshipped.
; ----------------------------------------------------------------------------

(task {@self attend-church-service}:?attend-church-service
  (belief-timeout 2 h)
  (construed-act social-act)
  (running-requirements (stands-in-room-of nave church-building))
  (cease (if {@self WORSHIP /succ /(caused-by ?attend-church-service)}
             (then (set-outcome ?attend-church-service /succ))))
  (try
    (role ?church ^church-org {@self member-of ?church}
      (bind (every {?church service-hours ?}).target ?services)
      (when (service-due ?services): ?hours)
      (when (substantial ?hours))
      (effects (maintain-proposal {@self WORSHIP ?hours})))))
