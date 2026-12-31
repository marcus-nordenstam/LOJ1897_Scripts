; Feelings to see on a face (Merlin docs/plans/face_and_feeling_plan.md): sample talks in the deception
; world, each a man with something to feel when the player speaks to him. Each setup has a -player
; twin that stands the man in the pub and the player, a constable as he has already told him, beside
; him, for Espresso and the Player; the talkie scripts (Merlin tests/talkie/dialogue/123-125, feel-*) play the
; setup itself. What he feels is built (phase 2); what he chooses to show of it - the feigned grief, the
; masked dislike - is phase 4.

; (feelings-bereaved ?man) - ?man loves his brother Arthur Dixon, whose death nobody has told him.
(define-func feelings-bereaved (?man)
  (enter-mind ?man)
  (bind ?fb-brother (o /invent human [n Arthur Dixon]))
  (seat-bond brother ?fb-brother)
  (seed-stance ?fb-brother love)
  (seed-stance ?fb-brother like)
  (exit-mind))

; (feelings-temperament ?man ?cold) - ?man is cold (high psychopathy and machiavellianism, little
; compassion, calm), or, ?cold @false, remorseful (compassionate, volatile and withdrawn).
(define-func feelings-temperament (?man ?cold)
  (set-attr ?man psychopathy (flip ?cold 0.9 0.1))
  (set-attr ?man machiavellianism (flip ?cold 0.9 0.1))
  (set-attr ?man compassion (flip ?cold 0.1 0.85))
  (set-attr ?man volatility (flip ?cold 0.2 0.85))
  (set-attr ?man withdrawal (flip ?cold 0.2 0.85)))

; (feelings-killed-cousin ?man) - ?man stabbed his cousin Silas Brennan, whom he hated and owed, on the
; cove path at eight last Sunday, and was at home yesterday morning: arc 1's night (Merlin
; tests/talkie/dialogue/63-arc1-killer-remorseful.txt). Nobody has told him the body is found.
(define-func feelings-killed-cousin (?man)
  (enter-mind ?man)
  (bind ?fk-path (o /invent trail (addr /(place trail) /(place-name [n the cove path]))))
  (bind ?fk-victim (o /invent human [n Silas Brennan]))
  (begin-belief {@self owe ?fk-victim})
  (begin-belief {?fk-victim job (o /invent merchant)})
  (seat-bond cousin ?fk-victim)
  (seed-stance ?fk-victim detest)
  (seed-stance ?fk-victim distrust)
  (seed-stance ?fk-victim wish-ill)
  (bind ?fk-home (any /most-substantial {@self home ?}).target)
  (setup-as-of (- (time seconds) (seconds 29 h))
    (setup-implant-act {@self go-to ?fk-home @nothing /(at ?fk-home)} (- (time seconds) (seconds 30 h)) /succ))
  (- (time seconds) (seconds 163 h)): ?fk-on-path
  (setup-as-of ?fk-on-path
    (setup-implant-act {@self go-to ?fk-path @nothing /(at ?fk-path)} (- (time seconds) (seconds 9810 min)) /succ))
  (setup-as-of (- (time seconds) (seconds 162 h))
    (setup-implant-act {@self kill ?fk-victim /(at ?fk-path)} ?fk-on-path /succ))
  (exit-mind))

; (feelings-player-beside ?man) - ?man stands in the pub and the player, a constable as he has already
; told him, beside him.
(define-func feelings-player-beside (?man)
  (stand-in-public ?man)
  (make-player ?man player-detective): ?fp-player
  (introduced-as ?man ?fp-player constable)
  ?fp-player)

; (feelings-bereaved-setup) - Jack Dixon, not yet told that his brother Arthur is dead: "Arthur Dixon died".
(define-func feelings-bereaved-setup ()
  (feelings-bereaved (setup-cast neighbour)))

(define-func feelings-bereaved-player-setup ()
  (feelings-bereaved-setup)
  (feelings-player-beside (setup-cast neighbour)))

; (feelings-cold-killer-setup) - Wilbur Parker, a cold man, who killed his cousin last Sunday: told
; "Silas Brennan died", or asked where he was that evening.
(define-func feelings-cold-killer-setup ()
  (feelings-temperament (setup-cast interviewee) @true)
  (feelings-killed-cousin (setup-cast interviewee)))

(define-func feelings-cold-killer-player-setup ()
  (feelings-cold-killer-setup)
  (feelings-player-beside (setup-cast interviewee)))

; (feelings-remorseful-killer-setup) - Wilbur Parker, the same night on a remorseful man.
(define-func feelings-remorseful-killer-setup ()
  (feelings-temperament (setup-cast interviewee) @false)
  (feelings-killed-cousin (setup-cast interviewee)))

(define-func feelings-remorseful-killer-player-setup ()
  (feelings-remorseful-killer-setup)
  (feelings-player-beside (setup-cast interviewee)))

; (feelings-dislikes-you-player-setup) - Henry Marsh, a stranger, dislikes and distrusts the player.
(define-func feelings-dislikes-you-player-setup ()
  (feelings-player-beside (setup-cast stranger)): ?fd-player
  (enter-mind (setup-cast stranger))
  (observe ?fd-player): ?fd-seen
  (seed-stance ?fd-seen dislike)
  (seed-stance ?fd-seen distrust)
  (exit-mind))

; (feelings-found-dead ?man) - ?man walked home and on the way found Abel Martin, an acquaintance he
; likes, lying dead, ten minutes ago.
(define-func feelings-found-dead (?man)
  (enter-mind ?man)
  (bind ?ff-dead (o /invent human [n Abel Martin]))
  (begin-belief {?ff-dead job (o /invent barber)})
  (seed-stance ?ff-dead like)
  (setup-seen {?ff-dead condition dead})
  (bind ?ff-home (any /most-substantial {@self home ?}).target)
  (setup-as-of (- (time seconds) (seconds 15 min))
    (setup-implant-act {@self go-to ?ff-home @nothing /(at ?ff-home)} (- (time seconds) (seconds 20 min)) /succ))
  (- (time seconds) (seconds 10 min)): ?ff-found
  (setup-as-of ?ff-found
    (setup-implant-act {@self DISCOVER ?ff-dead} ?ff-found /succ))
  (exit-mind))

; (feelings-found-dead-setup) - Jack Dixon found Abel Martin, an acquaintance, dead ten minutes ago.
(define-func feelings-found-dead-setup ()
  (feelings-found-dead (setup-cast neighbour)))

(define-func feelings-found-dead-player-setup ()
  (feelings-found-dead-setup)
  (feelings-player-beside (setup-cast neighbour)))
