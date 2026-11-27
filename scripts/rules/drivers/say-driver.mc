; ----------------------------------------------------------------------------
; Saying a line, pursued. An intent to say ?msg to ?audience ({@self intent {@self SAY ?msg
; ?audience}}) is held by whatever wants the line said - a task maintains it while it wants it, or
; begins it to have it said whatever comes after - and this is the one rule that proposes SAY. The
; speaker does the moving, never the man spoken to. What must hold before the line is said is
; PREPARATION, and each rung gets one of them:
;   the line has a talk to be said in (line-has-talk): NOBODY SAYS A LINE TO A MAN OR A TALK HE IS
;     NOT IN A TALK WITH, save the hail's own lines - its opening, the response to it, the refusal of
;     it - which are how a talk starts. A man he is not talking with is hailed first, from where he
;     would hear and see him (the hail's own preconditions walk him there), the hail standing until
;     the two are talking. A man whose hail of him stands unanswered he takes up instead, so the
;     take-up serves the line: turned down, he waits for the man to hail him back while the
;     turn-down holds him off (turned-down-by) and, the hail back taken up, for the man to join
;     him; he gives the line up after, as he does a hail that failed otherwise;
;   he is with ?audience, a man: out of earshot he goes to him;
;   every participant of a talk he tells would hear him: he closes on one out of earshot;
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

; (in-sight-and-earshot ?audience ?msg) - ?audience would hear and see @self say ?msg where he stands.
(define-func in-sight-and-earshot (?audience ?msg)
  (and (or (unsubstantial ?audience) (msg-in-earshot ?audience ?msg))
       (or (not (is-a ?audience [k human])) (visible ?audience))))

(driver {@self intent {@self SAY ?msg ?audience}}:?intent
  (and
    (try
      (lod presented)
      (when (and (line-has-talk ?intent ?audience) (in-sight-and-earshot ?audience ?msg) (my-turn ?audience)))
      (bind (formulate-utterance ?msg ?audience) ?vetted)
      (bind (voice-line (vetted-line ?vetted) ?audience) ?line)
      (effects (maintain-proposal {@self SAY ?line ?audience} [/cost (vetted-cost ?vetted)])))
    (try
      (lod unpresented)
      (sync talk @self ?audience)
      (when (and (line-has-talk ?intent ?audience) (in-sight-and-earshot ?audience ?msg)))
      (bind (formulate-utterance ?msg ?audience) ?vetted)
      (bind (voice-line (vetted-line ?vetted) ?audience) ?line)
      (effects (maintain-proposal {@self SAY ?line ?audience} [/cost (vetted-cost ?vetted)])))
    (try
      (lod presented)
      (when (and (is-a ?audience [k human])
                 (line-has-talk ?intent ?audience)
                 (not (in-sight-and-earshot ?audience ?msg))
                 (or (not (in-shouting-distance ?audience)) (my-turn ?audience))))
      (effects (maintain-proposal {@self go-to ?audience earshot} /preparatory)))
    (try
      (lod unpresented)
      (when (and (is-a ?audience [k human])
                 (line-has-talk ?intent ?audience)
                 (not (in-sight-and-earshot ?audience ?msg))))
      (effects (maintain-proposal {@self go-to ?audience earshot} /preparatory)))
    (try
      (bind (participant-out-of-earshot ?audience ?msg) ?far)
      (when (and (substantial ?far) (my-turn ?audience)))
      (effects (maintain-proposal {@self go-to ?far earshot} /preparatory)))
    (try
      (lod presented)
      (bind (what-talk-has-line ?audience @nothing) ?board)
      (when (and (line-has-talk ?intent ?audience) (substantial ?board) (not (holds-turn ?board))))
      (effects (turn-request ?board (line-rank ?msg ?audience))))
    (try
      (when (and (is-a ?audience [k human])
                 (not (participant-with ?audience))
                 (not (hail-own-intent ?intent))
                 (not (hailed-by ?audience))
                 (hailable ?audience)))
      (effects (maintain-proposal {@self hail ?audience} /preparatory)))
    (try
      (when (and (is-a ?audience [k human])
                 (not (participant-with ?audience))
                 (not (hail-own-intent ?intent))
                 (hailed-by ?audience)))
      (effects (maintain-proposal {@self take-up ?audience} /preparatory)))
    (try
      (belief {@self hail ?audience /fail /caused_by ?intent}
        (when (and (not (in-same-talk @self ?audience))
                   (not (turned-down-by ?audience))
                   (not (in-talk @self (hail-talk ?audience @self)))))
        (effects (forsake-intent ?intent))))
    (try
      (when (and (is-a ?audience [k talk])
                 (or (not (in-talk @self ?audience)) (not (other-participant-in ?audience)))))
      (effects (forsake-intent ?intent)))
    (try
      (belief {@self go-to ? earshot /fail /caused_by ?intent}
        (effects (forsake-intent ?intent))))))
