; ----------------------------------------------------------------------------
; locked-out - men worn out, stood in the street before their own homes with every door of them locked:
;   called-in - his wife is at home: he knocks, she lets him in, and he sleeps in his bed.
;   alone     - nobody is at home: he can do nothing about the door, and he sleeps where he is.
; The funcs are written once here; locked-out-jump.mc runs them.
; ----------------------------------------------------------------------------

(define-func locked-out-lock (?place)
  (for-each ?door (spatial ?place exits /env)
    (set-attr ?door lock-status locked)))

; ?man, who lives in ?home, stands worn out in the street, and every door of his home is locked.
(define-func locked-out-shut-out (?man ?home)
  (bind ?house (spatial ?home building /env))
  (locked-out-lock ?home)
  (locked-out-lock ?house)
  (set-attr ?man fatigue k-fatigue-max)
  (movement-stand-before-door ?man ?house (spatial ?house space /env)))

(define-func locked-out-startup ()
  (seed-property)
  (bind ?town (spatial (head (env-entities pub-building)) space /env))
  (bind ?called-in-home (movement-nth-home ?town 0))
  (bind ?called-in (make-human ?called-in-home lower male))
  (bind ?wife (make-human ?called-in-home lower female))
  (setup-cast called-in ?called-in)
  (setup-cast wife ?wife)
  (locked-out-shut-out ?called-in ?called-in-home)
  (bind ?alone-home (movement-nth-home ?town 1))
  (bind ?alone (make-human ?alone-home lower male))
  (setup-cast alone ?alone)
  (locked-out-shut-out ?alone ?alone-home)
  (initialize-minds)
  (household-knows-home ?called-in ?wife ?called-in-home)
  (household-knows-home ?wife ?called-in ?called-in-home))

(define-func locked-out-validate ()
  (bind ?called-in (setup-cast called-in))
  (expect (> (acts ?called-in KNOCK succ) 0) "called-in: never knocked at his locked door")
  (expect (> (acts (setup-cast wife) let-in succ) 0) "wife: never let her husband in")
  (expect (> (acts ?called-in enter-room-kind succ) 0) "called-in: never came into his bedroom")
  (expect (> (acts ?called-in SLEEP started) 0) "called-in: never slept")
  (bind ?alone (setup-cast alone))
  (expect (= (acts ?alone KNOCK started) 0) "alone: knocked though nobody is at home")
  (expect (> (acts ?alone SLEEP started) 0) "alone: never slept")
  (expect (< (acts ?alone go-to-bed started) 9) "alone: went to his bed again and again"))

(define-setup locked-out
  level "Theatres/demo_tech_level_v2.gr-scene"
  start "1700-01-01"
  inhibit errands want-drink-driver idle-go-home-driver want-work
  make locked-out-startup)
