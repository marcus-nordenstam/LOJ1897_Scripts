; c10 friends - in each of two homes far apart, two friends under one roof, each with news of her own
; the other has not heard: she has just got engaged. The first home is presented (the bubble forms round the first friend): in
; the same room, one seeks the other's company: a hail, a talk, and in it each tells her news
; and asks the other's, one line at a time, until neither has anything left to say - then they part.
; The second is not: there is no hail and no talk, each tells the other straight out. In both, each
; ends holding the other's news. Seeds state only; the validate func reads.

(include "talk.mc")

(define-list config
  seeds 4242
  start 1700-01-19-06
  end 1700-01-19-22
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
  (cast first ?first)
  (make-human ?home [k lower] [k female]): ?second
  (cast second ?second)
  (talk-far-home ?home): ?far-home
  (make-human ?far-home [k lower] [k female]): ?first-u
  (cast first-u ?first-u)
  (make-human ?far-home [k lower] [k female]): ?second-u
  (cast second-u ?second-u)
  (initialize-minds)
  (talk-household ?home)
  (talk-household ?far-home)
  (talk-befriend ?first ?second)
  (talk-befriend ?first-u ?second-u)
  (talk-third-home ?home ?far-home): ?third-home
  (talk-engage ?first ?third-home)
  (talk-engage ?second ?third-home)
  (talk-engage ?first-u ?third-home)
  (talk-engage ?second-u ?third-home))

(define-func c10-validate ()
  (cast first): ?first
  (cast second): ?second
  (cast first-u): ?first-u
  (cast second-u): ?second-u
  (expect (presented-lod ?first) "c10: the presented first friend is not presented")
  (expect (unpresented-lod ?first-u) "c10: the far first friend is presented")
  ; The presented pair: the talk's protocol, then what they came to know.
  (expect (> (+ (acts ?first hail succ) (acts ?second hail succ)) 0) "c10: neither sought the other's company")
  (expect (>= (acts ?first SAY succ) 3) "c10: the first said fewer than three things")
  (expect (>= (acts ?second SAY succ) 3) "c10: the second said fewer than three things")
  (expect (or (left-talk ?first) (left-talk ?second)) "c10: neither took her leave")
  (expect (unsubstantial (what-talk ?first)) "c10: the first is still in a talk")
  (expect (unsubstantial (what-talk ?second)) "c10: the second is still in a talk")
  (expect (not (has-more-anywhere ?first)) "c10: the first still shows she has more to say")
  (expect (not (has-more-anywhere ?second)) "c10: the second still shows she has more to say")
  (enter-mind ?first)
  (bind (debug-to-mind ?second) ?firsts-friend)
  (expect (substantial (any {? participant @self /ever})) "c10: the first never held a talk")
  (expect (asked-whats-new ?firsts-friend) "c10: the first never asked the second's news, or had no answer")
  (bind (responded-to-tidings ?firsts-friend) ?first-responded)
  (expect (= (spoken-over) 0) "c10: two spoke to the first at once")
  (expect (is-engagement-known ?firsts-friend) "c10: the first does not hold the second's news")
  (exit-mind)
  (enter-mind ?second)
  (bind (debug-to-mind ?first) ?seconds-friend)
  (expect (substantial (any {? participant @self /ever})) "c10: the second never held a talk")
  (expect (asked-whats-new ?seconds-friend) "c10: the second never asked the first's news, or had no answer")
  (bind (responded-to-tidings ?seconds-friend) ?second-responded)
  (expect (= (spoken-over) 0) "c10: two spoke to the second at once")
  (expect (is-engagement-known ?seconds-friend) "c10: the second does not hold the first's news")
  (exit-mind)
  (expect (and ?first-responded ?second-responded) "c10: a friend's tidings went without a response")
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

; (talk-engage ?woman ?home) - ?woman has just got engaged to a man of ?home: news of her own
; she has told nobody. He proposed where she stands and has gone home: she knows him by the look she
; had of him there. A belief seeded before the run is not born in it, so the news the speech-value
; reflex would mint is seeded with it.
(define-func talk-engage (?woman ?home)
  (make-human ?home [k lower] [k male]): ?ce-man
  (spatial ?ce-man space /env): ?ce-man-room
  (relocate ?ce-man (find-spot ?ce-man [/on_floor_of (spatial ?woman space /env)] [/near ?woman]))
  (enter-mind ?woman)
  (observe ?ce-man): ?ce-fiance
  (begin-belief {@self fiancee ?ce-fiance}): ?ce-engaged
  (begin-belief {@self news ?ce-engaged})
  (exit-mind)
  (relocate ?ce-man (find-spot ?ce-man [/on_floor_of ?ce-man-room] [/near ?ce-man-room])))

; (is-engagement-known ?other) - in a mind: @self knows whom ?other is engaged to.
(define-func is-engagement-known (?other)
  (substantial (any {?other fiancee ?})))

; (asked-whats-new ?other) - in a mind: @self asked ?other what is new, and ?other said something
; to him after it.
(define-func asked-whats-new (?other)
  (bind @false ?asked)
  (for-each ?ask (every {@self SAY (qs ? (news-for ?..)) ?other /succ})
    (if (any-happened-since (every {?other SAY ? @self /past}) ?ask)
        (then (bind @true ?asked) (break))))
  ?asked)

; (responded-to-tidings ?other) - in a mind: @self responded to every line of tidings ?other told
; him - with his own tidings when he had some, else its receipt.
(define-func responded-to-tidings (?other)
  (bind @true ?responded)
  (for-each ?line (every {?other SAY (msg /tidings ? ?..) @self /past})
    (if (unsubstantial (any {@self respond ?other ?line /succ}))
        (then (bind @false ?responded) (break))))
  ?responded)

; (has-more-anywhere ?participant) - a talk's has-more set still holds ?participant.
(define-func has-more-anywhere (?participant)
  (bind @false ?more)
  (for-each ?one (bb-public-every ? has-more ?participant)
    (bind @true ?more)
    (break))
  ?more)
