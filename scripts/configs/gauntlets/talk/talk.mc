; The talk gauntlets' shared funcs, included by one config per case (c01-pair.mc,
; c02-three.mc ..). Seeds state only; nothing here behaves.

; The first residential building that holds a unit, as its unit: a chapel is a residential
; building too, and has none.
(include "../../../macros/occasion-macros.mc")

(define-func talk-first-home ()
  (bind @nothing ?home)
  (for-each ?house (env-entities [k residential-building])
    (head (spatial ?house parts [k unit] /env)): ?unit
    (if (substantial ?unit) (then (bind ?unit ?home) (break))))
  (check (substantial ?home))
  ?home)

; How far apart the presented group's home and the unpresented group's must be: past the
; presentation bubble's range (96 m, t_presentation_bubble::k_present_range_m) with room to spare.
(define-macro k-talk-apart-m () 200.0)

; (talk-far-home ?near) - the residential unit farthest from ?near: the unpresented group's
; home, out of the presented group's bubble and earshot.
(define-func talk-far-home (?near)
  (bind @nothing ?far)
  (bind 0.0 ?far-m)
  (for-each ?house (env-entities [k residential-building])
    (head (spatial ?house parts [k unit] /env)): ?unit
    (if (substantial ?unit)
        (then
          (distance (spatial ?unit bounds /env) (spatial ?near bounds /env)): ?unit-m
          (if (> ?unit-m ?far-m) (then (bind ?unit ?far) (bind ?unit-m ?far-m))))))
  (check (> ?far-m (k-talk-apart-m)))
  ?far)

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
  (check (> ?third-m (k-talk-apart-m)))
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

; (talk-household ?home) - everyone under ?home's roof knows every other one by name, and
; that they share the home.
(define-func talk-household (?home)
  (for-each ?ch-a (env-entities [k human])
    (if (spatial ?ch-a unit ?home /env)
        (then
          (for-each ?ch-b (env-entities [k human])
            (if (and (neq ?ch-a ?ch-b) (spatial ?ch-b unit ?home /env))
                (then (seed-housemate-half ?ch-a ?ch-b))))))))

; (talk-found-households ?home) - everyone under ?home's roof belongs to its household, as the
; town's bring-up seats them: its cook is the one its members know to ask when supper is.
(define-func talk-found-households (?home)
  (for-each ?tfh (env-entities [k human])
    (if (spatial ?tfh unit ?home /env)
        (then (found-household ?tfh)))))

; (talk-wed ?a ?b) - ?a and ?b are married, each in his own mind.
(define-func talk-wed (?a ?b)
  (enter-mind ?a)
  (observe ?b): ?cw-b
  (begin-belief {@self spouse ?cw-b})
  (exit-mind)
  (enter-mind ?b)
  (observe ?a): ?cw-a
  (begin-belief {@self spouse ?cw-a})
  (exit-mind))

; (talk-knows-mealtimes ?who ?home) - ?who has long known when ?home's meals are held, as the one
; who set them holds them: she has no need to set them, and those who wonder about them can ask her.
(define-func talk-knows-mealtimes (?who ?home)
  (enter-mind ?who)
  (observe ?home): ?ckm-home
  (for-each-row household_meals [/meal ?ckm-kind] [/held-on ?ckm-held-on]
    (o ?ckm-kind {@o venue ?ckm-home}): ?ckm-meal
    (begin-belief {?ckm-meal held-on ?ckm-held-on}))
  (exit-mind))

