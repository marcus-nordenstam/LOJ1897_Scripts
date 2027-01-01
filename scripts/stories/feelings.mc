; Feelings to see on a face, told of the town as it stands (funcs/casting.mc): each a townsman with something to feel
; when the player, a constable as he has already told him, speaks to him at home. What he feels is built; what
; he chooses to show of it - the feigned grief, the masked dislike - is phase 4 of
; docs/merlin/plans/face_and_feeling_plan.md.

; How long ago the killer's Sunday evening was, and how long it lasted.
(define-const k-feelings-killed-hours 162)
(define-const k-feelings-killing-min 60)

(define-func (feelings-minutes-ago ?minutes)
  (- (time seconds) (seconds ?minutes min)))

; (feelings-told) - the town, and two men of it: the one who feels (`feeler`) and the one he feels for (`other`);
; whether the town has them.
(define-func (feelings-told)
  (town-startup)
  (story-needs 2 (townspeople male) "men")
  (story-supplied): ?ft-supplied
  (if ?ft-supplied
      (then
        (cast-from-town feeler (townspeople male))
        (cast-from-town other (townspeople male))))
  ?ft-supplied)

; (feelings-player-beside) - the player beside the one who feels; the player.
(define-func (feelings-player-beside)
  (make-player (story-cast feeler) player-detective): ?fp-player
  (introduced-as (story-cast feeler) ?fp-player constable)
  ?fp-player)

; (feelings-known ?other) - @self knows the world one ?other by face and by name; his own of him.
(define-func (feelings-known ?other)
  (observe /omniscient ?other): ?fk-other
  (begin-belief {?fk-other name (attr ?other name)})
  ?fk-other)

; (feelings-dead ?minutes) - the other man was stabbed in his home ?minutes ago.
(define-func (feelings-dead ?minutes)
  (story-cast other): ?fd-other
  (set-attr ?fd-other death-cause stabbing)
  (story-as-of (feelings-minutes-ago ?minutes) (die ?fd-other)))

; (feelings-temperament ?cold) - he is cold (high psychopathy and machiavellianism, little compassion, calm), or,
; ?cold @false, remorseful (compassionate, volatile and withdrawn).
(define-func (feelings-temperament ?cold)
  (story-cast feeler): ?ft-man
  (set-attr ?ft-man psychopathy (flip ?cold 0.9 0.1))
  (set-attr ?ft-man machiavellianism (flip ?cold 0.9 0.1))
  (set-attr ?ft-man compassion (flip ?cold 0.1 0.85))
  (set-attr ?ft-man volatility (flip ?cold 0.2 0.85))
  (set-attr ?ft-man withdrawal (flip ?cold 0.2 0.85)))

; (feelings-killed-cousin) - he stabbed his cousin, whom he hated and owed, in the cousin's home last Sunday
; evening, and went home. Nobody has told him the body is found.
(define-func (feelings-killed-cousin)
  (* k-feelings-killed-hours 60): ?fkc-minutes
  (feelings-minutes-ago ?fkc-minutes): ?fkc-killed
  (feelings-minutes-ago (+ ?fkc-minutes k-feelings-killing-min)): ?fkc-came
  (home-of (story-cast feeler)): ?fkc-world-home
  (home-of (story-cast other)): ?fkc-world-there
  (feelings-dead ?fkc-minutes)
  (enter-mind (story-cast feeler))
  (feelings-known (story-cast other)): ?fkc-cousin
  (observe ?fkc-world-there): ?fkc-there
  (observe ?fkc-world-home): ?fkc-home
  (begin-belief {@self owe ?fkc-cousin})
  (seat-bond cousin ?fkc-cousin)
  (seed-stance ?fkc-cousin detest)
  (seed-stance ?fkc-cousin distrust)
  (seed-stance ?fkc-cousin wish-ill)
  (story-as-of ?fkc-killed
    (story-implant-act {@self kill ?fkc-cousin /(at ?fkc-there)} ?fkc-came /succ))
  (story-as-of (feelings-minutes-ago (- ?fkc-minutes k-feelings-killing-min))
    (story-implant-act {@self go-to ?fkc-home @nothing /(at ?fkc-home)} ?fkc-killed /succ))
  (exit-mind))

; He loves his brother, who was killed an hour ago, and nobody has told him.
(define-func (make-feelings-bereaved)
  (if (feelings-told)
      (then
        (feelings-dead 60)
        (enter-mind (story-cast feeler))
        (feelings-known (story-cast other)): ?mfb-brother
        (seat-bond brother ?mfb-brother)
        (seed-stance ?mfb-brother love)
        (seed-stance ?mfb-brother like)
        (exit-mind)
        (feelings-player-beside))))

(define-func (make-feelings-cold-killer)
  (if (feelings-told)
      (then (feelings-temperament @true) (feelings-killed-cousin) (feelings-player-beside))))

(define-func (make-feelings-remorseful-killer)
  (if (feelings-told)
      (then (feelings-temperament @false) (feelings-killed-cousin) (feelings-player-beside))))

; A stranger who dislikes and distrusts the player.
(define-func (make-feelings-dislikes-you)
  (if (feelings-told)
      (then
        (feelings-player-beside): ?mfd-player
        (enter-mind (story-cast feeler))
        (observe ?mfd-player): ?mfd-seen
        (seed-stance ?mfd-seen dislike)
        (seed-stance ?mfd-seen distrust)
        (exit-mind))))

; He called on an acquaintance he likes and found him dead ten minutes ago.
(define-func (make-feelings-found-dead)
  (if (feelings-told)
      (then
        (home-of (story-cast other)): ?mff-world-there
        (home-of (story-cast feeler)): ?mff-world-home
        (feelings-dead 60)
        (enter-mind (story-cast feeler))
        (feelings-known (story-cast other)): ?mff-dead
        (observe ?mff-world-there): ?mff-there
        (observe ?mff-world-home): ?mff-home
        (seed-stance ?mff-dead like)
        (story-as-of (feelings-minutes-ago 10)
          (story-seen {?mff-dead condition dead})
          (story-implant-act {@self DISCOVER ?mff-dead /(at ?mff-there)} (feelings-minutes-ago 10) /succ))
        (story-as-of (feelings-minutes-ago 5)
          (story-implant-act {@self go-to ?mff-home @nothing /(at ?mff-home)} (feelings-minutes-ago 9) /succ))
        (exit-mind)
        (feelings-player-beside))))
