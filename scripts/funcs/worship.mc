; ----------------------------------------------------------------------------
; worship.mc - a church's hours of divine service, as its members reckon them: whether one is on
; or about to begin.
; ----------------------------------------------------------------------------

(include "../macros/time-macros.mc")

; learn-service-hours - @self knows the hours of divine service ?church keeps.
(define-func learn-service-hours (?church)
  (for-each-row church_services [/service-hours ?lsh-hours]
    (begin-belief {?church service-hours ?lsh-hours})))

; service-due - a service of ?church is on, or about to begin, as @self knows its hours.
(define-func service-due (?church)
  (bind @false ?sd-due)
  (for-each ?sd (every {?church service-hours ?})
    (bind ?sd.target ?sd-hours)
    (if (due ?sd-hours (service-lead-hours) 0)
        (then (bind @true ?sd-due))))
  ?sd-due)
