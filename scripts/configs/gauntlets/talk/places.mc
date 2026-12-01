; places - where a man stands to talk (talk part plan, take-talk-spot): within k-talk-spot-near-m to
; k-talk-spot-far-m of whom he talks to, the man hailed staying put and whoever hailed him placing
; himself. Each pair owes nothing but a hail, so what is judged is the talk's placing:
;   doorway - a man stands in a pub's bar-room, a chair a couple of metres from him; a friend who owes him
;             a hail stands in the street before its door. He comes in to him and hails him, and presented
;             he takes the chair, a seat beating standing; the man hailed never walks for it.
;   street  - two friends in the street a few metres apart, one owing the other a hail: he walks up,
;             hails him and takes his place by him, the other standing where he is.
; Each owed hail is paid by the talk (reflexes/obligation-hail.mc). The audits judge the instant a
; placing goes wrong: walking over and over to take one (audit-talk-spot-churn) and, presented,
; speaking from beyond 3 m with a place there to walk to (audit-talk-from-afar).
; The funcs are written once here and included by places-jump.mc and places-real.mc.

(include "../gauntlet-helpers.mc")

; ?caller owes his friend ?owed a hail, and ?owed knows him for a friend: they meet where they see each
; other, and the startup parts them after.
(define-func places-owe-hail (?caller ?owed)
  (enter-mind ?caller)
  (observe ?owed): ?known-owed
  (begin-belief {@self friend ?known-owed})
  (begin-belief {@self obligation {@self hail ?known-owed} ?known-owed})
  (exit-mind)
  (enter-mind ?owed)
  (observe ?caller): ?known-caller
  (begin-belief {@self friend ?known-caller})
  (exit-mind))

(define-func places-startup ()
  (seed_property)
  (nth 0 (env-entities [k pub-building])): ?pub
  (what-bar-room ?pub): ?bar
  (spatial ?pub space /env): ?town
  (spatial (spatial ?bar building /env) space /env): ?street
  (movement-street-door ?pub ?street): ?door
  (movement-nth-home ?town 0): ?sitter-home
  (make-human ?sitter-home [k lower] [k male]): ?sitter
  (cast door-sitter ?sitter)
  (relocate ?sitter (find-spot ?sitter [/on_floor_of ?bar]))
  (create-entity [k chair] (find-spot [k chair] [/on_floor_of ?bar] [/around ?sitter] [/min_m 1.5] [/max_m 2.5]) ?bar)
  (movement-nth-home ?town 1): ?caller-home
  (make-human ?caller-home [k lower] [k male]): ?caller
  (cast door-caller ?caller)
  (relocate ?caller (find-spot ?caller [/on_floor_of ?bar] [/near ?sitter]))
  (movement-nth-home ?town 2): ?stander-home
  (make-human ?stander-home [k lower] [k male]): ?stander
  (cast street-stander ?stander)
  (relocate ?stander (find-spot ?stander [/on_floor_of ?street] [/at_or_near ?door] [/around ?door]
                                [/min_m 12.0] [/max_m 15.0]))
  (movement-nth-home ?town 3): ?walker-home
  (make-human ?walker-home [k lower] [k male]): ?walker
  (cast street-walker ?walker)
  (relocate ?walker (find-spot ?walker [/on_floor_of ?street] [/near ?stander]))
  (initialize-minds)
  (places-owe-hail ?caller ?sitter)
  (places-owe-hail ?walker ?stander)
  (movement-stand-before-door ?caller ?pub ?street)
  (relocate ?walker (find-spot ?walker [/on_floor_of ?street] [/at_or_near ?stander] [/around ?stander]
                               [/min_m 6.0] [/max_m 9.0])))

; (places-paid ?caller) - ?caller owes nobody a hail now.
(define-func places-paid (?caller)
  (enter-mind ?caller)
  (bind (none {@self obligation {@self hail ?} ?}) ?paid)
  (exit-mind)
  ?paid)

; (places-walks-for-talk ?man) - how many times ?man walked to take his place in a talk.
(define-func places-walks-for-talk (?man)
  (enter-mind ?man)
  (bind 0 ?walks)
  (for-each ?went (every {@self go-to ? ? /ever})
    (if (substantial (caused-by ?went {@self take-talk-spot ? /ever})) (then (bind (+ ?walks 1) ?walks))))
  (for-each ?went (every {@self enter-room ? /ever})
    (if (substantial (caused-by ?went {@self take-talk-spot ? /ever})) (then (bind (+ ?walks 1) ?walks))))
  (exit-mind)
  ?walks)

; The laws every clock keeps: the hail made and taken up, the man hailed never walking for his place in
; the talk, the hail paid.
(define-func places-validate ()
  (cast door-sitter): ?sitter
  (cast door-caller): ?caller
  (cast street-stander): ?stander
  (cast street-walker): ?walker
  (expect (> (acts ?caller hail succ) 0) "doorway: the caller never hailed")
  (expect (> (acts ?sitter take-up succ) 0) "doorway: the sitter never took it up")
  (expect (= (places-walks-for-talk ?sitter) 0) "doorway: the man hailed walked")
  (expect (places-paid ?caller) "doorway: the hail owed was never paid")
  (expect (> (acts ?walker hail succ) 0) "street: the walker never hailed")
  (expect (> (acts ?stander take-up succ) 0) "street: the stander never took it up")
  (expect (= (places-walks-for-talk ?stander) 0) "street: the man hailed walked")
  (expect (places-paid ?walker) "street: the hail owed was never paid"))

; Presented, the callers also take their place: the doorway caller comes into the bar-room.
(define-func places-validate-real ()
  (places-validate)
  (cast door-caller): ?caller
  (cast street-walker): ?walker
  (expect (presented-lod ?caller) "places: the doorway caller is not presented")
  (expect (presented-lod ?walker) "places: the street walker is not presented")
  (expect (> (acts ?caller take-talk-spot started) 0) "doorway: the caller never took his place")
  (expect (> (places-walks-for-talk ?caller) 0) "doorway: the caller never came in to him")
  (expect (> (acts ?caller SIT started) 0) "doorway: the caller never sat")
  (expect (> (acts ?walker take-talk-spot started) 0) "street: the walker never took his place"))
