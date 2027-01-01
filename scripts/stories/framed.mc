; Framed (docs/merlin/plans/deception_cases.md, arc 11), told of the town as it stands (funcs/casting.mc): a townsman
; killed another in the other's home at six yesterday evening and came out a quarter past to walk home. A third
; man, who had quarrelled with the dead man, he saw go there at four; a woman saw him come out himself, and he
; saw her. The player, a constable as he has already told him, stands beside him.

(define-const k-framed-came-min 1265)
(define-const k-framed-inside-min 1259)
(define-const k-framed-killed-min 1245)
(define-const k-framed-home-min 1225)
(define-const k-framed-other-went-min 1380)
(define-const k-framed-quarrel-min 1500)

(define-func (framed-minutes-ago ?minutes)
  (- (time seconds) (seconds ?minutes min)))

; (framed-knows ?other) - @self knows the world one ?other by face and by name; his own of him.
(define-func (framed-knows ?other)
  (observe /omniscient ?other): ?fk-other
  (begin-belief {?fk-other name (attr ?other name)})
  ?fk-other)

(define-func (framed-supplied)
  (story-needs 3 (townspeople male) "men")
  (story-needs 2 (townspeople female) "women")
  (story-supplied))

(define-func (framed-people)
  (cast-from-town killer (townspeople male)): ?fp-killer
  (cast-from-town victim (townspeople male))
  (cast-from-town scapegoat (townspeople male))
  (cast-from-town witness (those-of-another-home (townspeople female) ?fp-killer))
  (set-attr ?fp-killer psychopathy 0.8)
  (set-attr ?fp-killer machiavellianism 0.85)
  (set-attr ?fp-killer compassion 0.1))

; (framed-evening ?quarrel) - the evening in the killer's mind, with the other man's quarrel when ?quarrel holds.
(define-func (framed-evening ?quarrel)
  (home-of (story-cast killer)): ?fe-world-home
  (home-of (story-cast victim)): ?fe-world-there
  (enter-mind (story-cast killer))
  (framed-knows (story-cast victim)): ?fe-dead
  (framed-knows (story-cast scapegoat)): ?fe-other
  (framed-knows (story-cast witness)): ?fe-witness
  (observe ?fe-world-there): ?fe-there
  (observe ?fe-world-home): ?fe-home
  (begin-belief {?fe-dead condition dead})
  (if ?quarrel
      (then
        (story-as-of (framed-minutes-ago k-framed-quarrel-min)
          (begin-belief {?fe-other terms ?fe-dead}))))
  (story-as-of (framed-minutes-ago k-framed-other-went-min)
    (story-seen {?fe-other go-to ?fe-there @nothing /(at ?fe-there)}))
  (framed-minutes-ago k-framed-killed-min): ?fe-killed
  (story-as-of (framed-minutes-ago k-framed-inside-min)
    (story-implant-act {@self go-to ?fe-there @nothing /(at ?fe-there)} (framed-minutes-ago k-framed-came-min) /succ))
  (story-as-of ?fe-killed
    (story-implant-act {@self kill ?fe-dead /(at ?fe-there)} (framed-minutes-ago k-framed-inside-min) /succ))
  (story-as-of (framed-minutes-ago k-framed-home-min)
    (story-implant-act {@self go-to ?fe-home @nothing /(at ?fe-home)} ?fe-killed /succ))
  (story-as-of ?fe-killed
    (story-seen {?fe-witness go-to ?fe-there @nothing /(at ?fe-there)}))
  (exit-mind)
  (enter-mind (story-cast witness))
  (framed-knows (story-cast killer)): ?fe-seen
  (observe ?fe-world-there): ?fe-seen-at
  (story-as-of ?fe-killed
    (story-seen {?fe-seen go-to ?fe-seen-at @nothing /(at ?fe-seen-at)}))
  (exit-mind)
  (set-attr (story-cast victim) death-cause stabbing)
  (story-as-of ?fe-killed (die (story-cast victim))))

(define-func (framed-told ?quarrel)
  (town-startup)
  (if (framed-supplied)
      (then
        (framed-people)
        (framed-evening ?quarrel)
        (make-player (story-cast killer) player-detective): ?ft-player
        (introduced-as (story-cast killer) ?ft-player constable))))

(define-func (make-framed)
  (framed-told @true))

; With no quarrel of another's to hand, no frame is born.
(define-func (make-framed-nobody-to-blame)
  (framed-told @false))
