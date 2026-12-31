; wedding - two guests at a wedding held in a house, each invited and owing his attendance, stand in
; two of its rooms, out of each other's sight. They are friends, and one wonders what the other wants
; of life. The two come together WITHIN the wedding - whichever walks over and hails first, the friend
; who would catch up with him or the man who wonders: the walk stands in for the hail
; (sees-within-earshot), and both are parts of the wedding, so neither competes with attending it - and
; the hail is taken up while both still attend; he has his answer. Neither leaves the wedding for
; it. The funcs are written once here and included by wedding-jump.mc and wedding-real.mc.

(include "talk.mc")

(define-const k-wedding-from-hour 6)

(define-const k-wedding-to-hour 22)

; ?guest is invited by ?host to the wedding ?host holds at ?house today, and owes his attendance: the
; wedding as he holds it.
(define-func wedding-invite (?guest ?host ?house)
  (enter-mind ?guest)
  (observe ?host): ?wi-host
  (o /invent wedding): ?wi-wedding
  (begin-belief {?wi-wedding host ?wi-host})
  (begin-belief {?wi-wedding venue (observe ?house)})
  (begin-belief {?wi-wedding held-on (occasion-held-on (next-lived-date (time date)) k-wedding-from-hour
                                                       k-wedding-to-hour)})
  (begin-belief {?wi-host invite-guest @self ?wi-wedding /succ})
  (begin-belief {@self obligation {@self attend ?wi-wedding} ?wi-host})
  (exit-mind))

(define-func wedding-startup ()
  (seed-property)
  (spatial (head (env-entities pub-building)) space /env): ?town
  (movement-nth-home ?town 0): ?house
  (spatial ?house rooms /env): ?rooms
  (check (>= (count ?rooms) 2))
  (make-human ?house lower female): ?host
  (setup-cast host ?host)
  (movement-nth-home ?town 1): ?caller-home
  (make-human ?caller-home lower male): ?caller
  (setup-cast caller ?caller)
  (relocate ?caller (find-spot ?caller /(on-floor-of (nth 0 ?rooms))))
  (movement-nth-home ?town 2): ?asked-home
  (make-human ?asked-home lower male): ?asked
  (setup-cast asked ?asked)
  (relocate ?asked (find-spot ?asked /(on-floor-of (nth 1 ?rooms))))
  (initialize-minds)
  (wedding-invite ?caller ?host ?house)
  (wedding-invite ?asked ?host ?house)
  (talk-befriend ?caller ?asked)
  (talk-wonder-life-aim ?caller ?asked))

; (wedding-stayed ?guest) - ?guest attended the wedding and never left it.
(define-func wedding-stayed (?guest)
  (and (> (acts ?guest attend started) 0)
       (= (+ (acts ?guest attend fail) (acts ?guest attend interrupted)) 0)))

; (wedding-hailed-attending ?caller) - ?caller's hail was taken up while he attended: his attendance
; still runs, or ended after the hail did.
(define-func wedding-hailed-attending (?caller)
  (enter-mind ?caller)
  (bind ?hail (any /most-substantial {@self hail ? /succ /ever}))
  (bind ?attend (any /most-substantial {@self attend ? /ever}))
  (bind ?within (and (is-belief ?hail) (is-belief ?attend)
                     (or (substantial (any {@self attend ? /pres}))
                         (> (elapsed /seconds ?hail) (elapsed /seconds ?attend)))))
  (exit-mind)
  ?within)

; The laws: one walked over to the other, a hail between them was taken up while its hailer attended,
; the caller had his answer, and neither left the wedding.
(define-func wedding-validate ()
  (setup-cast caller): ?caller
  (setup-cast asked): ?asked
  (expect (> (+ (acts ?caller go-to started) (acts ?asked go-to started)) 0)
          "wedding: neither walked over to the other")
  (expect (> (+ (acts ?caller hail succ) (acts ?asked hail succ)) 0)
          "wedding: no hail between them was taken up")
  (expect (had-life-aim-answer ?caller ?asked) "wedding: the caller never had his answer")
  (expect (or (wedding-hailed-attending ?caller) (wedding-hailed-attending ?asked))
          "wedding: the hail was not taken up while its hailer attended")
  (expect (wedding-stayed ?caller) "wedding: the caller left the wedding")
  (expect (wedding-stayed ?asked) "wedding: the man asked left the wedding"))

(define-setup wedding
  level "Theatres/demo_tech_level_v2.gr-scene"
  start "1700-01-01"
  presented caller
  inhibit feel-charitable-driver want-worship-driver plan-occasion-driver want-read-mail-driver
          want-putter-driver want-eat-out-pub-driver want-eat-out-restaurant-driver want-provisions-driver
          gamble-urge-driver bored-gamble-driver plan-impromptu-supper-driver idle-go-home-driver
          get-acquainted-driver want-drink-driver want-work
  make wedding-startup)
