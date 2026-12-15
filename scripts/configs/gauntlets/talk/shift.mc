; shift - roles in an activity (funcs/activities.mc): two barmen working the same hours at the town's
; pub share ONE shift, and a thirsty customer drinks in its bar-room. Everyone in its venue, the pub,
; takes part in the shift, the barmen as its workers (work their own act) and the customer as its
; customer (go-drink his own act), and the shift allows talk, so talking there is part of it:
;   barmen   - co-workers, friends from working together, talk with each other between whatever else
;              he does: a talk started within their shift. Under the real clock, a morning with nothing
;              else to take them off, neither one's work is ever interrupted; a week of the jump clock
;              sends each home to bed, so there it is not judged.
;   customer - a stranger to both, he drinks; the barmen get to know him and he them over his drink, a
;              talk started within the shift, and his go-drink is never interrupted for it.
; The funcs are written once here and included by shift-jump.mc and shift-real.mc.

(include "../gauntlet-helpers.mc")
(include "talk.mc")

; ?man holds a job at ?org, whose workplace is ?pub, on shift all day every day: in his own mind, an org
; known by its name and workplace.
(define-func shift-employ (?man ?pub)
  (enter-mind ?man)
  (o [k org] [n Shift Taverners]): ?org
  (begin-belief {?org name [n Shift Taverners]})
  (begin-belief {?org workplace (observe ?pub)})
  (o [k job] {org ?org}): ?job
  (begin-belief {?job org ?org})
  (begin-belief {@self job ?job})
  (begin-belief {?job working-hours (weekly [[k sunday] [k monday] [k tuesday] [k wednesday] [k thursday] [k friday] [k saturday]] #6:00 #22:00)})
  (exit-mind))

(define-func shift-startup ()
  (seed_property)
  (nth 0 (env-entities [k pub-building])): ?pub
  (what-bar-room ?pub): ?bar
  (spatial ?pub space /env): ?town
  (setup-cast pub ?pub)
  (movement-nth-home ?town 0): ?barman-a-home
  (make-human ?barman-a-home [k lower] [k male]): ?barman-a
  (setup-cast barman-a ?barman-a)
  (movement-nth-home ?town 1): ?barman-b-home
  (make-human ?barman-b-home [k lower] [k male]): ?barman-b
  (setup-cast barman-b ?barman-b)
  (movement-nth-home ?town 2): ?customer-home
  (make-human ?customer-home [k lower] [k male]): ?customer
  (setup-cast customer ?customer)
  (initialize-minds)
  (shift-employ ?barman-a ?pub)
  (shift-employ ?barman-b ?pub)
  (talk-befriend ?barman-a ?barman-b)
  (movement-teach ?customer ?pub)
  (relocate ?barman-a (find-spot ?barman-a [/on_floor_of ?bar]))
  (relocate ?barman-b (find-spot ?barman-b [/on_floor_of ?bar] [/near ?barman-a]))
  (relocate ?customer (find-spot ?customer [/on_floor_of ?bar] [/near ?barman-a])))

; (shift-talk-with ?man ?other) - ?man knows a talk he and ?other took part in that was started within
; a shift.
(define-func shift-talk-with (?man ?other)
  (enter-mind ?man)
  (bind (debug-to-mind ?other) ?known)
  (bind @false ?found)
  (if (is-object ?known)
      (then
        (for-each ?part (every {? participant @self /ever})
          (bind ?part.subject ?talk)
          (bind (any {?talk occasion ?}) ?within)
          (if (and (substantial (any {?talk participant ?known /ever}))
                   (is-belief ?within) (is-a ?within.target [k shift]))
              (then (bind @true ?found) (break))))))
  (exit-mind)
  ?found)

; The laws every clock keeps.
(define-func shift-validate ()
  (setup-cast barman-a): ?barman-a
  (setup-cast barman-b): ?barman-b
  (setup-cast customer): ?customer
  (expect (> (acts ?barman-a work started) 0) "barman a: never worked his shift")
  (expect (> (acts ?barman-b work started) 0) "barman b: never worked his shift")
  (expect (or (shift-talk-with ?barman-a ?barman-b) (shift-talk-with ?barman-b ?barman-a))
          "barmen: never talked with each other within their shift")
  (if (real-clock)
      (then
        (expect (= (acts ?barman-a work interrupted) 0) "barman a: his work was interrupted")
        (expect (= (acts ?barman-b work interrupted) 0) "barman b: his work was interrupted")))
  (expect (> (acts ?customer DRINK succ) 0) "customer: never drank")
  (expect (or (shift-talk-with ?customer ?barman-a) (shift-talk-with ?customer ?barman-b))
          "customer: never talked with a barman within the shift")
  (expect (= (acts ?customer go-drink interrupted) 0) "customer: his drinking was interrupted"))
