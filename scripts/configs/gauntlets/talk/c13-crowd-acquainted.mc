; c13 crowd getting acquainted - in each of two pubs far apart, eighteen strangers, each from a home of
; his own, stand in the bar-room, every one of them free to get to know the rest: a pub is where strangers get acquainted
; (tables/propriety.mc). Getting acquainted is asking - a man's name, then what he does - and never
; telling. The first pub is presented (the bubble forms round its first man): each would hail the
; nearest stranger, many of them the same one, in the same minute. One man's hail stands on another
; at a time and the rest wait their turn (sync, tasks/hail-task.mc), so nobody is hailed by a crowd
; (audit-hailed-by-many) and no answer rule is cast once per hailer past what a crowd can hold; and
; every hail is answered, taken up or turned down, none left to lapse while the man hailed was free
; to answer it (audit-unanswered-hail). The second is not, and gets acquainted the same way, its hails
; and answers on the boards with none of them said, each question and its answers one line each way.
; In both, more than half the crowd gets acquainted with someone, and a man holds another an
; acquaintance only knowing his name and what he does. Seeds state only; the validate func reads.

(include "talk.mc")

(define-list config
  seeds 4242
  start "1700-01-19-06"
  end "1700-01-19-22"
  clock real
  fps 10
  presented crowd-first
  level "Theatres/demo_tech_level_v2.grs"
  startup c13-startup)

; Everything that would take the crowd out of the pub or busy them elsewhere is inhibited: what is
; judged is a crowd getting acquainted.
(define-list gauntlet validate c13-validate deadline 8
  inhibit want-drink-driver feel-charitable-driver want-worship-driver want-eat-out-pub-driver
          want-eat-out-restaurant-driver want-provisions-driver gamble-urge-driver
          bored-gamble-driver plan-occasion-driver plan-impromptu-supper-driver
          want-attend-guest-driver want-read-mail-driver want-putter-driver want-work
          idle-go-home-driver sleep-driver
          household-rest-driver household-retreat-driver household-read-driver household-table-driver
          want-to-know-driver)

(define-const k-c13-crowd 18)

; (c13-far-pub ?near) - the pub farthest from ?near: the unpresented crowd's, out of the presented
; crowd's bubble and earshot.
(define-func c13-far-pub (?near)
  (bind @nothing ?far)
  (bind 0.0 ?far-m)
  (for-each ?pub (env-entities [k pub-building])
    (distance (spatial ?pub bounds /env) (spatial ?near bounds /env)): ?pub-m
    (if (> ?pub-m ?far-m) (then (bind ?pub ?far) (bind ?pub-m ?far-m))))
  (check (> ?far-m k-talk-apart-m))
  ?far)

; (c13-homes ?skip) - k-c13-crowd residential units, past the first ?skip: a chapel is a residential
; building too, and has none.
(define-func c13-homes (?skip)
  (bind (concat) ?homes)
  (bind 0 ?seen)
  (for-each ?house (env-entities [k residential-building])
    (head (spatial ?house parts [k unit] /env)): ?unit
    (if (substantial ?unit)
        (then (if (and (>= ?seen ?skip) (< (count ?homes) k-c13-crowd))
                  (then (bind (concat ?homes ?unit) ?homes)))
              (bind (+ ?seen 1) ?seen))))
  (check (= (count ?homes) k-c13-crowd))
  ?homes)

; (c13-crowd ?homes ?bar) - eighteen strangers, one living in each of ?homes so no two share a roof, its
; first a man, stood in the bar-room ?bar; returns the first.
(define-func c13-crowd (?homes ?bar)
  (make-human (head ?homes) [k lower] [k male]): ?c13-first
  (relocate ?c13-first (find-spot ?c13-first [/on_floor_of ?bar]))
  (bind 0 ?c13-i)
  (for-each ?c13-home ?homes
    (if (> ?c13-i 0)
        (then
          (make-human ?c13-home [k lower] (flip (eq (modulo ?c13-i 2) 0) [k male] [k female])): ?c13-other
          (relocate ?c13-other (find-spot ?c13-other [/on_floor_of ?bar] [/near ?c13-first]))))
    (bind (+ ?c13-i 1) ?c13-i))
  ?c13-first)

; (c13-in-pub ?pub) - every man stood in ?pub's bar-room at the start.
(define-func c13-in-pub (?pub)
  (bind (concat) ?crowd)
  (for-each ?c13-a (env-entities [k human])
    (if (eq (spatial ?c13-a building /env) ?pub)
        (then (bind (concat ?crowd ?c13-a) ?crowd))))
  ?crowd)

(define-func c13-startup ()
  (seed_property)
  (nth 0 (env-entities [k pub-building])): ?pub
  (c13-far-pub ?pub): ?far-pub
  (c13-crowd (c13-homes 0) (what-bar-room ?pub)): ?first
  (setup-cast crowd-first ?first)
  (c13-crowd (c13-homes k-c13-crowd) (what-bar-room ?far-pub)): ?first-u
  (setup-cast crowd-first-u ?first-u)
  (initialize-minds))

; (c13-acquainted-count ?crowd) - how many of ?crowd hold another of it an acquaintance.
(define-func c13-acquainted-count (?crowd)
  (bind 0 ?c13-acquainted)
  (for-each ?c13-a ?crowd
    (bind @false ?c13-met)
    (enter-mind ?c13-a)
    (for-each ?c13-b ?crowd
      (if (and (neq ?c13-a ?c13-b) (substantial (any {@self acquaintance (debug-to-mind ?c13-b)})))
          (then (bind @true ?c13-met) (break))))
    (exit-mind)
    (if ?c13-met (then (bind (+ ?c13-acquainted 1) ?c13-acquainted))))
  ?c13-acquainted)

; (c13-unknown-count ?crowd) - how many acquaintances in ?crowd are held without knowing the man's name
; or what he does.
(define-func c13-unknown-count (?crowd)
  (bind 0 ?c13-unknown)
  (for-each ?c13-a ?crowd
    (enter-mind ?c13-a)
    (for-each ?c13-b ?crowd
      (if (neq ?c13-a ?c13-b)
          (then
            (bind (debug-to-mind ?c13-b) ?c13-other)
            (if (and (substantial (any {@self acquaintance ?c13-other})) (not (and (substantial (any {?c13-other name ?})) (job-known ?c13-other))))
                (then (bind (+ ?c13-unknown 1) ?c13-unknown))))))
    (exit-mind))
  ?c13-unknown)

(define-func c13-validate ()
  (setup-cast crowd-first): ?first
  (setup-cast crowd-first-u): ?first-u
  (bind (c13-in-pub (spatial ?first building /env)) ?crowd)
  (bind (c13-in-pub (spatial ?first-u building /env)) ?crowd-u)
  (expect (presented-lod ?first) "c13: the presented crowd's first man is not presented")
  (expect (unpresented-lod ?first-u) "c13: the far crowd's first man is presented")
  (expect (> (c13-acquainted-count ?crowd) (/ k-c13-crowd 2)) "c13: half the presented crowd or fewer got acquainted with anyone")
  (expect (= (c13-unknown-count ?crowd) 0) "c13: an acquaintance in the presented crowd held unknown")
  (expect (> (c13-acquainted-count ?crowd-u) (/ k-c13-crowd 2)) "c13: half the far crowd or fewer got acquainted with anyone")
  (expect (= (c13-unknown-count ?crowd-u) 0) "c13: an acquaintance in the far crowd held unknown"))
