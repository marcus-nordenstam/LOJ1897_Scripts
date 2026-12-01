; ----------------------------------------------------------------------------
; time-consts.mc - clock and shift tunables.
; ----------------------------------------------------------------------------



; (on-shift ?hours): the hours before a shift starts a man sets out for work.
(define-const k-work-lead-hours 2.0)

; (service-due ?church): the hours before a service begins a man sets out for church.
(define-const k-service-lead-hours 1.0)

; (time weekday) of a Sunday (1=Sun .. 7=Sat).
(define-const k-sunday-weekday 1)
