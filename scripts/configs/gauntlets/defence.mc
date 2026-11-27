; ----------------------------------------------------------------------------
; defence - a man struck fights back, and his blows are his attacker's fault. Two acquaintances
; stand side by side in pub A's bar-room with a third man by them: the attacker is sure to turn
; violent on the defender, and the defender sure to fight back. Nothing here proposes.
;
;   brawl - the attacker beats the defender and the defender fights back. His fight traces to the
;           blow that started it, he does not hold his own blows against himself, and the witness
;           holds the brawl against the attacker.
; ----------------------------------------------------------------------------

(include "movement.mc")
(include "../../macros/acquisition-macros.mc")

; ?man stands in ?room, as near ?other as he can.
(define-func defence-stand-by (?man ?other ?room)
  (relocate ?man (find-spot ?man [/on_floor_of ?room] [/near ?other])))

(define-func defence-startup ()
  (seed_property)
  (nth 0 (env-entities [k pub-building])): ?pub
  (what-bar-room ?pub): ?bar
  (spatial ?pub space /env): ?town

  (movement-nth-home ?town 0): ?attacker-home
  (make-human ?attacker-home [k lower] [k male]): ?attacker
  (cast attacker ?attacker)
  (relocate ?attacker (find-spot ?attacker [/on_floor_of ?bar]))
  (set-attr ?attacker volatility 1.0)
  (set-attr ?attacker psychopathy 1.0)
  (set-attr ?attacker sadism 1.0)
  (set-attr ?attacker politeness 0.0)

  (movement-nth-home ?town 1): ?defender-home
  (make-human ?defender-home [k lower] [k male]): ?defender
  (cast defender ?defender)
  (defence-stand-by ?defender ?attacker ?bar)
  (set-attr ?defender volatility 1.0)
  (set-attr ?defender sadism 1.0)
  (set-attr ?defender compassion 0.0)

  (movement-nth-home ?town 2): ?witness-home
  (make-human ?witness-home [k lower] [k male]): ?witness
  (cast witness ?witness)
  (defence-stand-by ?witness ?attacker ?bar)

  (initialize-minds)
  (enter-mind ?attacker)
  (observe ?defender): ?victim
  (begin-belief {@self acquaintance ?victim})
  (exit-mind))

; Whether ?man holds his fight and his blow both as caused by violence done to him.
(define-func defence-provoked (?man)
  (enter-mind ?man)
  (any {@self fight ? /ever}): ?fight
  (any {@self PUNCH ? /ever}): ?blow
  (and (substantial ?fight) (substantial ?blow)
       (has-cause ?fight {? (theme-labels violent-to) @self /ever})
       (has-cause ?blow {? (theme-labels violent-to) @self /ever})): ?provoked
  (exit-mind)
  ?provoked)

; Whether ?man holds a moral violation that traces to violence of his own.
(define-func defence-self-blamed (?man)
  (enter-mind ?man)
  (bind @false ?blamed)
  (for-each ?violation (every {@self pressure [k moral-violation] @self})
    (if (has-cause ?violation {@self (theme-labels violent-to) ? /ever})
        (then (bind @true ?blamed))))
  (exit-mind)
  ?blamed)

; Whether ?man holds a ?kind pressure about another man ?about, in his own mind.
(define-func defence-pressed (?man ?kind ?about)
  (enter-mind ?man)
  (substantial (any {@self pressure ?kind (debug-to-mind ?about)})): ?pressed
  (exit-mind)
  ?pressed)

(define-func defence-validate ()
  (cast attacker): ?attacker
  (cast defender): ?defender
  (cast witness): ?witness
  (expect (> (acts ?attacker PUNCH started) 0) "brawl: the attacker never struck")
  (expect (> (acts ?defender fight started) 0) "brawl: the defender never fought back")
  (expect (> (acts ?defender PUNCH started) 0) "brawl: the defender never struck back")
  (expect (defence-provoked ?defender) "brawl: the defender's fight and blow do not trace to the blow")
  (expect (not (defence-self-blamed ?defender)) "brawl: the defender holds his own blows against himself")
  (expect (defence-pressed ?witness [k injustice] ?attacker) "brawl: the witness does not hold it against the attacker"))
