; wedding - two guests at a wedding held in a house, each invited and owing his attendance, stand in
; two of its rooms, out of each other's sight. One owes the other a hail. He walks over to him and hails
; him WITHIN the wedding: the walk stands in for the hail (sees-within-earshot), part of the wedding as
; the hail is, so it never competes with his attending, and the hail is taken up while both still
; attend. Neither leaves the wedding for it. The funcs are written once here and included by
; wedding-jump.mc and wedding-real.mc.

(include "../gauntlet-helpers.mc")

(define-const k-wedding-from-hour 6)

(define-const k-wedding-to-hour 22)

; ?guest is invited by ?host to the wedding ?host holds at ?house today, and owes his attendance: the
; wedding as he holds it.
(define-func wedding-invite (?guest ?host ?house)
  (enter-mind ?guest)
  (observe ?host): ?wi-host
  (o /invent [k wedding]): ?wi-wedding
  (begin-belief {?wi-wedding host ?wi-host})
  (begin-belief {?wi-wedding venue (observe ?house)})
  (begin-belief {?wi-wedding held-on (occasion-held-on (next-lived-date (time date)) k-wedding-from-hour
                                                       k-wedding-to-hour)})
  (begin-belief {?wi-host invite-guest @self ?wi-wedding /succ})
  (begin-belief {@self obligation {@self attend ?wi-wedding} ?wi-host})
  (exit-mind))

; ?caller owes ?owed a hail, and has seen where he stands.
(define-func wedding-owe-hail (?caller ?owed)
  (enter-mind ?caller)
  (observe ?owed): ?woh-owed
  (begin-belief {@self obligation {@self hail ?woh-owed} ?woh-owed})
  (exit-mind))

(define-func wedding-startup ()
  (seed_property)
  (spatial (head (env-entities [k pub-building])) space /env): ?town
  (movement-nth-home ?town 0): ?house
  (spatial ?house rooms /env): ?rooms
  (check (>= (count ?rooms) 2))
  (make-human ?house [k lower] [k female]): ?host
  (cast host ?host)
  (movement-nth-home ?town 1): ?caller-home
  (make-human ?caller-home [k lower] [k male]): ?caller
  (cast caller ?caller)
  (relocate ?caller (find-spot ?caller [/on_floor_of (nth 0 ?rooms)]))
  (movement-nth-home ?town 2): ?owed-home
  (make-human ?owed-home [k lower] [k male]): ?owed
  (cast owed ?owed)
  (relocate ?owed (find-spot ?owed [/on_floor_of (nth 1 ?rooms)]))
  (initialize-minds)
  (wedding-invite ?caller ?host ?house)
  (wedding-invite ?owed ?host ?house)
  (wedding-owe-hail ?caller ?owed))

; (wedding-stayed ?guest) - ?guest attended the wedding and never left it.
(define-func wedding-stayed (?guest)
  (and (> (acts ?guest attend started) 0)
       (= (+ (acts ?guest attend fail) (acts ?guest attend interrupted)) 0)))

; (wedding-hailed-attending ?caller) - ?caller's hail was taken up while he attended: his attendance
; still runs, or ended after the hail did.
(define-func wedding-hailed-attending (?caller)
  (enter-mind ?caller)
  (bind (any {@self hail ? /succ /ever}) ?hail)
  (bind (any {@self attend ? /ever}) ?attend)
  (bind (and (is-belief ?hail) (is-belief ?attend)
             (or (substantial (any {@self attend ? /pres}))
                 (> (elapsed /seconds ?hail) (elapsed /seconds ?attend))))
        ?within)
  (exit-mind)
  ?within)

; (wedding-paid ?caller) - ?caller owes nobody a hail now.
(define-func wedding-paid (?caller)
  (enter-mind ?caller)
  (bind (none {@self obligation {@self hail ?} ?}) ?paid)
  (exit-mind)
  ?paid)

; The laws: he walked over, his hail was taken up while he attended and paid what he owed, and
; neither left the wedding.
(define-func wedding-validate ()
  (cast caller): ?caller
  (cast owed): ?owed
  (expect (> (acts ?caller go-to started) 0) "wedding: the caller never walked over to him")
  (expect (> (acts ?caller hail succ) 0) "wedding: the caller's hail was never taken up")
  (expect (> (acts ?owed take-up succ) 0) "wedding: the man owed never took the hail up")
  (expect (wedding-paid ?caller) "wedding: the hail owed was never paid")
  (expect (wedding-hailed-attending ?caller) "wedding: the hail was not taken up while he attended")
  (expect (wedding-stayed ?caller) "wedding: the caller left the wedding")
  (expect (wedding-stayed ?owed) "wedding: the man owed left the wedding"))
