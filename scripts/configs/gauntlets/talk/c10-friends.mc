; c10 friends - in each of two homes far apart, two friends under one roof, each with news of her own
; the other has not heard: she has just got engaged. The first home is presented (the bubble forms round the first friend): in
; the same room, one seeks the other's company: a hail, a talk, and in it one asks the other "What is
; new?", hears her news and, asked back, tells her own, until the talk falls quiet - then they part, neither with
; anything she still meant to tell the other.
; The second is not: the same hail opens the same talk there, its lines said but never voiced. In
; both, each ends holding the other's news. Seeds state only; the validate func reads.

(include "talk.mc")

(define-list config
  seeds 4242
  start "1700-01-19-06"
  end "1700-01-19-22"
  clock real
  fps 10
  presented first
  level "Theatres/demo_tech_level_v2.grs"
  startup c10-startup)

; The household is primed - everyone under the roof knows the others and that they live there - and
; everything that would take the cast out of the house, busy them elsewhere or open a talk beside the
; one judged (getting acquainted) is inhibited, and so is the wedding each engagement would set her
; planning: what is judged is the talk.
(define-list gauntlet validate c10-validate deadline 3
  inhibit want-drink-driver feel-charitable-driver want-worship-driver want-eat-out-pub-driver
          want-eat-out-restaurant-driver want-provisions-driver gamble-urge-driver
          bored-gamble-driver plan-occasion-driver plan-impromptu-supper-driver
          want-attend-guest-driver want-read-mail-driver want-putter-driver get-acquainted-driver
          honour-betrothal)

(define-func c10-startup ()
  (seed_property)
  (talk-first-home): ?home
  (make-human ?home [k lower] [k female]): ?first
  (setup-cast first ?first)
  (make-human ?home [k lower] [k female]): ?second
  (setup-cast second ?second)
  (talk-far-home ?home): ?far-home
  (make-human ?far-home [k lower] [k female]): ?first-u
  (setup-cast first-u ?first-u)
  (make-human ?far-home [k lower] [k female]): ?second-u
  (setup-cast second-u ?second-u)
  (initialize-minds)
  (talk-household ?home)
  (talk-household ?far-home)
  (talk-befriend ?first ?second)
  (talk-befriend ?first-u ?second-u)
  (talk-third-home ?home ?far-home): ?third-home
  (talk-engage ?first ?third-home [k male])
  (talk-engage ?second ?third-home [k male])
  (talk-engage ?first-u ?third-home [k male])
  (talk-engage ?second-u ?third-home [k male]))

(define-func c10-validate ()
  (setup-cast first): ?first
  (setup-cast second): ?second
  (setup-cast first-u): ?first-u
  (setup-cast second-u): ?second-u
  (expect (presented-lod ?first) "c10: the presented first friend is not presented")
  (expect (unpresented-lod ?first-u) "c10: the far first friend is presented")
  ; The presented pair: the talk's protocol, then what they came to know.
  (expect (> (+ (acts ?first hail succ) (acts ?second hail succ)) 0) "c10: neither sought the other's company")
  (expect (>= (acts ?first SAY succ) 3) "c10: the first said fewer than three things")
  (expect (>= (acts ?second SAY succ) 3) "c10: the second said fewer than three things")
  (expect (or (left-talk ?first) (left-talk ?second)) "c10: neither took her leave")
  (expect (unsubstantial (what-talk ?first)) "c10: the first is still in a talk")
  (expect (unsubstantial (what-talk ?second)) "c10: the second is still in a talk")
  (enter-mind ?first)
  (bind (debug-to-mind ?second) ?firsts-friend)
  (expect (substantial (any {? participant @self /ever})) "c10: the first never held a talk")
  (bind (answered-news-asks ?firsts-friend) ?first-responded)
  (expect (= (spoken-over) 0) "c10: two spoke to the first at once")
  (expect (is-engagement-known ?firsts-friend) "c10: the first does not hold the second's news")
  (expect (not (means-to-tell ?firsts-friend)) "c10: the first parted with something still to tell the second")
  (exit-mind)
  (enter-mind ?second)
  (bind (debug-to-mind ?first) ?seconds-friend)
  (expect (substantial (any {? participant @self /ever})) "c10: the second never held a talk")
  (bind (answered-news-asks ?seconds-friend) ?second-responded)
  (expect (= (spoken-over) 0) "c10: two spoke to the second at once")
  (expect (is-engagement-known ?seconds-friend) "c10: the second does not hold the first's news")
  (expect (not (means-to-tell ?seconds-friend)) "c10: the second parted with something still to tell the first")
  (exit-mind)
  (expect (and ?first-responded ?second-responded) "c10: a friend's 'What is new?' went unanswered")
  ; The unpresented pair: the same protocol on the boards, no lines of it, the same knowledge.
  (expect (> (+ (acts ?first-u hail started) (acts ?second-u hail started)) 0) "c10: the far pair never hailed")
  (enter-mind ?first-u)
  (expect (is-engagement-known (debug-to-mind ?second-u)) "c10: the far first does not hold the far second's news")
  (exit-mind)
  (enter-mind ?second-u)
  (expect (is-engagement-known (debug-to-mind ?first-u)) "c10: the far second does not hold the far first's news")
  (exit-mind))

; (talk-third-home ?a ?b) - the residential unit farthest from both ?a and ?b: a home for
; people the groups know of but who live in neither of their homes.
(define-func talk-third-home (?a ?b)
  (bind @nothing ?third)
  (bind 0.0 ?third-m)
  (for-each ?house (env-entities [k residential-building])
    (head (spatial ?house parts [k unit] /env)): ?unit
    (if (substantial ?unit)
        (then
          (distance (spatial ?unit bounds /env) (spatial ?a bounds /env)): ?unit-a-m
          (distance (spatial ?unit bounds /env) (spatial ?b bounds /env)): ?unit-b-m
          (min ?unit-a-m ?unit-b-m): ?unit-m
          (if (> ?unit-m ?third-m) (then (bind ?unit ?third) (bind ?unit-m ?third-m))))))
  (check (> ?third-m k-talk-apart-m))
  ?third)

; (is-engagement-known ?other) - in a mind: @self knows whom ?other is engaged to.
(define-func is-engagement-known (?other)
  (substantial (any {?other fiancee ?})))

; (answered-news-asks ?other) - in a mind: @self replied to every "What is new?" ?other asked him.
(define-func answered-news-asks (?other)
  (bind @true ?answered)
  (for-each ?line (every {?other SAY ? @self /past})
    (if (and (asks-news ?line) (not (replied-by-me ?line)))
        (then (bind @false ?answered) (break))))
  ?answered)

; (means-to-tell ?other) - in a mind: @self still means to say something to ?other.
(define-func means-to-tell (?other)
  (substantial (any {@self intent {@self SAY ? ?other}})))
