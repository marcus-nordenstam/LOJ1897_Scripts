; places - where a man stands to talk (tasks/attend-talk-task.mc): within k-talk-spot-near-m to
; k-talk-spot-far-m of whom he talks to, the man hailed staying put and whoever hailed him placing
; himself. In each pair two friends, one of whom wonders what the other wants of life: he seeks him out
; to ask (find-out), so what is judged is the talk's placing:
;   doorway - a man stands in a pub's bar-room; his friend stands in the street before its door. Both
;             want the other's company, so whichever hails first - the sync lets only one hail stand -
;             takes his place by the other, and the man hailed never walks for it.
;   street  - two friends in the street a few metres apart, in sight of each other: whichever hails
;             first - the one with his question, or the other glad of a friend's company (catch-up) -
;             walks up and takes his place by him, the man hailed standing where he is.
; Each asker ends with his answer. The audits judge the instant a placing goes wrong: walking over and
; over to take one (audit-talk-spot-churn) and, presented, speaking from beyond 3 m with a place there to
; walk to (audit-talk-from-afar).
; The funcs are written once here and included by places-jump.mc and places-real.mc.

(include "talk.mc")

; ?asker and ?other are friends, and ?asker wonders what ?other wants of life: they meet where they see
; each other, and the startup parts them after.
(define-func places-would-ask (?asker ?other)
  (talk-befriend ?asker ?other)
  (talk-wonder-life-aim ?asker ?other))

(define-func places-startup ()
  (seed-property)
  (nth 0 (env-entities pub-building)): ?pub
  (what-bar-room ?pub): ?bar
  (spatial ?pub space /env): ?town
  (spatial (spatial ?bar building /env) space /env): ?street
  (movement-street-door ?pub ?street): ?door
  (movement-nth-home ?town 0): ?drinker-home
  (make-human ?drinker-home lower male): ?drinker
  (setup-cast door-drinker ?drinker)
  (relocate ?drinker (find-spot ?drinker /(on-floor-of ?bar)))
  (movement-nth-home ?town 1): ?caller-home
  (make-human ?caller-home lower male): ?caller
  (setup-cast door-caller ?caller)
  (relocate ?caller (find-spot ?caller /(on-floor-of ?bar) /(near ?drinker)))
  (movement-nth-home ?town 2): ?stander-home
  (make-human ?stander-home lower male): ?stander
  (setup-cast street-stander ?stander)
  (relocate ?stander (find-spot ?stander /(on-floor-of ?street) /(at-or-near ?door) /(around ?door)
                                /(min-m 12.0) /(max-m 15.0)))
  (movement-nth-home ?town 3): ?walker-home
  (make-human ?walker-home lower male): ?walker
  (setup-cast street-walker ?walker)
  (relocate ?walker (find-spot ?walker /(on-floor-of ?street) /(near ?stander)))
  (initialize-minds)
  (places-would-ask ?caller ?drinker)
  (places-would-ask ?walker ?stander)
  (movement-stand-before-door ?caller ?pub ?street)
  (relocate ?walker (find-spot ?walker /(on-floor-of ?street) /(at-or-near ?stander) /(around ?stander)
                               /(min-m 6.0) /(max-m 9.0))))

; (places-walks-for-talk ?man) - how many times ?man walked to take his place in a talk.
(define-func places-walks-for-talk (?man)
  (enter-mind ?man)
  (bind ?walks 0)
  (for-each ?went (every {@self go-to ? ? /ever})
    (if (substantial (caused-by ?went {@self attend-talk ? /ever})) (then (bind ?walks (+ ?walks 1)))))
  (for-each ?went (every {@self enter-room ? /ever})
    (if (substantial (caused-by ?went {@self attend-talk ? /ever})) (then (bind ?walks (+ ?walks 1)))))
  (exit-mind)
  ?walks)

; (places-door-hailer ?caller ?drinker) - the one of the doorway pair whose hail succeeded: the caller
; when his did. Which of the two hails first the setup leaves open - both want the other's company - and
; the sync lets only one hail stand.
(define-func places-door-hailer (?caller ?drinker)
  (flip (> (acts ?caller hail succ) 0) ?caller ?drinker))

; (places-street-hailer ?walker ?stander) - the one of the street pair whose hail was taken up first
; looked for: the walker when his was.
(define-func places-street-hailer (?walker ?stander)
  (flip (> (acts ?walker hail succ) 0) ?walker ?stander))

; The laws every clock keeps: exactly one hail between each pair, whichever man made it, taken up, the man
; hailed never walking for his place in the talk, the question answered.
(define-func places-validate ()
  (setup-cast door-drinker): ?drinker
  (setup-cast door-caller): ?caller
  (setup-cast street-stander): ?stander
  (setup-cast street-walker): ?walker
  (expect (= (+ (acts ?caller hail succ) (acts ?drinker hail succ)) 1)
          "doorway: not exactly one hail between them succeeded")
  (expect (not (and (> (acts ?caller hail started) 0) (> (acts ?drinker hail started) 0)))
          "doorway: both men's hails started")
  (bind ?door-hailer (places-door-hailer ?caller ?drinker))
  (bind ?door-hailed (flip (eq ?door-hailer ?caller) ?drinker ?caller))
  (expect (> (acts ?door-hailed take-up succ) 0) "doorway: the man hailed never took it up")
  (expect (= (places-walks-for-talk ?door-hailed) 0) "doorway: the man hailed walked")
  (expect (had-life-aim-answer ?caller ?drinker) "doorway: the caller never had his answer")
  (expect (> (+ (acts ?walker hail succ) (acts ?stander hail succ)) 0) "street: neither hailed the other")
  (bind ?street-hailed (flip (eq (places-street-hailer ?walker ?stander) ?walker) ?stander ?walker))
  (expect (> (acts ?street-hailed take-up succ) 0) "street: the man hailed never took it up")
  (expect (= (places-walks-for-talk ?street-hailed) 0) "street: the man hailed walked")
  (expect (had-life-aim-answer ?walker ?stander) "street: the walker never had his answer"))

; Presented, the man who hailed also takes his place: at the doorway he crosses to the other.
(define-func places-validate-real ()
  (places-validate)
  (setup-cast door-caller): ?caller
  (setup-cast street-walker): ?walker
  (expect (presented-lod ?caller) "places: the doorway caller is not presented")
  (expect (presented-lod ?walker) "places: the street walker is not presented")
  (bind ?door-hailer (places-door-hailer ?caller (setup-cast door-drinker)))
  (expect (> (acts ?door-hailer attend-talk started) 0) "doorway: the man who hailed never took his place")
  (expect (> (places-walks-for-talk ?door-hailer) 0) "doorway: the man who hailed never came to him")
  (expect (> (acts (places-street-hailer ?walker (setup-cast street-stander)) attend-talk started) 0)
          "street: the man who hailed never took his place"))

(define-setup places
  level "Theatres/demo_tech_level_v2.gr-scene"
  start "1700-01-01"
  presented door-caller
  inhibit errands idle-go-home-driver get-acquainted-driver want-drink-driver want-work
  make places-startup)
