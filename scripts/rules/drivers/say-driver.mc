; ----------------------------------------------------------------------------
; Saying a line, pursued. An intent to say ?msg to ?audience ({@self intent {@self SAY ?msg
; ?audience}}) is held by whatever wants the line said - a task maintains it while it wants it, or
; begins it to have it said whatever comes after - and this is the one rule that proposes SAY, and the
; one that proposes a hail. What must hold before the line is said is PREPARATION, and each rung gets
; one of them:
;   the line has a talk to be said in (line-has-talk): NOBODY SAYS A LINE TO A MAN OR A TALK HE IS
;     NOT IN A TALK WITH, save the hail's own lines - its opening, the response to it, the refusal of
;     it - which are how a talk starts. A man he is not talking with he hails - the hail's own
;     preconditions take him out of any talk he is in and walk him up to the man until he sees him
;     and would be heard (sees-within-earshot, funcs/preconditions.mc) - NOBODY HAILS A MAN HE
;     CANNOT SEE - finding him first when he does not know where he is (go-to's placed), the hail
;     standing until the two are talking. Searched for in vain since he meant the line (sought-in-vain,
;     funcs/preconditions.mc), a man is hailed for it only once @self learns where he is (placed). A hail
;     that fails is made again once what admitted
;     it has changed - the man moved off and is walked up to again, or the hail he could not answer is
;     over - so a man who was not where he was thought to be is sought; one who cannot be found is not
;     told. A man he has parted from - a talk of theirs over, a hail of his turned down or unanswered -
;     he hails again only for a line he came to mean after it (new-reason-to-hail), or once that man
;     hails him; a man whose hail of him stands unanswered he takes up instead;
;   whoever it is said to would hear it (msg-in-earshot): out of earshot the line waits, and within a
;     talk his body keeps with the man he says it to while he has a reason to stay (tasks/attend-talk-task.mc);
;   one verbal act at a time: while a hail of his runs he says only its own lines (one-verbal-act);
;   presented, he holds the turn that talk gives: once the line lacks nothing else (line-ready) he
;     asks for it and waits until it is handed to him, a reply first of those waiting (line-rank).
; With all of it in hand he says the line as what he holds at stake lets him say it, its cost riding
; the SAY and its lies pending on the intent until it is said, voiced in the register he takes toward
; ?audience (formulate-utterance, funcs/utterance.mc; voice-line, below) - or, when he had better say
; nothing, he gives the intent up. EVERY LINE TO A MAN OR A TALK TAKES A TURN, whatever it is; only a
; broadcast (an absent ?audience) and a hail's opening to a man no talk reaches take none (my-turn).
; Unpresented there are no turns, but the line still needs its talk: one line stands on a speaker
; and his listener at a time (sync).
; The SAY said ends the intent; what follows from the line being said is the SAY's own, as it
; ends (line-said, funcs/speech.mc). A line to a talk he is not in, or one nobody else is in, has
; no one to hear it, and a man he cannot get to is not told: the intent is given up - save a line he
; owes him (owed-intent), which stands until it is told (reflexes/obligation-say-reflex.mc).
; ----------------------------------------------------------------------------

; (owed-intent ?intent) - ?intent is for a line @self owes (drivers/say-obligation-driver.mc).
(define-func owed-intent (?intent)
  (is-belief (caused-by ?intent {@self obligation ? ?})))

; (line-in-earshot ?audience ?msg) - whoever ?msg is said to would hear it where @self stands.
(define-func line-in-earshot (?audience ?msg)
  (or (unsubstantial ?audience) (msg-in-earshot ?audience ?msg)))

; (one-verbal-act ?intent) - the line ?intent wants said is one of a hail's own, or no hail of @self's runs.
(define-func one-verbal-act (?intent)
  (or (hail-own-intent ?intent) (not (in-a-hail))))

; (line-ready ?intent ?audience ?msg) - the line ?intent wants said to ?audience lacks nothing but its
; turn: it has a talk to be said in, whoever it is said to would hear it, and it is his one verbal act.
(define-func line-ready (?intent ?audience ?msg)
  (and (line-has-talk ?intent ?audience) (line-in-earshot ?audience ?msg) (one-verbal-act ?intent)))

(driver {@self intent {@self SAY ?msg ?audience}}:?intent
  (preemptive-or
    (try
      (belief {@self go-to ?audience ? /fail /caused_by ?intent}
        (when (not (owed-intent ?intent)))
        (effects (forsake-intent ?intent))))
    (try
      (when (and (is-a ?audience [k talk])
                 (or (not (in-talk @self ?audience)) (not (other-participant-in ?audience)))))
      (effects (forsake-intent ?intent)))
    (try
      (lod presented)
      (when (and (line-ready ?intent ?audience ?msg) (my-turn ?audience)))
      (effects
        (bind (formulate-utterance ?msg ?audience ?intent) ?vetted)
        (bind (vetted-line ?vetted) ?line)
        (set-lied-to ?intent (vetted-lies ?vetted))
        (if (substantial ?line)
            (then (record-told ?intent ?line ?audience)
                  (maintain-proposal {@self SAY ?line ?audience} [/cost (vetted-cost ?vetted)]))
            (else (forsake-intent ?intent)))))
    (try
      (lod unpresented)
      (sync talk @self ?audience)
      (when (line-ready ?intent ?audience ?msg))
      (effects
        (bind (formulate-utterance ?msg ?audience ?intent) ?vetted)
        (bind (vetted-line ?vetted) ?line)
        (set-lied-to ?intent (vetted-lies ?vetted))
        (if (substantial ?line)
            (then (record-told ?intent ?line ?audience)
                  (maintain-proposal {@self SAY ?line ?audience} [/cost (vetted-cost ?vetted)]))
            (else (forsake-intent ?intent)))))
    (try
      (lod presented)
      (bind (what-talk-has-line ?audience @nothing) ?board)
      (when (and (line-ready ?intent ?audience ?msg) (substantial ?board) (not (holds-turn ?board))))
      (effects (turn-request ?board (line-rank ?msg ?audience))))
    (try
      (when (is-a ?audience [k human])
            (not (participant-with ?audience))
            (not (hail-own-intent ?intent))
            (hailed-by ?audience))
      (effects (maintain-proposal {@self take-up ?audience} /preparatory)))
    (try
      (when (is-a ?audience [k human])
            (not (participant-with ?audience))
            (not (hail-own-intent ?intent))
            (not (hailed-by ?audience))
            (new-reason-to-hail ?intent ?audience)
            (or (placed ?audience) (not (sought-in-vain ?audience ?intent)))
            (poll (free-to-hail ?audience)))
      (effects (maintain-proposal {@self hail ?audience} /preparatory /quit-trying-on-fail)))))

; (msg-in-earshot ?listener ?msg) - ?listener would hear @self say ?msg: a person within earshot,
; a talk when every participant @self knows to be in it is. tell closes on its audience until
; this holds.
(define-func msg-in-earshot (?listener ?msg)
  (if (and (is-object ?listener) (is-a ?listener [k talk]))
      (then (unsubstantial (participant-out-of-earshot ?listener ?msg)))
      (else (in-earshot ?listener (voice-sound ?msg)))))

; (participant-out-of-earshot ?talk ?msg) - a participant on the board of the talk ?talk who would not hear @self
; say ?msg where he stands, or @nothing - as for an audience that is no talk.
(define-func participant-out-of-earshot (?talk ?msg)
  (bind @nothing ?far)
  (if (and (is-object ?talk) (is-a ?talk [k talk]))
      (then
        (for-each ?who (talk-participants ?talk)
          (if (and (neq ?who @self) (not (in-earshot ?who (voice-sound ?msg))))
              (then (bind ?who ?far) (break))))))
  ?far)

; (answering-line ?msg ?audience) - the line @self is telling ?audience answers one ?audience said
; to him: the line its message replies to is his.
(define-func answering-line (?msg ?audience)
  (bind (replied-to ?msg) ?line)
  (and (is-belief ?line) (eq ?line.subject ?audience)))

; (line-rank ?msg ?audience) - how soon a line waits its turn: an answer goes first.
(define-func line-rank (?msg ?audience)
  (flip (answering-line ?msg ?audience) 1 0))

; (in-a-hail) - a hail of @self's runs: one verbal act at a time, he says no line but its own until it ends.
(define-func in-a-hail ()
  (substantial (any {@self hail ?})))

(define-const k-class-deference 1)

(define-const k-owed-deference 1)

; What an office @self holds a man in - an inspector, a doctor, a priest - asks of how he speaks to him.
(define-const k-office-deference 1)

(define-const k-closeness-familiarity 2)

(define-const k-formal-deference 1)

(define-const k-deferential-deference 2)

; (voice-line ?msg ?audience) - ?msg as @self says it to ?audience. A broadcast takes no register
; toward a listener; a line to a talk is said as formally as its most deferential participant
; asks, and as nobody's friend.
(define-func voice-line (?msg ?audience)
  (bind (line-subject ?msg) ?subject)
  (cond
    (case (not (is-object ?audience))
      (with-regard ?msg @nothing ?subject))
    (case (is-a ?audience [k talk])
      (with-regard (with-register ?msg (what-formality (talk-deference ?audience)))
                   @nothing ?subject))
    (else
      (with-regard (with-register ?msg
                     (what-formality (deference-toward ?audience))
                     (bond-to ?audience))
                   ?audience ?subject))))

; (line-subject ?msg) - the first one besides @self a sentence of ?msg is about, or @nothing.
(define-func line-subject (?msg)
  (bind @nothing ?subject)
  (for-each ?sentence (msg-content ?msg)
    (if (is-relation ?sentence)
        (then
          (bind ?sentence.subject ?about)
          (if (and (is-object ?about) (neq ?about @self))
              (then (bind ?about ?subject) (break))))))
  ?subject)

(define-func class-rank (?person)
  (cond
    (case {?person class-situation [k upper]} 2)
    (case {?person class-situation [k middle]} 1)
    (case {?person class-situation [k lower]} 0)
    (else -1)))

; (deference-toward ?person) - how far @self defers to ?person: the classes she stands above him, an
; office he holds her in (office-title) and his debt to her, less the familiarity a friend, a partner or
; his family allows - a brother he dislikes is still spoken to as family.
(define-func deference-toward (?person)
  (bind (class-rank @self) ?own)
  (bind (class-rank ?person) ?theirs)
  (+ (flip (and (>= ?own 0) (>= ?theirs 0)) (* k-class-deference (- ?theirs ?own)) 0)
     (+ (flip (substantial (office-title ?person)) k-office-deference 0)
        (+ (flip (any {@self owe ?person}) k-owed-deference 0)
           (flip (familiar-with ?person) (- 0 k-closeness-familiarity) 0)))))

; (familiar-with ?person) - @self holds ?person a friend or closer, a partner, his kin or his family.
(define-func familiar-with (?person)
  (or (substantial (any {@self (labels-named-under [k friend-ties]) ?person}))
      (substantial (any {@self (labels-named-under [k intimate-ties]) ?person}))
      (substantial (any {@self (flag-labels kin-group immediate-family-group) ?person}))))

(define-func talk-deference (?talk)
  (bind @nothing ?most)
  (for-each ?participant (talk-participants ?talk)
    (if (neq ?participant @self)
        (then
          (bind (deference-toward ?participant) ?deference)
          (bind (flip (unsubstantial ?most) ?deference (max ?most ?deference)) ?most))))
  (flip (unsubstantial ?most) 0 ?most))

(define-func what-formality (?deference)
  (cond
    (case (>= ?deference k-deferential-deference) [k deferential])
    (case (>= ?deference k-formal-deference) [k formal])
    (case (<= ?deference (- 0 k-deferential-deference)) [k intimate])
    (case (<= ?deference (- 0 k-formal-deference)) [k familiar])
    (else @nothing)))

; (bond-to ?person) - the closest tie @self holds ?person in, of his partners and the friend ladder.
(define-func bond-to (?person)
  (cond
    (case (substantial (any {@self (labels-named-under [k intimate-ties]) ?person})) [k intimate-ties])
    (case (substantial (any {@self (labels-named-under [k close-friend-ties]) ?person})) [k close-friend-ties])
    (case (substantial (any {@self (labels-named-under [k friend-ties]) ?person})) [k friend-ties])
    (else @nothing)))
