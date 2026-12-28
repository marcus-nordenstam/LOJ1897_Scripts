; ----------------------------------------------------------------------------
; attend-church-service - a service of his church, in the nave of a church. Raised by want-worship,
; sunday-observance and rehabilitation from the hour before a service begins. It requires that he
; stands in a nave for as long as it runs (stands-in-room-of), which enter-room-kind achieves and
; again whenever something takes him out; there he WORSHIPs, from taking his place until the
; service ends.
; ----------------------------------------------------------------------------

(task {@self attend-church-service}:?attend-church-service
  (try-again-after 1 h)
  (belief-timeout 2 h)
  (construed-act social-act)
  (running-requirements (stands-in-room-of nave church-building))
  (try
    (role ?church ^church-org {@self member-of ?church}
      (bind ?services (every {?church service-hours ?}).target)
      (when (service-due ?services): ?hours)
      (when (substantial ?hours))
      (effects (maintain-proposal {@self WORSHIP ?hours})))))
