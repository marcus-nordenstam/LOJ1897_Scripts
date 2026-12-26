; ----------------------------------------------------------------------------
;   sunday-observance: the devout's observance. Devoutness makes worship a standing duty to
;                      his parish (worship-duty); each Sunday turns it into the day's
;                      obligation (sabbath), which this driver reads at the obligation band and
;                      attending discharges (reflexes/obligation-worship-reflex.mc).
; ----------------------------------------------------------------------------


; A devout man's standing duty to his parish, the church org he is a member of, held while he
; is devout.
(think worship-duty
  (belief {@self devoutness ?devoutness}
              {@self age-band youth|young-adult|middle-aged|mature|elderly}
    (role ?church ^church-org {@self member-of ?church}
      (when (>= ?devoutness k-devout-min))
      (effects (maintain-belief {@self duty-to ?church attend-church-service})))))

; Sunday turns the duty into the day's obligation to attend the service, once: an obligation
; discharged today is the day's.
(think service-hours-known
  (role ?church ^church-org {@self member-of ?church}
    (effects (learn-service-hours ?church))))
(think sabbath
  (role ?church {@self duty-to ?church attend-church-service}:?duty
    (when (= (time weekday) k-sunday-weekday))
    (belief (none <obliged-to-worship @self ?church>))
    (bind (last-of <{@self obligation {@self attend-church-service} ?church /past}>:@o) ?last-obligation)
    (when (>= (days-since ?last-obligation) 1))
    (effects
      (begin-belief {@self obligation {@self attend-church-service} ?church /(caused-by ?duty)}))))

; A Sunday gone by unattended: the obligation lapses, and he feels a light guilt over the duty
; lapsed, caused by the duty he still holds.
(think sabbath-lapsed
  (role ?church {@self duty-to ?church attend-church-service}:?duty
                {@self obligation {@self attend-church-service} ?church}:?obligation
    (when (!= (time weekday) k-sunday-weekday))
    (effects
      (feel guilt ?obligation k-lapsed-duty-weight @false k-lapsed-duty-hours @nothing ?duty @nothing)
      (end-belief ?obligation))))

; (time weekday) of a Sunday (1=Sun .. 7=Sat).
(define-const k-sunday-weekday 1)

; The devoutness that makes attending his parish's services a standing duty.
(define-const k-devout-min 0.6)

; learn-service-hours - @self knows the hours of divine service ?church keeps.
(define-func learn-service-hours (?church)
  (for-each-row church-services /(service-hours ?lsh-hours)
    (begin-belief {?church service-hours ?lsh-hours})))
