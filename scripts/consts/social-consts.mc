; ----------------------------------------------------------------------------
; social-consts.mc - the social constants.
;
; Whom a mind knows, and how well, is read off its bonds: {@self (labels-named-under [k <ties>]) ?x}
; holds for anyone @self holds a bond with at least that close on the affect ladder (acquaintance-ties
; = knows them at all, friend-ties and close-friend-ties by his feelings; concepts.mon relationship),
; and {@self (flag-labels <group>..) ?x} for his relations by kinship group and for the close ties
; that owe each other a death's news (the group flags, concepts.mon, named on the bond labels in
; states.mon by (.flags <group>..)).
; ----------------------------------------------------------------------------



; How long a hail waits for its answer before it is given up (hail-task's opening).
(define-const k-hail-answer-minutes 2)


; The age from which a man talks, and is talked with (may-talk-with, funcs/acquaintance.mc).
(define-const k-talk-min-age 6)

; How near another man's home is to @self's for him to be @self's neighbour, in metres
; (thinks/classify/classify-neighbour.mc).
(define-const k-neighbour-metres 50.0)

; How long a man talked out keeps from his goodbye after a man whose hail obliges him last spoke in
; the talk, or joined it (drivers/take-leave-driver.mc).
(define-const k-obliger-wait-minutes 5.0)

; How long a man new to a talk has to notice the others in it before seeing none of them ends his part
; (thinks/talk-over-think.mc).
(define-const k-notice-s 300)

; How long a man must be seen at nothing to be seen idle, free again to be hailed by one who holds him
; busy (seen-free, funcs/talk.mc): a gap between two steps of one errand is no idleness.
(define-const k-seen-idle-seconds 60)

; The seconds two minds in lock-step take to bring the records of a talk in step: what an audit of a
; talk waits before it judges one (thinks/audit/).
(define-const k-talk-settle-grace-s 5)

; How long with no contact before a man's liking or dislike of another eases one band toward neutral
; (thinks/warmth-fade-think.mc).
(define-const k-warmth-fade-days 365)
