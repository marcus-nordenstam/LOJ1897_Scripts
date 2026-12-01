; c13 crowd getting acquainted - in each of two homes far apart, eighteen under one roof who know one
; another only by name, every one of them wanting to get acquainted. The first home is presented (the
; bubble forms round its first man): each would hail the one whose pursuit has the most utility, many of them the
; same one, in the same minute. One man's hail stands on another at a time and the rest wait their
; turn (sync, tasks/hail-task.mc), so nobody is hailed by a crowd (audit-hailed-by-many) and no
; answer rule is cast once per hailer past what a crowd can hold; and every hail is answered, taken up
; or turned down, none left to lapse while the man hailed was free to answer it (audit-unanswered-hail).
; The second is not, and gets acquainted the same way, its hails and answers on the boards with none
; of them said. In both, more than half the crowd gets acquainted with someone, and whoever a man got
; acquainted with holds a fact about him he disclosed. Seeds state only; the validate func reads.

(include "talk.mc")

(define-list config
  seeds 4242
  start 1700-01-19-06
  end 1700-01-19-22
  clock real
  fps 10
  presented crowd-first
  level "Theatres/demo_tech_level_v2.grs"
  startup c13-startup)

; The household is primed - everyone under the roof knows the others by name, that they live
; there, and is acquainted with them, so each wants to get to know the rest - and everything that would take the cast out of the house or busy them elsewhere is
; inhibited: what is judged is a crowd getting acquainted.
(define-list gauntlet validate c13-validate deadline 17
  inhibit want-drink-driver feel-charitable-driver want-worship-driver want-eat-out-pub-driver
          want-eat-out-restaurant-driver want-provisions-driver gamble-urge-driver
          bored-gamble-driver plan-occasion-driver plan-impromptu-supper-driver
          want-attend-guest-driver want-read-mail-driver want-putter-driver want-work)

(define-const k-c13-crowd 18)

; (c13-crowd ?home) - the crowd under ?home's roof, its first a man; returns him.
(define-func c13-crowd (?home)
  (make-human ?home [k lower] [k male]): ?c13-first
  (bind 1 ?c13-i)
  (repeat (- k-c13-crowd 1)
    (make-human ?home [k lower] (flip (eq (modulo ?c13-i 2) 0) [k male] [k female]))
    (bind (+ ?c13-i 1) ?c13-i))
  ?c13-first)

; (c13-seat-household ?home) - the first woman under ?home's roof is seated in its household, as the
; town's bring-up seats one: she holds its meal hours, so its supper hour is known and nobody spends
; the day asking for it.
(define-func c13-seat-household (?home)
  (for-each ?c13-w (env-entities [k human])
    (if (and (spatial ?c13-w unit ?home /env) (= (attr ?c13-w gender) [k female]))
        (then (found-household ?c13-w) (break)))))

; (c13-acquaint-household ?home) - everyone under ?home's roof is acquainted with every other one.
(define-func c13-acquaint-household (?home)
  (for-each ?c13-a (env-entities [k human])
    (if (spatial ?c13-a unit ?home /env)
        (then
          (for-each ?c13-b (env-entities [k human])
            (if (and (neq ?c13-a ?c13-b) (spatial ?c13-b unit ?home /env))
                (then
                  (enter-mind ?c13-a)
                  (observe ?c13-b): ?c13-other
                  (begin-belief {@self acquaintance ?c13-other})
                  (exit-mind))))))))

(define-func c13-startup ()
  (seed_property)
  (talk-first-home): ?home
  (c13-crowd ?home): ?first
  (cast crowd-first ?first)
  (talk-far-home ?home): ?far-home
  (c13-crowd ?far-home): ?first-u
  (cast crowd-first-u ?first-u)
  (initialize-minds)
  (talk-household ?home)
  (talk-household ?far-home)
  (c13-acquaint-household ?home)
  (c13-acquaint-household ?far-home)
  (c13-seat-household ?home)
  (c13-seat-household ?far-home))

; (got-acquainted-with ?other) - in a mind: @self got acquainted with ?other.
(define-func got-acquainted-with (?other)
  (substantial (any {@self get-acquainted ?other /succ /ever})))

; (c13-acquainted-count ?home) - how many under ?home's roof got acquainted with someone under it: a
; get-acquainted of his concluded /succ, or another's with him did.
(define-func c13-acquainted-count (?home)
  (bind 0 ?c13-acquainted)
  (for-each ?c13-a (env-entities [k human])
    (if (spatial ?c13-a unit ?home /env)
        (then
          (bind @false ?c13-met)
          (for-each ?c13-b (env-entities [k human])
            (if (and (neq ?c13-a ?c13-b) (spatial ?c13-b unit ?home /env))
                (then
                  (enter-mind ?c13-a)
                  (bind (got-acquainted-with (debug-to-mind ?c13-b)) ?c13-mine)
                  (exit-mind)
                  (enter-mind ?c13-b)
                  (bind (got-acquainted-with (debug-to-mind ?c13-a)) ?c13-theirs)
                  (exit-mind)
                  (if (or ?c13-mine ?c13-theirs)
                      (then (bind @true ?c13-met) (break))))))
          (if ?c13-met (then (bind (+ ?c13-acquainted 1) ?c13-acquainted))))))
  ?c13-acquainted)

; (is-disclosure-held ?other) - in a mind: @self holds a self-disclosable fact of ?other's.
(define-func is-disclosure-held (?other)
  (substantial (any {?other (facet-labels self-disclosable) ?})))

; (c13-untold-count ?home) - how many under ?home's roof got acquainted with one who holds no fact
; about him.
(define-func c13-untold-count (?home)
  (bind 0 ?c13-untold)
  (for-each ?c13-a (env-entities [k human])
    (if (spatial ?c13-a unit ?home /env)
        (then
          (for-each ?c13-b (env-entities [k human])
            (if (and (neq ?c13-a ?c13-b) (spatial ?c13-b unit ?home /env))
                (then
                  (enter-mind ?c13-a)
                  (bind (got-acquainted-with (debug-to-mind ?c13-b)) ?c13-acquainted)
                  (exit-mind)
                  (enter-mind ?c13-b)
                  (bind (is-disclosure-held (debug-to-mind ?c13-a)) ?c13-disclosed)
                  (exit-mind)
                  (if (and ?c13-acquainted (not ?c13-disclosed))
                      (then (bind (+ ?c13-untold 1) ?c13-untold)))))))))
  ?c13-untold)

(define-func c13-validate ()
  (cast crowd-first): ?first
  (cast crowd-first-u): ?first-u
  (talk-first-home): ?home
  (talk-far-home ?home): ?far-home
  (expect (presented-lod ?first) "c13: the presented crowd's first man is not presented")
  (expect (unpresented-lod ?first-u) "c13: the far crowd's first man is presented")
  ; The presented crowd: every hail answered is audit-unanswered-hail's, counted as it stands.
  (expect (> (c13-acquainted-count ?home) (/ k-c13-crowd 2)) "c13: half the presented crowd or fewer got acquainted with anyone")
  (expect (= (c13-untold-count ?home) 0) "c13: one the presented crowd got acquainted with holds no fact about him")
  ; The unpresented crowd: the same hails on the boards, no lines of them, the same knowledge.
  (expect (> (c13-acquainted-count ?far-home) (/ k-c13-crowd 2)) "c13: half the far crowd or fewer got acquainted with anyone")
  (expect (= (c13-untold-count ?far-home) 0) "c13: one the far crowd got acquainted with holds no fact about him"))
