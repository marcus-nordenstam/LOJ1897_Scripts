; ----------------------------------------------------------------------------
; social-consts.mc - the social constants.
;
; Whom a mind knows is {@self acquaintance ?x}, the band of how much he holds of who ?x is (knowing,
; funcs/acquaintance.mc); how he stands to him is a tie of the relationship tree, {@self friend ?x}
; or {@self <group> ?x} (kinship, blood-kin ..; concepts.mon), each reading every tie beneath it, and
; {@self (flag-labels <flag>) ?x} for what a tie owes or bars (close-to, intimate-partner,
; cannot-marry; named on the tie labels in states.mon).
; ----------------------------------------------------------------------------



; How long a hail waits for its answer before it is given up (hail-task's opening).
(define-const k-hail-answer-minutes 2)

; How long a man waits in a talk for the answer to what he asked.
(define-const k-answer-minutes 5)

; How long a man waits at his wedding for the one he is to marry.
(define-const k-wedding-patience-hours 2)


; KNOWING (funcs/acquaintance.mc): each self-disclosable fact @self holds of a man weighs
; k-knowing-disclosed-weight, each other present state of his k-knowing-state-weight. He is an
; acquaintance from k-acquaintance-knowing - his name and his job pass it, his name and every look at
; him do not (a seen man carries at most ~24 other states, measured in the January window) - and stays
; one until forgetting takes the knowing below k-acquaintance-knowing less
; k-acquaintance-knowing-margin (thinks/classify/classify-acquaintance.mc).
(define-const k-knowing-disclosed-weight 1.0)
(define-const k-knowing-state-weight 0.01)
(define-const k-acquaintance-knowing 2.0)
(define-const k-acquaintance-knowing-margin 0.5)

; FAMILIARITY (familiar, funcs/acquaintance.mc): a face seen on k-familiar-days distinct days or more
; is familiar while the last of them is within k-familiar-lapse-days.
(define-const k-familiar-days 3.0)
(define-const k-familiar-lapse-days 365)

; The age from which a man talks, and is talked with (may-talk-with, funcs/acquaintance.mc).
(define-const k-talk-min-age 6)

; How near another man's home is to @self's for him to be @self's neighbour, in metres
; (thinks/classify/classify-neighbour.mc).
(define-const k-neighbour-metres 50.0)

; How long a talk may fall quiet before it is over: the minutes since its last line after which the
; first of its men to think takes his leave (talked-out, drivers/stay-in-talk-driver.mc).
(define-const k-talk-lull-minutes 5.0)

; A NEW TALK IS WORTH MOST: what staying in a talk is worth to a man (stay-want, drivers/stay-in-talk-driver.mc)
; is the top of its band for his first k-talk-fresh-full-minutes in it, falls back in k-talk-fresh-fade-steps even
; steps to its settled value by k-talk-fresh-fade-minutes, and stays there - so a man just come into a talk is not drawn out of it by
; whatever else of the same band catches his eye; a keener band still takes him.
(define-const k-talk-fresh-value 1000.0)
(define-const k-talk-settled-value 500.0)
(define-const k-talk-fresh-full-minutes 2.0)
(define-const k-talk-fresh-fade-minutes 5.0)
(define-const k-talk-fresh-fade-steps 3.0)

; How long a man talked out keeps from his goodbye after a man whose hail obliges him last spoke in
; the talk, or joined it (drivers/take-leave-driver.mc).
(define-const k-obliger-wait-minutes 5.0)

; How long a man new to a talk has to notice the others in it before seeing none of them ends his part
; (thinks/talk-over-think.mc).
(define-const k-notice-s 300)

; How long a man who has said his goodbye, presented, waits in the talk for the others' "Goodbye" before
; his part ends anyway (thinks/talk-over-think.mc).
(define-const k-farewell-wait-s 10)

; How long a man must be seen at nothing to be seen idle, free again to be hailed by one who holds him
; busy (thinks/look-free-think.mc): a gap between two steps of one errand is no idleness.
(define-const k-look-idle-seconds 60)

; The seconds two minds in lock-step take to bring the records of a talk in step: what an audit of a
; talk waits before it judges one (thinks/audit/).
(define-const k-talk-settle-grace-s 5)

; How long with no contact before a man's liking or dislike of another eases one band toward neutral
; (thinks/warmth-fade-think.mc).
(define-const k-warmth-fade-days 365)

; The most friends a man keeps: at the cap no new friendship forms until one is lost
; (thinks/classify/classify-friend.mc).
(define-const k-friend-cap 3)

; The hours of a day a man must spend at a place he shares with another - home, work, a club - for
; being around him to deepen the warmth he feels for him (review-daily-copresence, funcs/daily-review.mc).
(define-const k-copresence-hours 4)

; How much a day of such company moves that warmth, toward the pole it already leans to.
(define-const k-copresence-warmth 0.1)
