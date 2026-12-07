; The talk gauntlets' shared funcs, included by one config per case (c01-pair.mc,
; c02-three.mc ..). Seeds state only; nothing here behaves.

; The first residential building that holds a unit, as its unit: a chapel is a residential
; building too, and has none.

(define-func talk-first-home ()
  (bind @nothing ?home)
  (for-each ?house (env-entities [k residential-building])
    (head (spatial ?house parts [k unit] /env)): ?unit
    (if (substantial ?unit) (then (bind ?unit ?home) (break))))
  (check (substantial ?home))
  ?home)

; How far apart the presented group's home and the unpresented group's must be: past the
; presentation bubble's range (96 m, t_presentation_bubble::k_present_range_m) with room to spare.
(define-const k-talk-apart-m 200.0)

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
  (check (> ?far-m k-talk-apart-m))
  ?far)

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

; (talk-knows-mealtimes ?who ?home) - ?who has long known when ?home's meals are held, as the one
; who set them holds them: she has no need to set them, and those who wonder about them can ask her.
(define-func talk-knows-mealtimes (?who ?home)
  (enter-mind ?who)
  (observe ?home): ?ckm-home
  (for-each-row household_meals [/meal ?ckm-kind] [/held-on ?ckm-held-on]
    (o <occasion-at ?ckm-kind ?ckm-home>): ?ckm-meal
    (begin-belief {?ckm-meal held-on ?ckm-held-on}))
  (exit-mind))

; (talk-wonder-life-aim ?asker ?other) - ?other holds what she wants her life to amount to, and
; ?asker wonders what it is: a question he will seek her out to ask.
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

; (replied-by-me ?line) - in a mind: @self said a line replying to the line ?line, as his own memory of
; his lines carries it (its reply-to rider), so it holds after the talk's log is gone.
(define-func replied-by-me (?line)
  (bind @false ?replied)
  (for-each ?said (every {@self SAY ? ? /past})
    (if (eq (replied-to ?said.target) ?line) (then (bind @true ?replied) (break))))
  ?replied)

; (is-life-aim-known ?other) - in a mind: @self knows what ?other wants her life to amount to.
(define-func is-life-aim-known (?other)
  (substantial (any {?other life-aim ?})))

; (is-life-aim-answered ?other) - in a mind: @self had his answer from ?other about what she wants of
; life - told it, or told it is none of his business.
(define-func is-life-aim-answered (?other)
  (or (is-life-aim-known ?other) (withheld-from-me ?other)))

; (had-life-aim-answer ?asker ?other) - ?asker had his answer from ?other about what ?other wants of life.
(define-func had-life-aim-answer (?asker ?other)
  (enter-mind ?asker)
  (bind (is-life-aim-answered (debug-to-mind ?other)) ?answered)
  (exit-mind)
  ?answered)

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
  (debug-befriend ?cb-friend)
  (exit-mind)
  (enter-mind ?b)
  (observe ?a): ?cb-friend-back
  (debug-befriend ?cb-friend-back)
  (exit-mind))

; (talk-see-weather ?who ?town) - ?who has seen the town's weather: he perceives the town.
(define-func talk-see-weather (?who ?town)
  (enter-mind ?who)
  (observe ?town)
  (exit-mind))

; (talk-engage ?who ?home ?gender) - ?who has just got engaged to someone of ?gender from ?home: news
; of his own he has told nobody. The other proposed or accepted where he stands and has gone home: he
; knows that one by the look he had there. A belief seeded before the run is not born in it, so the
; news the speech-value reflex would mint is seeded with it.
(define-func talk-engage (?who ?home ?gender)
  (make-human ?home [k lower] ?gender): ?ce-other
  (spatial ?ce-other space /env): ?ce-other-room
  (relocate ?ce-other (find-spot ?ce-other [/on_floor_of (spatial ?who space /env)] [/near ?who]))
  (enter-mind ?who)
  (observe ?ce-other): ?ce-fiance
  (seat-bond fiancee ?ce-fiance): ?ce-engaged
  (begin-belief {@self news ?ce-engaged})
  (exit-mind)
  (relocate ?ce-other (find-spot ?ce-other [/on_floor_of ?ce-other-room] [/near ?ce-other-room])))

; (left-talk ?who) - ?who ended his part in a talk himself: he said his goodbye to it, or, drawn
; away, gave his account of what drew him.
(define-func left-talk (?who)
  (enter-mind ?who)
  (bind (or (substantial (any {@self SAY (formulaic leave-taking ?..) ? /past}))
            (substantial (any {@self SAY (formulaic rebuff-leave-taking ?..) ? /past}))) ?left)
  (exit-mind)
  ?left)

; (knows-talk-with ?a ?b) - in a mind: @self knows a talk he took part in that ?a and ?b took part in too.
(define-func knows-talk-with (?a ?b)
  (bind @false ?found)
  (for-each ?part (every {? participant @self /ever})
    (bind ?part.subject ?talk)
    (if (and (substantial (any {?talk participant ?a /ever})) (substantial (any {?talk participant ?b /ever})))
        (then (bind @true ?found) (break))))
  ?found)
