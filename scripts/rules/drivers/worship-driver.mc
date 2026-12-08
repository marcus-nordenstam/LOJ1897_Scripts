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
  (belief {@self age-band [k youth|young-adult|middle-aged|mature|elderly]}
    (role ?church [k church-org] {@self member-of ?church}
      (when (substantial (service-due ?church))
            (latch-eval (substantial (any {@self company [k lonely|isolated]}))))
      (declare-utility want default)
      (effects (maintain-proposal {@self attend-church-service})))))


(driver sunday-observance-driver
  (role ?church {@self obligation {@self attend-church-service} ?church}
    (when (substantial (service-due ?church)))
    (declare-utility obligation)
    (effects (maintain-proposal {@self attend-church-service}))))

; (service-due ?church): the hours before a service begins a man sets out for church.
(define-const k-service-lead-hours 1.0)

; service-due - the hours of the service of ?church that is on, or about to begin, as @self knows
; them, else @nothing.
(define-func service-due (?church)
  (bind @nothing ?sd-due)
  (for-each ?sd (every {?church service-hours ?})
    (bind ?sd.target ?sd-hours)
    (if (due ?sd-hours k-service-lead-hours 0)
        (then (bind ?sd-hours ?sd-due))))
  ?sd-due)
