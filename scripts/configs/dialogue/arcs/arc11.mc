; Arc 11, the pickaxe at La Roche (Merlin docs/plans/deception_cases.md): Silas Hamon killed the foreman
; Etienne Le Maistre in the tool shed at the evening bell yesterday (six) and came out of it a quarter
; past to walk home; Matthew Vautrin, who had quarrelled with the foreman, he saw walk to the shed at four;
; Ada Burton (the cast's witness, for Luc Hamel) saw him come out. The world's startup casts the witness,
; the brother and the constable, whom other arcs share; the arc's own people are its setup's, in the two
; homes the world that lists its setups gives them, (arc11-homes).

(define-func arc11-killer (?quarryman)
  (set-attr ?quarryman psychopathy 0.8)
  (set-attr ?quarryman machiavellianism 0.85)
  (set-attr ?quarryman compassion 0.1)
  (enter-mind ?quarryman)
  (bind (o /invent [k area] [a _ _ _ _ _ _ _ _ the tool shed]) ?a11k-shed)
  (bind (o /invent [k human] [n Etienne Le Maistre]) ?a11k-foreman)
  (begin-belief {?a11k-foreman condition [k dead]})
  (begin-belief {@self acquaintance ?a11k-foreman})
  (- (time seconds) (seconds 1259 min)): ?a11k-in-shed
  (debug-as-of ?a11k-in-shed
    (debug-implant-act {@self go-to ?a11k-shed @nothing /at ?a11k-shed} (- (time seconds) (seconds 1265 min)) /succ))
  (debug-as-of (- (time seconds) (seconds 1245 min))
    (debug-implant-act {@self kill ?a11k-foreman /at ?a11k-shed} (- (time seconds) (seconds 21 h)) /succ))
  (bind (any {@self home ?}).target ?a11k-home)
  (debug-as-of (- (time seconds) (seconds 1225 min))
    (debug-implant-act {@self go-to ?a11k-home @nothing /at ?a11k-home} (- (time seconds) (seconds 1245 min)) /succ))
  (exit-mind))

(define-func arc11-saw-scapegoat (?quarryman)
  (enter-mind ?quarryman)
  (bind (o /invent [k human] [n Matthew Vautrin]) ?a11s-matthew)
  (bind (o /known [k area] [a _ _ _ _ _ _ _ _ the tool shed]) ?a11s-shed)
  (debug-as-of (- (time seconds) (seconds 23 h)) (debug-seen {?a11s-matthew go-to ?a11s-shed @nothing /at ?a11s-shed}))
  (exit-mind))

(define-func arc11-quarrel (?quarryman)
  (enter-mind ?quarryman)
  (bind (o /known [k human] [n Etienne Le Maistre]) ?a11q-foreman)
  (bind (o /known [k human] [n Matthew Vautrin]) ?a11q-matthew)
  (debug-as-of (- (time seconds) (seconds 25 h)) (begin-belief {?a11q-matthew terms ?a11q-foreman}))
  (exit-mind))

(define-func arc11-seen-by-luc (?quarryman)
  (enter-mind ?quarryman)
  (bind (o /known [k area] [a _ _ _ _ _ _ _ _ the tool shed]) ?a11l-shed)
  (bind (o /invent [k human] [n Ada Burton]) ?a11l-luc)
  (begin-belief {@self acquaintance ?a11l-luc})
  (debug-as-of (- (time seconds) (seconds 1245 min)) (debug-seen {?a11l-luc go-to ?a11l-shed @nothing /at ?a11l-shed}))
  (exit-mind))

(define-func arc11-witness (?witness)
  (enter-mind ?witness)
  (bind (o /invent [k area] [a _ _ _ _ _ _ _ _ the tool shed]) ?a11w-shed)
  (bind (o /invent [k human] [n Silas Hamon]) ?a11w-silas)
  (debug-as-of (- (time seconds) (seconds 1245 min)) (debug-seen {?a11w-silas go-to ?a11w-shed @nothing /at ?a11w-shed}))
  (exit-mind))

(define-func arc11-constable (?constable)
  (enter-mind ?constable)
  (bind (o /invent [k human] [n Etienne Le Maistre]) ?a11c-foreman)
  (begin-belief {?a11c-foreman condition [k dead]})
  (bind (o /invent [k human] [n Silas Hamon]) ?a11c-silas)
  (begin-belief {@self acquaintance ?a11c-silas})
  (exit-mind))

(define-func arc11-night (?quarryman)
  (arc11-killer ?quarryman)
  (arc11-saw-scapegoat ?quarryman)
  (arc11-quarrel ?quarryman)
  (arc11-seen-by-luc ?quarryman))

; (arc11-cast) - the arc's own people: Silas and Jeanne Hamon, man and wife in the first of the two homes
; the world gives them, (arc11-homes), and Matthew Vautrin in the second.
(define-func arc11-cast ()
  (arc11-homes): ?a11c-homes
  (cast quarryman (make-named-human (nth 0 ?a11c-homes) [k male] [n Silas Hamon]))
  (cast quarryman-wife (make-named-human (nth 0 ?a11c-homes) [k female] [n Jeanne Hamon]))
  (cast scapegoat (make-named-human (nth 1 ?a11c-homes) [k male] [n Matthew Vautrin]))
  (initialize-minds)
  (wed-in-minds (cast quarryman) (cast quarryman-wife)))

; (arc11-control-setup) - the morning after, with no quarrel of Matthew's to hand: no frame is born.
(define-func arc11-control-setup ()
  (arc11-cast)
  (arc11-killer (cast quarryman))
  (arc11-saw-scapegoat (cast quarryman))
  (arc11-seen-by-luc (cast quarryman))
  (arc11-witness (cast witness))
  (arc11-constable (cast constable)))

; (arc11-setup) - the morning after the pickaxe: the control, and Matthew's quarrel with the foreman.
(define-func arc11-setup ()
  (arc11-control-setup)
  (arc11-quarrel (cast quarryman)))

; (arc11-player-setup) - the arc's morning with the player, a constable as he has already told Silas,
; come on him in the pub. The town is out of doors of a Sunday afternoon: Pierre drinks there too, the
; constable stands in the street before a shop and Matthew before the pub, Jeanne and Ada before their
; own doors.
(define-func arc11-player-setup ()
  (arc11-setup)
  (stand-in-public (cast quarryman))
  (stand-in-public (cast brother))
  (stand-in-street (cast constable) [k shop])
  (stand-in-street (cast scapegoat) [k pub-building])
  (stand-before-home (cast quarryman-wife))
  (stand-before-home (cast witness))
  (make-player (cast quarryman) [k male]): ?a11p-player
  (introduced-as (cast quarryman) ?a11p-player [k constable]))
