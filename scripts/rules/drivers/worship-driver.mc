; ----------------------------------------------------------------------------
; worship - the churchgoing drives. Each raises the attend-church-service task
; (tasks/attend-church-service-task.mc), which gets him into a nave and proposes WORSHIP
; there.
;
;   want-worship:      a lonely man's want of company at a service - how keen he is on company,
;                      and how devout, is the act's own utility (act-utility). Lonely as a service
;                      comes due, he goes to it and stays to its end, the company he finds there
;                      notwithstanding.
;   sunday-observance: the devout's observance. Devoutness makes worship a standing duty to
;                      his parish (worship-duty); each Sunday turns it into the day's
;                      obligation (sabbath), which this driver reads at the obligation band and
;                      attending discharges (reflexes/obligation-worship-reflex.mc).
; A third drive, rehabilitation (rehabilitation-driver.mc), raises the same task on a
; disreputable man's 15-day itch; the sources sum on the one proposal.
; ----------------------------------------------------------------------------


(driver want-worship-driver
  (cooldown 3 d try-until-succ)
  (belief {@self age-band youth|young-adult|middle-aged|mature|elderly}
    (role ?church ^church-org {@self member-of ?church}
      (bind (every {?church service-hours ?}).target ?services)
      (when (substantial (service-due ?services)))
      (latch-eval (substantial (any {@self company lonely|isolated})))
      (declare-utility want default)
      (effects (maintain-proposal {@self attend-church-service})))))


(driver sunday-observance-driver
  (role ?church <obliged-to-worship @self ?church>
    (bind (every {?church service-hours ?}).target ?services)
    (when (substantial (service-due ?services)))
    (declare-utility obligation)
    (effects (maintain-proposal {@self attend-church-service}))))

; The hours before a service begins a man sets out for church.
(define-const k-service-lead-hours 1.0)

; (service-due ?services) - the hours, of those ?services, of the service that is on or about to begin,
; else @nothing.
(define-func service-due (?services)
  (bind @nothing ?due)
  (for-each ?hours ?services
    (if (due ?hours k-service-lead-hours 0)
        (then (bind ?hours ?due))))
  ?due)
