; ----------------------------------------------------------------------------
; defence - a man struck fights back, and his blows are his attacker's fault. Two acquaintances
; stand side by side in pub A's bar-room with a third man by them: the attacker is sure to turn
; violent on the defender, and the defender sure to fight back. Nothing here proposes.
;
;   brawl - the attacker beats the defender and the defender fights back. His fight traces to the
;           blow that started it, he does not hold his own blows against himself, and the witness
;           holds the brawl against the attacker.
; ----------------------------------------------------------------------------

; ?man stands in ?room, as near ?other as he can.
(define-func defence-stand-by (?man ?other ?room)
  (relocate ?man (find-spot ?man /(on-floor-of ?room) /(near ?other))))

(define-func defence-startup ()
  (seed-property)
  (nth 0 (env-entities pub-building)): ?pub
  (what-bar-room ?pub): ?bar
  (spatial ?pub space /env): ?town

  (movement-nth-home ?town 0): ?attacker-home
  (make-human ?attacker-home lower male): ?attacker
  (setup-cast attacker ?attacker)
  (relocate ?attacker (find-spot ?attacker /(on-floor-of ?bar)))
  (set-attr ?attacker volatility 1.0)
  (set-attr ?attacker psychopathy 1.0)
  (set-attr ?attacker sadism 1.0)
  (set-attr ?attacker politeness 0.0)

  (movement-nth-home ?town 1): ?defender-home
  (make-human ?defender-home lower male): ?defender
  (setup-cast defender ?defender)
  (defence-stand-by ?defender ?attacker ?bar)
  (set-attr ?defender volatility 1.0)
  (set-attr ?defender sadism 1.0)
  (set-attr ?defender compassion 0.0)

  (movement-nth-home ?town 2): ?witness-home
  (make-human ?witness-home lower male): ?witness
  (setup-cast witness ?witness)
  (defence-stand-by ?witness ?attacker ?bar)

  (initialize-minds)
  (enter-mind ?attacker)
  (observe ?defender): ?victim
  (begin-belief {?victim name (attr ?defender name)})
  (begin-belief {?victim job (o /invent factory-worker)})
  (exit-mind))

; Whether ?man holds his fight and his blow both as caused by violence done to him.
(define-func defence-provoked (?man)
  (enter-mind ?man)
  (any /most-substantial {@self fight ? /ever}): ?fight
  (any /most-substantial {@self PUNCH ? /ever}): ?blow
  (and (substantial ?fight) (substantial ?blow)
       (has-cause ?fight {? (theme-labels violent-to) @self /ever})
       (has-cause ?blow {? (theme-labels violent-to) @self /ever})): ?provoked
  (exit-mind)
  ?provoked)

; Whether ?man holds guilt that traces to violence of his own.
(define-func defence-self-blamed (?man)
  (enter-mind ?man)
  (bind ?blamed @false)
  (for-each ?violation (every {@self emotion guilt ?})
    (if (has-cause ?violation {@self (theme-labels violent-to) ? /ever})
        (then (bind ?blamed @true))))
  (exit-mind)
  ?blamed)

; Whether ?man holds a ?kind feeling about another man ?about, in his own mind.
(define-func defence-pressed (?man ?kind ?about)
  (enter-mind ?man)
  (substantial (any {@self emotion ?kind (debug-to-mind ?about)})): ?pressed
  (exit-mind)
  ?pressed)

(define-func defence-validate ()
  (setup-cast attacker): ?attacker
  (setup-cast defender): ?defender
  (setup-cast witness): ?witness
  (expect (> (acts ?attacker PUNCH started) 0) "brawl: the attacker never struck")
  (expect (> (acts ?defender fight started) 0) "brawl: the defender never fought back")
  (expect (> (acts ?defender PUNCH started) 0) "brawl: the defender never struck back")
  (expect (defence-provoked ?defender) "brawl: the defender's fight and blow do not trace to the blow")
  (expect (not (defence-self-blamed ?defender)) "brawl: the defender holds his own blows against himself")
  (expect (defence-pressed ?witness anger ?attacker) "brawl: the witness does not hold it against the attacker"))

(define-setup defence
  level "Theatres/demo_tech_level_v2.gr-scene"
  start "1700-01-01"
  inhibit feel-charitable-driver want-worship-driver plan-occasion-driver want-read-mail-driver
          want-putter-driver want-drink-driver idle-go-home-driver sleep-driver want-attend-guest-driver
          want-work flee-foe-driver stock-larder get-acquainted-driver
  make defence-startup)
