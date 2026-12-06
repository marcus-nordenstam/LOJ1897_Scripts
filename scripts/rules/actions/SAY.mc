; say - THE one speech act. Whatever wants something said composes its message
; ((msg /utterable ...) / (qs /utterable ...)) into an intent to say it, and the say
; driver (drivers/say-driver.mc), the one rule that proposes {@self SAY ?msg ?audience},
; pursues it; this pure act says it aloud. A substantial
; ?audience is a DIRECTED say (the SAY memory's aux is the listener - the
; per-listener untold dedup); an absent audience (_) is an open BROADCAST.
;
; The act-belief the head binds IS the utterance record - born at the install,
; ended here. (xaction ?xsay) hands the body that act's ABS twin, externalized at
; that birth: the record the world carries is the pipeline's own.
;
; A LINE IS SAID WHEN IT HAS BEEN SAID TO ITS END. Everything that follows from it happens
; then, at once and in one place (line-said, funcs/speech.mc): whoever it is for hears it, it is
; logged in the talk it went into, and its speaker knows what he has told and to whom. A line
; that does not reach its end was not said.

(action {@self SAY ?msg ?audience}:?SAY
  (activity (talk-with ?audience))
  (belief-timeout 1 min)
  (motor mouth-motor)
  (flags unique utterance)
  ; A line once begun is said to its end: nothing outbids it on the mouth.
  (flags uninterruptable)
  (presentation
    (state telling)
    (proc-anim tell)
    (preroll 0.0) (in 0.1) (out 0.1))
  (xaction ?xsay)
  (sub [k human] @object)   
  (tar @msg @excl @pattern) 
  ; OPTIONAL by declaration: an absent audience is a BROADCAST, which is a first-class
  ; SAY form (confide / expose / humiliate / the burial announcement all use it).
  (aux @other ?)
  ; THE LENGTH IS THE WORDS: the seconds the line takes to say as the world holds it - the words
  ; the sound and the subtitle carry - when he is presented, never under a second; the player's own
  ; line takes none, and is heard the moment he says it.
  (duration (utterance-seconds ?xsay))

  ; A say starts here, ONCE, when presented: the VOICE - the words rendered, the visemes cut, the
  ; jaw driven, the subtitle put up. Effects run every frame while the audio plays and would say
  ; it again each time.
  ; Nobody is spoken to by two men at once: presented, his intent's driver held the turn this line
  ; takes before proposing it (what-talk-has-line, funcs/talk.mc), and a line to a man or a talk always
  ; takes one; unpresented there are no turns. The board can change between the two - its audience
  ; leaves the talk - so it is expected, not checked. The player's lines take no turn and he has no
  ; mind to read the intent in.
  (init
    (if (presented-lod)
        (then
          (if (is-npc)
              (then (expect (my-turn ?audience)
                            "SAY: the line began without the turn it takes - its board changed since its driver held it")))
          (speak-aloud @self ?msg))))

  ; The unpresented say is heard and not watched: it is said the second after it began, at the
  ; instant the line ends.
  (effects
    (if (unpresented-lod)
        (then (set-outcome ?SAY /succ))))

  ; The speech-state slot the handler claimed at install is released on EVERY end: a slot leaked
  ; per interrupted utterance is a mouth that stops working after a few dozen talks.
  (cease
    (if (succeeded ?SAY)
        (then (line-said ?xsay ?SAY ?audience)))
    (if (presented-lod)
        (then (end-speech @self)))))

; (line-said ?xsay ?SAY ?audience) - @self has said the line ?SAY to ?audience to its end, ?xsay its
; world record. Whoever it is for hears it (deliver-line): the people on the board of the talk it is
; said in (line-hearers, funcs/talk.mc) who are within its earshot - the rest of the room is not
; listening - or, said in no talk or to nobody, everyone within its earshot. It is logged in the talk
; it went into (log-said), which writes the hail record when it is an opening. And a man with a
; mind notes the line in his own record of that talk (record-said), whom it has told what
; (set-told) and whom it lied to (set-lies-heard), and, presented, where its words are said, spends
; the phrases they drew (spend-phrases).
(define-func line-said (?xsay ?SAY ?audience)
  (deliver-line ?xsay (voice-sound ?SAY.target) (line-hearers ?audience))
  (bind (log-said ?SAY ?audience) ?talk)
  (if (is-npc)
      (then
        (record-said ?SAY.target ?talk)
        (set-told ?SAY ?audience)
        (set-lies-heard ?SAY ?audience)
        (if (presented-lod)
            (then (spend-phrases ?xsay))))))

; (line-hearers ?audience) - whom a line said to ?audience is for: the people on the board of the
; talk it is said in - ?audience when its board holds participants, else the talk ?audience is in -
; or @nothing for
; a line said in no talk, which everyone in earshot hears. Nobody listens in on a talk he is not
; in: eavesdropping is a thing a man sets out to do, and no rule has him do it yet.
(define-func line-hearers (?audience)
  (cond (case (unsubstantial ?audience) @nothing)
        (case (not (empty (talk-participants ?audience))) (talk-participants ?audience))
        (case (substantial (what-talk ?audience)) (talk-participants (what-talk ?audience)))
        (else @nothing)))

; (record-line ?SAY ?audience) - the line ?SAY @self said to ?audience, logged in the talk it went
; into (what-talk-has-line); that talk, or @nothing when it went into none. An opening said to a man is a
; hail whoever says it, made in a new talk when it goes into none: the talk's record of that man
; says he is hailed, by @self (bbk-hail, boards/talk.mc).
(define-func record-line (?SAY ?audience)
  (bind (and (is-object ?audience) (is-a ?audience [k human])
             (matches ?SAY.target (formulaic opening-phrase ?..)))
        ?opening)
  (bind (what-talk-has-line ?audience (replied-line ?SAY)) ?talk)
  (if (and ?opening (unsubstantial ?talk))
      (then (bind (new-talk) ?talk)))
  (if (substantial ?talk)
      (then
        (bb-public-write-rec ?talk bbk-line ?SAY [])
        (if ?opening
            (then (bb-public-write-rec ?talk bbk-hail ?audience (/hailer @self /state hailed /line ?SAY))))))
  ?talk)

; (log-said ?SAY ?audience) - the line ?SAY, said by @self to ?audience to its end, is logged in the
; talk it goes into; that talk, or @nothing for a broadcast. A line logged already is not logged again.
(define-func log-said (?SAY ?audience)
  (bind (said-in ?SAY) ?logged)
  (cond (case (substantial ?logged) ?logged)
        (else (record-line ?SAY ?audience))))