; (talk-wonder-life-aim ?asker ?other) - ?other holds what she wants her life to amount
; to - a fact she tells only a friend (life-aim's disclosure) - and ?asker, no friend of hers,
; wonders what it is: he will ask her what he has no business asking.
(define-func talk-wonder-life-aim (?asker ?other)
  (enter-mind ?other)
  (begin-belief {@self life-aim [k respectability-aim]})
  (exit-mind)
  (enter-mind ?asker)
  (observe ?other): ?cwl-other
  (begin-belief {@self wonder {?cwl-other life-aim ?}})
  (exit-mind))

; (withheld-from-me ?other) - in a mind: ?other would not tell @self something @self asked.
(define-func withheld-from-me (?other)
  (substantial (any {?other withhold ? @self})))

; (knows-supper-hour) - in a mind: @self knows when his home's supper is held.
(define-func knows-supper-hour ()
  (any {@self home ?ksh-home})
  (meal-known [k supper] ?ksh-home))

; (spoken-over) - in a mind: the lines two different men said to @self at once, each pair counted
; from both of its lines. A jump-clock line lasts exactly one second, so two that overlap end in
; the same second.
(define-func spoken-over ()
  (bind 0 ?pairs)
  (bind (every {? SAY ? @self /past}) ?lines)
  (for-each ?first-line ?lines
    (bind ?first-line.subject ?first-speaker)
    (bind (elapsed /seconds ?first-line) ?first-end)
    (for-each ?second-line ?lines
      (bind ?second-line.subject ?second-speaker)
      (bind (elapsed /seconds ?second-line) ?second-end)
      (if (and (neq ?first-speaker ?second-speaker) (= ?first-end ?second-end))
          (then (bind (+ ?pairs 1) ?pairs)))))
  ?pairs)

; (talk-befriend ?a ?b) - ?a and ?b are friends, each in his own mind.
(define-func talk-befriend (?a ?b)
  (enter-mind ?a)
  (observe ?b): ?cb-friend
  (begin-belief {@self friend ?cb-friend})
  (exit-mind)
  (enter-mind ?b)
  (observe ?a): ?cb-friend-back
  (begin-belief {@self friend ?cb-friend-back})
  (exit-mind))

; (talk-see-weather ?who ?town) - ?who has seen the town's weather: he perceives the town.
(define-func talk-see-weather (?who ?town)
  (enter-mind ?who)
  (observe ?town)
  (exit-mind))

; (answered-smalltalk ?other) - in a mind: ?other made a smalltalk remark to @self, and @self
; responded to it.
(define-func answered-smalltalk (?other)
  (bind @false ?answered)
  (for-each ?line (every {?other SAY (msg /smalltalk ? ?..) @self /past})
    (if (substantial (any {@self respond ?other ?line /succ}))
        (then (bind @true ?answered) (break))))
  ?answered)

; (answered-flirt ?other) - in a mind: ?other flirted with @self, and @self responded to it.
(define-func answered-flirt (?other)
  (bind @false ?answered)
  (for-each ?line (every {?other SAY (formulaic ? compliment) @self /past})
    (if (substantial (any {@self respond ?other ?line /succ}))
        (then (bind @true ?answered) (break))))
  ?answered)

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

; (left-talk ?who) - ?who ended his part in a talk himself: he said his goodbye to it, or, drawn
; away, gave his account of what drew him.
(define-func left-talk (?who)
  (enter-mind ?who)
  (bind (substantial (any {@self SAY (formulaic ? leave-taking ?..) ? /past})) ?left)
  (exit-mind)
  ?left)

; (took-in ?hailer) - in a mind: @self answered a hail ?hailer made to her by taking him in -
; taking his talk up, or answering it inside her own talk, which a hailer joins before he opens.
(define-func took-in (?hailer)
  (bind (substantial (any {@self take-up ?hailer /succ /ever})) ?took)
  (for-each ?opening (every {?hailer SAY (formulaic ? opening-phrase ?..) @self /past})
    (if (substantial (any {@self respond ?hailer ?opening /succ}))
        (then (bind @true ?took) (break))))
  ?took)

; (talked-with ?hailer) - in a mind: @self came to talk with ?hailer, whose hail she turned down or
; took in: she took him in, or he took up the hail she owed him back.
(define-func talked-with (?hailer)
  (or (took-in ?hailer) (substantial (any {@self hail ?hailer /succ /ever}))))

; (knows-talk-with ?a ?b) - in a mind: @self knows a talk he took part in that ?a and ?b took part in too.
(define-func knows-talk-with (?a ?b)
  (bind @false ?found)
  (for-each ?part (every {? participant @self /ever})
    (bind ?part.subject ?talk)
    (if (and (substantial (any {?talk participant ?a /ever})) (substantial (any {?talk participant ?b /ever})))
        (then (bind @true ?found) (break))))
  ?found)
