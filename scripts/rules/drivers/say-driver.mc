; ----------------------------------------------------------------------------
; Saying a line, pursued. An intent to say ?msg to ?audience ({@self intent {@self SAY ?msg
; ?audience}}) is held by whatever wants the line said - a task maintains it while it wants it, or
; begins it to have it said whatever comes after - and this is the one rule that proposes SAY, and the
; one that proposes a hail. What must hold before the line is said is PREPARATION, and each rung gets
; one of them:
;   the line has a talk to be said in (line-has-talk): NOBODY SAYS A LINE TO A MAN OR A TALK HE IS
;     NOT IN A TALK WITH, save the hail's own lines - its opening, the response to it, the refusal of
;     it - which are how a talk starts. A man he is not talking with he walks up to until he sees him
;     and the man would hear him (visible, near-enough) - NOBODY HAILS A MAN HE CANNOT SEE - finding
;     him first when he does not know where he is (go-to's placed), and hails him there - the hail's
;     own precondition takes him out of any talk he is in -
;     the hail standing until the two are talking. A hail that fails is made again once what admitted
;     it has changed - the man moved off and is walked up to again, or the hail he could not answer is
;     over - so a man who was not where he was thought to be is sought; one who cannot be found is not
;     told. A man whose hail of him stands unanswered he takes up instead, so the take-up serves the
;     line: turned down, he waits for the man to hail him back while the turn-down holds him off
;     (turned-down-by) and, the hail back taken up, for the man to join him;
;   whoever it is said to would hear it (msg-in-earshot): out of earshot the line waits, and within a
;     talk his presence brings him back by its venue (tasks/maintain-talk-presence-task.mc);
;   one verbal act at a time: while a hail of his runs he says only its own lines (one-verbal-act);
;   presented, he holds the turn that talk gives: he asks for it and waits until it is handed to
;     him, a reply first of those waiting (line-rank).
; With all of it in hand he says the line as what he holds at stake lets him say it, its cost riding
; the SAY (formulate-utterance, funcs/utterance.mc), in the register he takes toward ?audience
; (voice-line, funcs/voice.mc). EVERY LINE TO A MAN OR A TALK TAKES A TURN, whatever it is; only a
; broadcast (an absent ?audience) and a hail's opening to a man no talk reaches take none (my-turn).
; Unpresented there are no turns, but the line still needs its talk: one line stands on a speaker
; and his listener at a time (sync).
; The SAY said ends the intent; what follows from the line being said is the SAY's own, as it
; ends (line-said, funcs/speech.mc). A line to a talk he is not in, or one nobody else is in, has
; no one to hear it, and a man he cannot get to is not told: the intent is given up.
; ----------------------------------------------------------------------------

; (line-in-earshot ?audience ?msg) - whoever ?msg is said to would hear it where @self stands.
(define-func line-in-earshot (?audience ?msg)
  (or (unsubstantial ?audience) (msg-in-earshot ?audience ?msg)))

; (one-verbal-act ?intent) - the line ?intent wants said is one of a hail's own, or no hail of @self's runs.
(define-func one-verbal-act (?intent)
  (or (hail-own-intent ?intent) (not (in-a-hail))))

(driver {@self intent {@self SAY ?msg ?audience}}:?intent
  (preemptive-or
    (try
      (belief {@self go-to ?audience ? /fail /caused_by ?intent}
        (effects (forsake-intent ?intent))))
    (try
      (when (and (is-a ?audience [k talk])
                 (or (not (in-talk @self ?audience)) (not (other-participant-in ?audience)))))
      (effects (forsake-intent ?intent)))
    (try
      (lod presented)
      (when (and (line-has-talk ?intent ?audience) (line-in-earshot ?audience ?msg) (my-turn ?audience)
                 (one-verbal-act ?intent)))
      (bind (formulate-utterance ?msg ?audience) ?vetted)
      (bind (voice-line (vetted-line ?vetted) ?audience) ?line)
      (effects (maintain-proposal {@self SAY ?line ?audience} [/cost (vetted-cost ?vetted)])))
    (try
      (lod unpresented)
      (sync talk @self ?audience)
      (when (and (line-has-talk ?intent ?audience) (line-in-earshot ?audience ?msg) (one-verbal-act ?intent)))
      (bind (formulate-utterance ?msg ?audience) ?vetted)
      (bind (voice-line (vetted-line ?vetted) ?audience) ?line)
      (effects (maintain-proposal {@self SAY ?line ?audience} [/cost (vetted-cost ?vetted)])))
    (try
      (lod presented)
      (bind (what-talk-has-line ?audience @nothing) ?board)
      (when (and (line-has-talk ?intent ?audience) (substantial ?board) (not (holds-turn ?board))))
      (effects (turn-request ?board (line-rank ?msg ?audience))))
    (try
      (when (is-a ?audience [k human])
            (not (participant-with ?audience))
            (not (hail-own-intent ?intent))
            (not (hailed-by ?audience))
            (poll (not (and (near-enough [k talk-distance] ?audience) (visible ?audience))))
            (poll (open-to-hail ?audience)))
      (effects (maintain-proposal {@self go-to ?audience [k talk-distance]} /preparatory)))
    (try
      (when (is-a ?audience [k human])
            (not (participant-with ?audience))
            (not (hail-own-intent ?intent))
            (not (hailed-by ?audience))
            (poll (near-enough [k talk-distance] ?audience))
            (poll (visible ?audience))
            (poll (free-to-hail ?audience)))
      (effects (maintain-proposal {@self hail ?audience} /preparatory /quit-trying-on-fail)))
    (try
      (when (and (is-a ?audience [k human])
                 (not (participant-with ?audience))
                 (not (hail-own-intent ?intent))
                 (hailed-by ?audience)))
      (effects (maintain-proposal {@self take-up ?audience} /preparatory)))))
