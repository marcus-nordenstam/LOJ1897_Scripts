; ----------------------------------------------------------------------------
; talk.mc - who hears whom, how a man answers being hailed, and how a talk
; he opened goes.
;
; Speech has one rule that proposes SAY: the driver of an intent to say (drivers/say-driver.mc)
; says one thing where its audience can hear it. A man is in a talk while he holds
; {<talk> participant @self}: a hail taken up or a take-up begins it, and it ends when he is
; alone in it, sees nobody else in it, or has taken his leave (thinks/talk-over-think.mc). Nothing
; he does keeps it: attend-talk only keeps his body with the others.
;
; A TALK is ONE object, shared (share-object): the opener invents it, and every participant
; holds his own copy of it, linked to the one the world keeps. Its public board is what keeps the
; group in step: its bbk-roster records are who is on it (talk-participants), each with his
; standing, and its bbk-line log what has been said in it, and when. Joining writes his record and
; leaving clears it; a change to either wakes every participant reading it, busy or not, and each mirrors it in his own mind
; (talk-roster-join / -leave). When the last participant leaves, the board is empty and the
; world lets the talk go. What a man knows of a talk
; is his own beliefs, kept to the board: {<talk> participant <participant>} for each participant, one
; interval per spell (talk-roster-join / -leave), {<talk> venue <space>} while he is in
; it, {<talk> occasion <activity>} when it was started within one.
;
; A TALK STARTED WITHIN AN ACTIVITY: two men who both take part in an occasion - a wedding, a supper -
; or in a shift - the barman, his customer at the bar, his co-worker (funcs/activities.mc) - when the
; one hails the other start their talk within it. Each man records it ONCE, as the talk comes into his
; mind - the hailer as his hail is made, the man hailed as he hears it - by what he himself takes part
; in and where he sees the other (note-talk-within), and never changes it. What task selection weighs is
; what the talk is PART OF now (within-activity, funcs/activities.mc): the deepest activity offering
; conversation that every man in it takes part in - the wedding, then the supper its men sit down to
; eat together - so it never competes with that activity's own acts; two talks within one wedding are
; siblings, and compete as any two of his top-tasks do; a talk joined by a man outside the wedding, or
; walked out of it, is part of it no more.
;
; A HAIL is a man hailing @self into a talk, the same at both levels of detail and kept on the
; boards. It is made IN a talk from its first instant: the one @self is in, else a new one its
; opening makes (record-line). Nobody goes on a talk's board by being
; hailed or by hailing: a man is on it (bbk-roster, boards/talk.mc) only once he holds his part in
; it, which each man writes for himself (add-participant) - @self as he takes the hail up, the hailer once
; it is taken up. The hail is MADE by its opening, a (formulaic opening-phrase ..) said to @self to
; its end: from then the talk's record of him (bbk-hail) says he is hailed and by whom (hailer-in).
; He answers on that record - taken as he takes it up, turned-down as he refuses it - and the hailer
; clears it when his hail is over. It is always answered: he takes it up or turns it down, for a reason
; of his or for the act that outbid taking it up (drivers/answer-hail-driver.mc). A new talk a hail
; that was never taken up leaves with nobody on it is let go (let-go-talk).
;
; The funcs at the foot are the player's side, asked by the host: whom he can hail, his
; opening and parting lines, and whether a man has taken him up.
; ----------------------------------------------------------------------------



; (voice-sound ?msg) - the sound saying ?msg makes: a shout when it rides a raised voice
; (/(voice-mod shout)), else speech. Only a behaviour that shouts writes the rider; any other
; speaker closes on his listener and speaks.
(define-func voice-sound (?msg)
  (flip (eq (msg-rider ?msg /voice-mod) shout) shout speech))

; (in-shouting-distance ?listener) - ?listener would hear @self shout, where he stands.
(define-func in-shouting-distance (?listener)
  (in-earshot ?listener shout))

; (hail-utility ?speaker) - the utility to @self of taking up ?speaker's hail, as a packed utility: an
; obligation when it is a law officer's, or when he answers to ?speaker - each above a Sunday's church -
; else what the hail's opening states it is for, as he holds it: money offered him, what taking it is to
; him (offer-utility, funcs/exchange.mc); else a want at its default. News said as the opening is told
; by its saying, so it leaves the take-up the price of who hails. What ?speaker is to him is the act's
; own utility (act-utility).
(define-func hail-utility (?speaker)
  (cond (case (matches ?speaker <a-lawman>) (utility obligation k-hail-authority-value))
        (case (matches ?speaker <what-authority-over @self>) (utility obligation k-hail-answers-to-value))
        (case (gives-opening (hail-line ?speaker @self)) (offer-utility ?speaker))
        (else (utility want k-hail-want-value))))

; (hail-response ?opening) - the response a hail's opening asks for, the phrase its own phrase is
; answered by (answered-by): a man who introduced himself by his office ((formulaic 
; authority-opening <job kind>)) is answered by it. A (formulaic ..) quotes its args, so the office
; is read off the opening first.
(define-func hail-response (?opening)
  (bind (answered-by ?opening) ?response)
  (if (matches ?opening (formulaic authority-opening ?..))
      (then (bind (nth k-formulaic-office-field ?opening) ?office)
            (formulaic /reply ?response ?office))
      (else (formulaic /reply ?response))))

; (happened-since ?event ?since) - ?event came no earlier than ?since: than its end once it is
; over, than its start while it runs.
(define-func happened-since (?event ?since)
  (<= (elapsed /seconds ?event) (elapsed /seconds ?since)))

; (any-happened-since ?events ?since) - one of the events in the list ?events came since ?since.
(define-func any-happened-since (?events ?since)
  (bind @false ?found)
  (for-each ?one ?events
    (if (happened-since ?one ?since)
        (then
          (bind @true ?found)
          (break))))
  ?found)

; (what-talk ?participant) - the talk whose board holds ?participant, or @nothing. A
; man takes part in one talk at a time.
(define-func what-talk (?participant)
  (bind @nothing ?talk)
  (for-each ?one (bb-public-every ? bbk-roster ?participant)
    (bind ?one ?talk)
    (break))
  ?talk)

; (in-talk ?participant ?talk) - ?talk's board holds ?participant: he holds his part in it.
(define-func in-talk (?participant ?talk)
  (and (substantial ?talk) (substantial (bb-public-any ?talk bbk-roster ?participant))))

; said-to (define-func /said-to) - @true when a line said to ?audience is said to ?man: he is the man
; it is said to, or he takes part in the talk it is said to.
(define-func /said-to said-to (?audience ?man)
  (cond (case (or (eq ?audience ?man) (and (is-object ?audience) (in-talk ?man ?audience))) @true)
        (else @false)))

; (shared-talk ?participant) - the talk @self and ?participant both take part in, or @nothing: the
; discourse a line ?participant says to him belongs to. A line overheard from a talk he is not in has none.
(define-func shared-talk (?participant)
  (flip (in-same-talk @self ?participant) (what-talk @self) @nothing))

; A LINE SAID TO A MAN IN A TALK IS SAID IN THAT TALK, and the talk's log (bbk-line, boards/talk.mc)
; records it. The line it replies to rides on its message (the reply-to rider): that is how a reply
; is told from its line, in either mind. An opening goes into the talk its hail is made in, and a
; reply into the talk of the line it replies to. A line to a man in no talk - nobody has hailed him -
; is in none and is logged nowhere.

; (logged-in ?talk ?line) - ?talk when its log holds the line ?line, else @nothing.
(define-func logged-in (?talk ?line)
  (if (and (substantial ?talk) (substantial (bb-public-read-rec ?talk bbk-line ?line)))
      (then ?talk)
      (else @nothing)))

; (said-in ?line) - the talk whose log holds the line ?line, or @nothing: the talk it was said to, a
; talk its speaker or its audience is in, or the talk a hail of the speaker's on the audience is made in.
; The host keeps the player's view of the talk it answers.
(define-func /said-in said-in (?line)
  (bind ?line.subject ?speaker)
  (bind ?line.auxiliary ?audience)
  (bind @nothing ?found)
  (if (and (is-object ?audience) (is-a ?audience talk))
      (then (bind (logged-in ?audience ?line) ?found)))
  (if (unsubstantial ?found)
      (then (bind (logged-in (what-talk ?speaker) ?line) ?found)))
  (if (and (unsubstantial ?found) (is-object ?audience) (is-a ?audience human))
      (then
        (bind (logged-in (what-talk ?audience) ?line) ?found)
        (if (unsubstantial ?found)
            (then (bind (logged-in (hail-talk ?speaker ?audience) ?line) ?found)))))
  ?found)

; (what-talk-has-line ?audience ?replied) - the talk a line @self says to ?audience goes into: the one the line
; ?replied it replies to was said in; else ?audience itself when it is a talk; else the one
; ?audience's hail of @self stands in; else the one ?audience is in; else @nothing - a broadcast,
; or a line to a man in no talk.
(define-func what-talk-has-line (?audience ?replied)
  (bind @nothing ?talk)
  (if (is-belief ?replied)
      (then (bind (said-in ?replied) ?talk)))
  (if (and (unsubstantial ?talk) (substantial ?audience))
      (then
        (bind (cond (case (is-a ?audience talk) ?audience)
                    (case (substantial (hail-talk ?audience @self)) (hail-talk ?audience @self))
                    (else (what-talk ?audience)))
              ?talk)))
  ?talk)

; (hail-talk ?hailer ?hailed) - the talk whose board holds ?hailer's hail of ?hailed (bbk-hail), as
; @self knows it, or @nothing: a hail of @self by the opening he heard, any other only in a talk he
; already knows - the one his own hail was made in, or one he is in.
(define-func hail-talk (?hailer ?hailed)
  (bind @nothing ?found)
  (for-each ?talk (cond (case (eq ?hailed @self) (bb-public-every ? bbk-hail @self))
                        (else (bb-public-every ? bbk-hail ?hailed /known)))
    (if (eq (bb-public-read-rec ?talk bbk-hail ?hailed /hailer) ?hailer)
        (then (bind ?talk ?found) (break))))
  ?found)

; (talk-with ?partner) - the talk @self and ?partner talk in: the one both are in, else the one a hail
; between the two stands in, either's of the other, else @nothing - a talk ?partner holds without @self
; is none of his; a talk is itself, and nobody (a line said to all in earshot) is in none. It is the
; activity a line is said in (actions/SAY.mc): every line is its talk's own act.
(define-func talk-with (?partner)
  (cond (case (unsubstantial ?partner) @nothing)
        (case (is-a ?partner talk) ?partner)
        (case (in-same-talk @self ?partner) (what-talk @self))
        (case (substantial (hail-talk @self ?partner)) (hail-talk @self ?partner))
        (else (hail-talk ?partner @self))))

; (hail-state ?hailer ?hailed) - the state of ?hailer's hail of ?hailed: hailed, taken or turned-down,
; or @nothing when none stands.
(define-func hail-state (?hailer ?hailed)
  (bind (hail-talk ?hailer ?hailed) ?talk)
  (cond (case (unsubstantial ?talk) @nothing)
        (else (bb-public-read-rec ?talk bbk-hail ?hailed /state))))

; (set-hail-state ?hailer ?state) - @self answers ?hailer's hail of him: its record says ?state, taken
; or turned-down. A hail that no longer stands has no record to answer.
(define-func set-hail-state (?hailer ?state)
  (bind (hail-talk ?hailer @self) ?talk)
  (if (substantial ?talk)
      (then (bb-public-write-rec ?talk bbk-hail @self /(state ?state)))))

; (hail-line ?hailer ?hailed) - the opening ?hailer hailed ?hailed with, as @self holds it, or
; @nothing when no hail of his stands or @self did not hear it.
(define-func hail-line (?hailer ?hailed)
  (bind (hail-talk ?hailer ?hailed) ?talk)
  (bind @nothing ?line)
  (if (substantial ?talk)
      (then (bind (bb-public-read-rec ?talk bbk-hail ?hailed /line) ?line)))
  (flip (is-belief ?line) ?line @nothing))

; (hailed-in ?talk) - @self is hailed in ?talk and has not answered.
(define-func hailed-in (?talk)
  (eq (bb-public-read-rec ?talk bbk-hail @self /state) hailed))

; (hailing ?partner) - a hail of @self's stands on ?partner, answered or not.
(define-func hailing (?partner)
  (substantial (hail-state @self ?partner)))

; (hailed-by ?partner) - a hail of ?partner's stands on @self, unanswered.
(define-func hailed-by (?partner)
  (eq (hail-state ?partner @self) hailed))

; (saying-opening ?partner) - an opening of @self's to ?partner is on his mouth.
(define-func saying-opening (?partner)
  (substantial (any {@self SAY (formulaic opening-phrase ?..) ?partner})))

; (hail-opening ?partner) - the line @self opens his hail of ?partner with: urgent news he means to tell
; him (urgent-line) makes it a call, by what he calls ?partner (vocative, funcs/address.mc) - "Inspector!",
; "Sir!", "Miss!"; else a thing he means to offer him, said as a give (a payment or a gift, never a bribe),
; so ?partner hears what the hail is for; else a greeting. What he means to tell him waits until
; ?partner has taken the hail up: a hail asks for a talk, it never barges into one. What the line is
; decides it, never what it is worth.
(define-func hail-opening (?partner)
  (bind (formulaic greeting-opening) ?opening)
  (bind @nothing ?give)
  (bind @false ?urgent)
  (for-each ?intent (every <intends-to-say @self ? ?partner>:@o)
    (bind ?intent.target ?act)
    (bind ?act.target ?line)
    (if (and (not (hail-own-intent ?intent)) (urgent-line ?line))
        (then (bind @true ?urgent)))
    (if (matches ?line (formulaic gift-offer))
        (then (bind gift-opening ?give)))
    (if (matches ?line (formulaic payment-offer))
        (then (bind payment-opening ?give))))
  (cond (case ?urgent
          (bind (vocative ?partner) ?called)
          (formulaic urgent-opening ?called))
        (case (substantial ?give) (formulaic /opener ?give))
        (else ?opening)))

; (urgent-line ?msg) - the line ?msg tells a fact whose value is urgent (the urgent flag, ontology
; concepts.mon), or names a man or thing by one, "a body": news that those close to whom it befell must
; hear now - a death.
(define-func urgent-line (?msg)
  (bind @false ?urgent)
  (for-each ?fact (concat (said-content-relations ?msg) (described-content-relations ?msg))
    (if (and (is-kind ?fact.target) (has-flag ?fact.target urgent))
        (then (bind @true ?urgent) (break))))
  ?urgent)

; (clear-hail ?hailed) - @self's hail of ?hailed is over: its record goes.
(define-func clear-hail (?hailed)
  (bind (hail-talk @self ?hailed) ?talk)
  (if (substantial ?talk)
      (then (bb-public-clear-rec ?talk bbk-hail ?hailed))))

; (let-go-talk ?talk) - when nobody is on ?talk's board any more its log goes, and with it the board
; that keeps the talk.
(define-func let-go-talk (?talk)
  (if (and (substantial ?talk) (empty (talk-participants ?talk)))
      (then (bb-public-clear ?talk bbk-line))))

; (in-same-talk ?participant ?partner) - both are on one talk's board, each holding his part in it:
; they talk together. A hail standing between them is not yet talking.
(define-func in-same-talk (?participant ?partner)
  (in-talk ?partner (what-talk ?participant)))

; A LINE IN A TALK TAKES ITS TURN: one man at a time speaks in a talk, the rest wait for its turn,
; and the man who is done hands it on (turn-request, holds-turn, turn-release - the engine's). A
; turn is a talk's and nothing else's, so a line needs one board at most: a line to a talk, or to a
; man in one, takes that talk's turn. EVERY LINE TO A MAN OR A TALK TAKES ONE: a man in no talk is
; not spoken to until a hail has put him in one (drivers/say-driver.mc). Only a broadcast, a line
; to nobody in particular, takes none. A reply takes its turn like any line and goes first of those waiting (line-rank), so
; it is said once the line it replies to is over; of the others the man longest since he last
; spoke goes first. A man spoken to in his talk stays where he is (heed-speaker). The turn a line
; takes is that of the talk it goes into (what-talk-has-line).

; A REPLY SAYS WHAT IT REPLIES TO, ON ITSELF: the rule that wants a reply said puts the line it
; replies to on the message as its reply-to rider (as-reply-to), and the line carries it wherever it
; goes - in the SAY, in the talk's log, in each hearer's memory of it. The rider is the line itself,
; an act the world holds: every hearer of it reads it as his own copy of that line.

; (as-reply-to ?msg ?line) - the message ?msg as a reply to the line ?line.
(define-func as-reply-to (?msg ?line)
  (set-msg-rider ?msg /(reply-to ?line)))

; (replied-to ?msg) - the line the message ?msg replies to, as it carries it, or @nothing.
(define-func replied-to (?msg)
  (bind (msg-rider ?msg /reply-to) ?replied)
  (flip (is-belief ?replied) ?replied @nothing))

; (replied-line ?line) - the line the line ?line replies to, as its message carries it, or @nothing.
(define-func replied-line (?line)
  (replied-to ?line.target))

; (my-turn ?audience) - @self may speak to ?audience now: he holds the turn of the talk the line
; takes, or it takes none - a broadcast, or a hail's opening to a man no talk reaches, the one line
; such a man is said (drivers/say-driver.mc).
(define-func my-turn (?audience)
  (bind (what-talk-has-line ?audience @nothing) ?board)
  (cond (case (unsubstantial ?board) @true)
        (else (holds-turn ?board))))

; (speaking) - a line of @self's is being said: his SAY runs, and it holds his turn until it ends
; however it ends, whatever became of the intent behind it.
(define-func speaking ()
  (substantial (any {@self SAY ?})))

; (hail-own-intent ?intent) - ?intent is to say one of a hail's own lines: a hail, a take-up or a
; turn-down of @self's wants it said - an opening, the response to one, the refusal of one. They are
; how a talk starts, so they are the lines said to a man @self is in no talk with.
(define-func hail-own-intent (?intent)
  (or (substantial (caused-by ?intent {@self hail ? /ever}))
      (substantial (caused-by ?intent {@self take-up ? /ever}))
      (substantial (caused-by ?intent {@self turn-down ? ? /ever}))))

; (participant-with ?audience) - @self holds his part in the talk ?audience, or talks with the man
; ?audience.
(define-func participant-with (?audience)
  (flip (is-a ?audience talk) (in-talk @self ?audience) (in-same-talk @self ?audience)))

; (line-has-talk ?intent ?audience) - the line @self means to say by ?intent to ?audience may be said:
; it is a broadcast, he is a participant with ?audience, or it is one of a hail's own lines.
(define-func line-has-talk (?intent ?audience)
  (or (unsubstantial ?audience) (participant-with ?audience) (hail-own-intent ?intent)))

; (pursuit-cost ?partner) - what pursuing ?partner in talk costs @self, out of k-pursuit-value:
; more for every other man already holding him (partner-claims), and for a while after they part, so
; partners spread and change without thrashing. What ?partner is to him, and how keen he is on
; company, is the act's own utility (act-utility).
(define-func pursuit-cost (?partner)
  (- k-pursuit-value (pursuit-left ?partner k-pursuit-value)))

(define-func pursuit-left (?partner ?base)
  (bind (/ ?base (+ 1.0 (* k-partner-busy-weight (partner-claims ?partner)))) ?appeal)
  (bind (any /most-substantial {? participant @self /past /most-recent}) ?left)
  (bind @nothing ?parted)
  (if (is-belief ?left)
      (then (bind ?left.subject ?left-talk)
            (if (substantial (any <ever-in-talk ?left-talk ?partner>))
                (then (bind ?left ?parted)))))
  (cond (case (is-belief ?parted)
              (* ?appeal (clamp (/ (+ /float (elapsed /minutes ?parted) 0) k-partner-refresh-minutes) k-partner-fresh-floor 1.0)))
        (else ?appeal)))

; (partner-claims ?partner) - how many other men already hold ?partner: the other participants of a talk he
; is in that is not @self's. Hails are not counted: two men hailing one would each lower the other's utility
; of pursuing him the moment the other hailed, and they would take turns hailing him every second.
(define-func partner-claims (?partner)
  (bind 0.0 ?claims)
  (bind (what-talk ?partner) ?theirs)
  (if (and (substantial ?theirs) (not (in-talk @self ?theirs)))
      (then (bind (+ /float (count (talk-participants ?theirs)) -1) ?claims)))
  ?claims)

; (add-hailed-participant ?partner ?take-up) - @self takes ?partner's standing hail up by ?take-up: he holds his
; part in the talk it hailed him in - ?partner takes his own as his hail ends taken up - and a
; turn-down of his own by ?partner is forgotten. @false when the hail no longer stands - it has ended
; and taken its record with it - or the talk seats no one more and ?partner is not on it.
(define-func add-hailed-participant (?partner ?take-up)
  (bind (hail-talk ?partner @self) ?talk)
  (bind (and (substantial ?talk) (hailed-in ?talk)
             (seat-for ?talk ?partner))
        ?seated)
  (if ?seated
      (then (add-participant ?talk ?take-up)))
  ?seated)

; (hailer-in ?talk) - the man hailing @self in ?talk, as its record of him says, or @nothing.
(define-func hailer-in (?talk)
  (flip (hailed-in ?talk) (bb-public-read-rec ?talk bbk-hail @self /hailer) @nothing))

; (hail-taken ?hailer ?hailed) - ?hailed answered ?hailer's hail, or hails him back in the talk it stands in.
(define-func hail-taken (?hailer ?hailed)
  (bind (hail-state ?hailer ?hailed) ?state)
  (cond (case (eq ?state taken) @true)
        (case (neq ?state hailed) @false)
        (else (bind (hail-state ?hailed ?hailer) ?back)
              (and (or (eq ?back hailed) (eq ?back taken))
                   (eq (hail-talk ?hailed ?hailer) (hail-talk ?hailer ?hailed))))))

; (hail-turned-down ?partner) - ?partner turned down @self's hail of him.
(define-func hail-turned-down (?partner)
  (eq (hail-state @self ?partner) turned-down))

; (add-participant ?talk ?act) - @self is a participant of ?talk: his standing on its board is in, and he
; knows himself a participant of it, caused by ?act that joins him, and its venue when he did not yet (talk-venue);
; a man who owes the report of a crime joins it about that crime (report-matter, funcs/report.mc).
; Recording the talk he is in already changes nothing. A man is in one talk at a time, and comes into
; one only from outside any.
(define-func add-participant (?talk ?act)
  (check (or (eq ?act.label take-up) (eq ?act.label hail))
         "add-participant: only a take-up, or a hail taken up, brings a man into a talk")
  (for-each ?old (bb-public-every ? bbk-roster @self)
    (check (or (eq ?old ?talk) (not (in-talk @self ?old)))
           "add-participant: a man came into a talk while a participant of another"))
  (bb-public-write-rec ?talk bbk-roster @self /(standing in))
  (if (unsubstantial (any {?talk participant @self}))
      (then
        (begin-belief {?talk participant @self /(caused-by ?act)})))
  (if (unsubstantial (any {?talk venue ?}))
      (then (begin-belief {?talk venue (talk-venue ?talk ?act.target)})))
  (report-matter ?talk))

; (talk-venue ?talk ?partner) - where ?talk is held as @self comes into it: the smallest space holding him,
; the others in it and ?partner, whom he joins it with, as he knows where each is - the room, almost
; always, indoors; the house when they stand in two of its rooms.
(define-func talk-venue (?talk ?partner)
  (bind (spatial @self space) ?tv-space)
  (repeat k-talk-venue-climb
    (if (and (substantial ?tv-space) (not (holds-talkers ?tv-space ?talk ?partner)))
        (then (bind (space-above ?tv-space) ?tv-space))))
  ?tv-space)

; How many spaces up from his own the venue of a talk he joins is sought: room, unit, building, out of doors.
(define-const k-talk-venue-climb 3)

; (holds-talkers ?space ?talk ?partner) - ?partner and every participant of ?talk are within ?space.
(define-func holds-talkers (?space ?talk ?partner)
  (bind (within-venue ?partner ?space) ?ht-holds)
  (for-each ?ht-participant (talk-participants ?talk)
    (if (not (within-venue ?ht-participant ?space))
        (then (bind @false ?ht-holds) (break))))
  ?ht-holds)

; (space-above ?space) - the space ?space lies within: a room's unit or building, a unit's building, a
; building's surroundings; @nothing.
(define-func space-above (?space)
  (cond (case (is-a ?space room) (place-holding ?space))
        (case (is-a ?space unit) (tolerate (spatial ?space building)))
        (else (tolerate (spatial ?space space)))))

; (started-within ?activity) - the activity ?activity was started within, as @self holds it: the
; occasion or shift a talk was begun in (note-talk-within), the wedding or shift a meal at a table was
; begun in (make-meal, funcs/table-meals.mc), or @nothing.
(define-func started-within (?activity)
  (bind (any /most-substantial {?activity occasion ?}) ?within)
  (flip (is-belief ?within) ?within.target @nothing))

; (note-talk-within ?talk ?within) - ?talk comes into @self's mind by his hail or his taking one up,
; an act that is a part of ?within, the activity running as he did it: the talk was started within it.
; A talk he takes part in already, or holds as started within one, is as he holds it.
(define-func note-talk-within (?talk ?within)
  (if (and (substantial ?talk) (is-object ?within) (not (in-talk @self ?talk))
           (unsubstantial (any {?talk occasion ?})))
      (then (begin-belief {?talk occasion ?within}))))

; A BUSY LINE tells whom it is said to that its speaker is busy: a hail turned down, or a talk
; broken off, for a top-task of his that outbid it - the busy refusal naming it, the curt refusal naming
; nothing (drivers/answer-hail-driver.mc), and the excuse he goes with, attending's closing
; (tasks/attend-talk-task.mc) or the goodbye before he hails another (out-of-talk,
; funcs/preconditions.mc). Turned down or left, the two men are left the same. The man it was said to
; holds the speaker BUSY ({?speaker busy ?line}, note-busy, funcs/speech.mc) until he sees him idle or
; dwelling away from where he said it (holds-busy), and hails him only then. The speaker, when the line
; named his business, OWES him a hail of his own once the act he named no longer runs (owe-hail-back,
; reflexes/obligation-hail-reflex.mc, drivers/hail-obligation-driver.mc); the curt refusal is a rebuff and owes
; nothing. A line he says to him in a talk they share, by either
; man's hail, discharges what he owes, and so does his hail of him turned down: he came back, and what
; he owed is paid. A reply he owes is no obligation of this kind: it lives on the
; line's record in the talk it was said in, and goes with that talk (bbk-line, boards/talk.mc).

; (leave-due ?talk) - @self has his leave to take of ?talk: he holds his part in it, another in it would
; hear his goodbye, and no goodbye of his to it is over since he took his part.
(define-func leave-due (?talk)
  (and (in-talk @self ?talk) (other-participant-in ?talk) (not (took-leave-of ?talk))))

; (took-leave-of ?talk) - a goodbye of @self's to ?talk concluded since he took his part in it, said or
; not: a goodbye that fails holds nobody in a talk. One interrupted was dropped before its line, its
; leaving now another act's, and is no leave taken.
(define-func took-leave-of (?talk)
  (bind (any /most-substantial {?talk participant @self}) ?tl-part)
  (and (is-belief ?tl-part)
       (or (substantial (any {@self say-goodbye ?talk ? /succ /past} (where (happened-since @o ?tl-part))))
           (substantial (any {@self say-goodbye ?talk ? /fail /past} (where (happened-since @o ?tl-part)))))))

; (leave-purpose ?say-goodbye ?for) - what @self leaves a talk by his goodbye ?say-goodbye to do: the act the
; intent behind it is for, the nearest up its causes - he goes to the Red Lion, never to find the shop
; on his way there - else ?for, the act it is the first step of; @nothing when he leaves for nothing in
; particular.
(define-func leave-purpose (?say-goodbye ?for)
  (bind (caused-by /recurse ?say-goodbye {@self intent ?}) ?lp-intent)
  (cond (case (unsubstantial ?for) @nothing)
        (case (is-belief ?lp-intent) ?lp-intent.target)
        (else ?for)))

; (leave-line ?say-goodbye ?for ?talk) - the goodbye @self says to ?talk, chosen as he says it: an excuse naming
; what he leaves to do (leave-purpose); else a rebuff when one in it is one he is averse to (averse-in);
; else a plain goodbye.
(define-func leave-line (?say-goodbye ?for ?talk)
  (bind (leave-purpose ?say-goodbye ?for) ?ll-purpose)
  (bind @nothing ?ll-business)
  (if (substantial ?ll-purpose)
      (then (bind (under-way ?ll-purpose) ?ll-business)))
  (cond (case (substantial ?ll-business) (formulaic excused-leave-taking ?ll-business))
        (case (averse-in ?talk) (formulaic rebuff-leave-taking))
        (else (formulaic bye-leave-taking))))

; (averse-in ?talk) - another participant of ?talk is one @self is averse to (averse-to, funcs/friendship.mc).
(define-func averse-in (?talk)
  (bind @false ?averse)
  (for-each ?participant (talk-participants ?talk)
    (if (and (neq ?participant @self) (averse-to ?participant))
        (then (bind @true ?averse) (break))))
  ?averse)

; (left-for ?talk) - the purpose @self took his leave of ?talk for, by a goodbye naming it, while it
; still runs, else @nothing: he is held to it, and nothing takes him back into that talk until it is
; done or has failed.
(define-func left-for (?talk)
  (bind @nothing ?lf-pending)
  (for-each ?say-goodbye (every {@self say-goodbye ?talk ? /succ /ever})
    (bind (leave-purpose ?say-goodbye ?say-goodbye.auxiliary) ?lf-purpose)
    (if (and (substantial ?lf-purpose) (business-runs ?lf-purpose ?say-goodbye))
        (then (bind ?lf-purpose ?lf-pending) (break))))
  ?lf-pending)

; (busy-reason ?msg) - what the line ?msg gives as its speaker's business: the act a refusal, an
; offer refused or an excuse names, or the phrase of a busy refusal naming none; @nothing for any other
; line - weary of company, a bye, a question refused, money he will not take.
(define-func busy-reason (?msg)
  (cond (case (or (matches ?msg (formulaic excused-refusal ?..))
                  (matches ?msg (formulaic excused-offer-refusal ?..))
                  (matches ?msg (formulaic excused-leave-taking ?..)))
              (nth k-formulaic-payload-field ?msg))
        (case (or (matches ?msg (formulaic busy-refusal)) (matches ?msg (formulaic in-talk-refusal))
                  (matches ?msg (formulaic busy-offer-refusal)))
              (nth k-formulaic-phrase-field ?msg))
        (else @nothing)))

; (named-business ?msg) - the act the busy line ?msg names, or @nothing.
(define-func named-business (?msg)
  (bind (busy-reason ?msg) ?business)
  (flip (is-content-relation ?business) ?business @nothing))

; (business-runs ?business ?named-by) - the business of @self's own that the act content relation ?business, named
; by his line ?named-by, names is not done: the very act it names runs - of its label and parties, begun
; when it says - or, named before it began, none of its label and parties has concluded since he named it
; and one runs or is proposed (an act waiting on its preparation is proposed); a hail or a line he named
; runs on as the talk it opened, while he talks with the man he went to. Once he has done what he named, the
; same act wanted again is new business ("I must go home" is done when he is home). An intent is a goal,
; never business: only an act runs.
(define-func business-runs (?business ?named-by)
  (bind ?business.label ?label)
  (bind (act-field ?business.target) ?target)
  (bind (act-field ?business.auxiliary) ?aux)
  (bind (substantial (start-time ?business)) ?begun)
  (or (and (eq ?label hail) (in-same-talk @self ?target))
      (and (eq ?label SAY) (is-object ?aux) (in-same-talk @self ?aux))
      (and ?begun
           (substantial (any {@self ?label ? ? /pres} (where (and (act-alike @o ?target ?aux)
                                          (eq (start-time @o) (start-time ?business)))))))
      (and (not ?begun)
           (unsubstantial (any {@self ?label ? ? /past} (where (and (act-alike @o ?target ?aux) (not (interrupted @o))
                                     (happened-since @o ?named-by)))))
           (or (substantial (any {@self ?label ? ? /pres} (where (act-alike @o ?target ?aux))))
               (proposed {@self ?label ?target ?})))))

; (act-alike ?act ?target ?aux) - the act ?act is done to ?target with ?aux, each filled alike (same-party).
(define-func act-alike (?act ?target ?aux)
  (and (same-party (act-field ?act.target) ?target) (same-party (act-field ?act.auxiliary) ?aux)))

; (same-object ?a ?b) - ?a and ?b are one object, or neither is an object.
(define-func same-object (?a ?b)
  (if (and (is-object ?a) (is-object ?b))
      (then (eq ?a ?b))
      (else (eq (is-object ?a) (is-object ?b)))))

; (act-field ?field) - what fills a field of an act: ?field, or @nothing for one the act leaves empty
; ({@self go-drink} has no target).
(define-func act-field (?field)
  (flip (substantial ?field) ?field @nothing))

; (same-party ?a ?b) - ?a and ?b fill an act's place alike: one object, or one kind or none, never an
; object and a kind.
(define-func same-party (?a ?b)
  (if (eq (is-object ?a) (is-object ?b))
      (then (eq ?a ?b))
      (else @false)))

; (owed-for-what-runs ?owed) - the hail @self owes by ?owed answers a busy line whose business still runs.
(define-func owed-for-what-runs (?owed)
  (bind (caused-by ?owed {@self SAY ? ? /ever}) ?line)
  (and (is-belief ?line) (business-runs (named-business ?line.target) ?line)))

; (holds-busy ?man) - @self holds ?man busy ({?man busy ?line}) and does not see him free (seen-free).
; Seeing the act ?man named come to an end frees nobody: he may be on to the next.
(define-func holds-busy (?man)
  (bind (any /most-substantial {?man busy ?}) ?busy)
  (and (is-belief ?busy) (not (seen-free ?man ?busy))))

; (seen-free ?man ?busy) - @self sees ?man free of what he said kept him busy by ?busy: away from where
; he said it, dwelling since, or at nothing at all - no act of his under way or ended within
; k-seen-idle-seconds, looked at again that often. A man idle where he was busy, or at a dwell he was at
; when he said it, is still about it: the barman standing behind his bar.
(define-func /recheck k-seen-idle-seconds seen-free (?man ?busy)
  (bind (any /most-substantial {?man DWELL ? ? /pres}) ?dwell)
  (bind (time seconds) ?now)
  (bind (- ?now (seconds k-seen-idle-seconds s)) ?since)
  (and (visible ?man)
       (neq (spatial ?man space) (place-of ?busy.target))
       (or (and (is-belief ?dwell) (< (elapsed /seconds ?dwell) (elapsed /seconds ?busy)))
           (unsubstantial (any {?man ? ? ? /act /(during ?since ?now)})))))

; (owe-hail-back ?SAY ?audience) - @self has said the busy line ?SAY naming his business to ?audience,
; a man or a talk: he owes a hail of his own, for the business it names, to the man whose hail he turned
; down, and to each man of the talk he leaves whose line to him still waits on its reply (left-owed) - but
; one he is averse to, whom it rebuffed, one whose hail said what he wanted with its opening
; (errand-told), and one whose hail came back to him, owing him (returns-call). Leaving a talk owes
; nothing more: whatever else its men had to say, they had the talk to say it in.
(define-func owe-hail-back (?SAY ?audience)
  (bind (flip (is-a ?audience talk) (talk-participants ?audience) [?audience]) ?owed)
  (for-each ?man ?owed
    (if (and (neq ?man @self) (not (averse-to ?man)) (left-owed ?audience ?man)
             (not (errand-told ?SAY ?man)) (not (returns-call ?SAY ?man))
             (not (business-with ?SAY ?man)))
        (then
          (end-belief {@self obligation {@self hail ?man} ?man})
          (begin-belief {@self obligation {@self hail ?man} ?man /(caused-by ?SAY)})))))

; (business-with ?SAY ?man) - the business the busy line ?SAY names is done to ?man.
(define-func business-with (?SAY ?man)
  (bind (named-business ?SAY.target) ?bw-business)
  (bind @false ?bw-with)
  (if (is-content-relation ?bw-business)
      (then (bind (or (same-object (act-field ?bw-business.target) ?man)
                      (same-object (act-field ?bw-business.auxiliary) ?man))
                  ?bw-with)))
  ?bw-with)

; (left-owed ?audience ?man) - ?man, told by @self's busy line to ?audience that he is busy, is owed a
; hail back: ?audience is ?man himself, whose hail it turned down, or a talk in which a line ?man said
; to him still waits on its reply.
(define-func left-owed (?audience ?man)
  (or (not (is-a ?audience talk))
      (reply-owed-in ?audience ?man)))

; (reply-owed-in ?talk ?man) - the record of a line ?man said to @self in ?talk says he owes it a reply.
(define-func reply-owed-in (?talk ?man)
  (bind @false ?owed)
  (for-each ?line (bb-public-read-keys ?talk bbk-line /(reply owed))
    (if (and (eq ?line.subject ?man) (eq ?line.auxiliary @self))
        (then (bind @true ?owed) (break))))
  ?owed)

; (errand-told ?SAY ?man) - what ?man wanted of @self was said before the busy line ?SAY turned it
; down: ?SAY refuses a thing ?man offered him, or the talk it was said in was opened by ?man's hail of
; @self stating its purpose - news said as the opening, or a give - so no hail back is owed for it.
(define-func errand-told (?SAY ?man)
  (bind (said-in ?SAY) ?talk)
  (bind (matches ?SAY.target (formulaic offer-refusal ?..)) ?told)
  (if (and (not ?told) (substantial ?talk))
      (then
        (for-each ?line (bb-public-read-keys ?talk bbk-line)
          (if (and (eq ?line.subject ?man) (eq ?line.auxiliary @self)
                   (matches ?line.target (formulaic opening-phrase ?..))
                   (or (not (empty (said-content-relations ?line.target)))
                       (matches ?line.target (formulaic give-opening ?..))))
              (then (bind @true ?told) (break))))))
  ?told)

; (returns-call ?SAY ?man) - the hail the busy line ?SAY turns down was ?man coming back to @self: the
; busy hold @self had of him, for a line of his naming his business, ended with that hail's opening. What
; ?man came for is what @self wanted of him, his own errand, so turning him down owes him nothing.
(define-func returns-call (?SAY ?man)
  (bind (replied-line ?SAY) ?opening)
  (bind (any /most-substantial {?man busy ? /past /most-recent}) ?busy)
  (if (and (is-belief ?opening) (is-belief ?busy))
      (then (bind ?busy.target ?line)
            (and (is-belief ?line) (is-content-relation (named-business ?line.target))
                 (>= (end-time ?busy) (start-time ?opening))))
      (else @false)))

; (turns-down-hail-of-mine ?msg) - the line ?msg turns down a hail of @self's: a refusal or a rebuff
; said in reply to his opening.
(define-func turns-down-hail-of-mine (?msg)
  (bind (replied-to ?msg) ?opening)
  (and (is-belief ?opening) (eq ?opening.subject @self)
       (matches ?opening.target (formulaic opening-phrase ?..))
       (or (matches ?msg (formulaic opening-refusal ?..)) (matches ?msg (formulaic rebuff ?..)))))

; (new-talk) - a new talk, a shared object, for @self to join. Taking up a hail
; makes one when neither man is in a talk.
(define-func new-talk ()
  (share-object (o /invent talk)): ?talk
  ?talk)

; (talk-participants ?talk) - every participant on ?talk's board.
(define-func talk-participants (?talk)
  (bb-public-members ?talk bbk-roster))

; (other-participant-in ?talk) - a participant besides @self is in ?talk.
(define-func other-participant-in (?talk)
  (bind @false ?still)
  (for-each ?participant (talk-participants ?talk)
    (if (neq ?participant @self)
        (then (bind @true ?still) (break))))
  ?still)

; (talk-crowded ?talk) - ?talk holds k-talk-crowded-size participants or more.
(define-func talk-crowded (?talk)
  (>= (count (talk-participants ?talk)) k-talk-crowded-size))

; (talk-full ?talk) - ?talk seats no one more k-talk-size-max.
(define-func talk-full (?talk)
  (>= (count (talk-participants ?talk)) k-talk-size-max))

; (seat-for ?talk ?participant) - ?talk has a seat for ?participant: he is on its board already, a hail having
; put him there, or it seats one more.
(define-func seat-for (?talk ?participant)
  (or (in-talk ?participant ?talk) (not (talk-full ?talk))))

; (room-with ?partner) - @self is in no talk, or in one with a seat for ?partner.
(define-func room-with (?partner)
  (bind (what-talk @self) ?talk)
  (or (unsubstantial ?talk) (seat-for ?talk ?partner)))

; (hail-answerable ?partner) - a hail of @self's could be answered by ?partner: he is not in a talk
; with him already, ?partner is awake to hear it, and his talk, if he is in one, has a seat for @self.
(define-func hail-answerable (?partner)
  (bind (what-talk ?partner) ?theirs)
  (and (not (in-same-talk @self ?partner))
       (unsubstantial (any <dead ?partner>))
       (unsubstantial (any <asleep ?partner>))
       (unsubstantial (any <unconscious ?partner>))
       (or (unsubstantial ?theirs) (seat-for ?theirs @self))))

; (small-child ?man) - ?man is younger than small-child-years, as @self knows his age, or an infant as he
; sees him (age-band, seen by anyone).
(define-func small-child (?man)
  (bind (any /most-substantial {?man age ?}) ?age)
  (or (and (is-belief ?age) (< ?age.target k-small-child-years))
      (substantial (any <an-infant ?man>))))

; (parted-ago ?partner) - the seconds since @self last parted from ?partner: since the last talk the two
; were in together stopped holding them both, or since his last hail of him failed, turned down or never
; answered; @nothing when they never parted.
(define-func parted-ago (?partner)
  (bind @nothing ?ago)
  (bind (any /most-substantial {@self hail ?partner /fail /past /most-recent}) ?hail)
  (if (is-belief ?hail) (then (bind (elapsed /seconds /float ?hail) ?ago)))
  (bind (any /most-substantial {? participant ?partner /past /most-recent}) ?his)
  (if (is-belief ?his)
      (then
        (bind ?his.subject ?talk)
        (bind (any /most-substantial <last-talk ?talk @self>:@o) ?mine)
        (if (is-belief ?mine)
            (then
              (bind (elapsed /seconds /float ?his) ?left)
              (if (unsubstantial (any {?talk participant @self}))
                  (then (bind (max ?left (elapsed /seconds /float ?mine)) ?left)))
              (bind (flip (unsubstantial ?ago) ?left (min ?ago ?left)) ?ago)))))
  ?ago)

; (new-reason-to-hail ?intent ?partner) - @self has a reason to hail ?partner that their last parting did
; not leave unanswered: ?intent, the line he means to say to him, came after it or in its second, or they
; never parted.
(define-func new-reason-to-hail (?intent ?partner)
  (bind (parted-ago ?partner) ?ago)
  (or (unsubstantial ?ago) (<= (elapsed /seconds /float ?intent) ?ago)))

; (open-to-hail ?partner) - @self could hail ?partner once no other hail stands on either man: the hail
; could be answered, he is in no talk or in one not crowded, neither is a small child, and @self does
; not hold him busy (holds-busy) - unless his hail obliges him, which no business declines.
(define-func open-to-hail (?partner)
  (bind (what-talk ?partner) ?theirs)
  (and (hail-answerable ?partner)
       (or (unsubstantial ?theirs) (not (talk-crowded ?theirs)))
       (not (small-child @self))
       (not (small-child ?partner))
       (or (hail-obliges ?partner) (not (holds-busy ?partner)))))

; (hail-obliges ?partner) - a hail of @self's obliges ?partner to take it up (obligation-hail, as
; ?partner holds it): @self is an officer of the law, or one ?partner answers to.
(define-func hail-obliges (?partner)
  (or (matches @self <a-lawman>) (matches @self <what-authority-over ?partner>)))

; (free-to-hail ?partner) - @self could hail ?partner now: he is open to hailing him and says no line of
; his own. The gate, inside a (poll ..), of every rule that proposes the hail. Whether another hail holds
; either man is the hail's own (sync ..): a hail proposed while one does starts nothing until it is over.
(define-func free-to-hail (?partner)
  (and (not (speaking)) (open-to-hail ?partner)))

; (clear-participant ?talk) - @self is a participant of ?talk no more: he comes off its board, the lines said to him there are owed and wait for nothing more, what the talk was with
; each man in it is felt (feel-talk, funcs/friendship.mc), and his part in it and his knowing where it
; is held end. The last to go lets it go (let-go-talk).
(define-func clear-participant (?talk)
  (if (substantial ?talk)
      (then
        (if (not (speaking))
            (then (turn-release ?talk)))
        (settle-lines-to-me ?talk)
        (feel-talk ?talk (any /most-substantial {?talk participant @self}))
        (bb-public-clear-rec ?talk bbk-roster @self)
        (end-belief {?talk participant @self})
        (end-belief {?talk venue ?})
        (let-go-talk ?talk))))

; A TALK ENDS AFTER A LULL: once nothing has been said in it for k-talk-lull-minutes, the first of
; its men to think takes his leave of it (talked-out, drivers/take-leave-driver.mc), and his goodbye
; wakes the rest. A man asleep judges nothing: a talk of sleepers stays open until one wakes.

; (what-reply ?speaker ?said) - the line ?speaker said in reply to the line ?said: the one in the log of
; the talk ?said was said in whose message replies to it, or @nothing.
(define-func what-reply (?speaker ?said)
  (bind @nothing ?reply)
  (bind (said-in ?said) ?talk)
  (if (substantial ?talk)
      (then
        (for-each ?line (bb-public-read-keys ?talk bbk-line)
          (if (and (eq ?line.subject ?speaker) (eq (replied-line ?line) ?said))
              (then (bind ?line ?reply) (break))))))
  ?reply)

; (replied ?speaker ?said) - ?speaker has replied to the line ?said.
(define-func replied (?speaker ?said)
  (is-belief (what-reply ?speaker ?said)))

; (question-answered ?speaker ?asked) - ?speaker has answered the question ?asked: his reply to it, by its rider, is
; a statement - the fact, or "I don't know". A reply that is a question asks back, and leaves it open.
(define-func question-answered (?speaker ?asked)
  (bind (what-reply ?speaker ?asked) ?reply)
  (and (is-belief ?reply) (not (matches ?reply.target (qs ?..)))))

; (meant-among ?token) - the men the talk @self is in last named side by side whom ?token, he or she, could
; mean: those of them he does not hold to be of the other sex, in the order it named them; [] when it last named one man or
; none.
(define-func meant-among (?token)
  (bind (what-talk @self) ?ma-talk)
  (bind (flip (substantial ?ma-talk) (bb-read ?ma-talk bbk-centre) @nothing) ?ma-centre)
  (bind (cond (case (eq ?token @he) male) (case (eq ?token @she) female) (else @nothing)) ?ma-sex)
  (bind [] ?ma-among)
  (if (is-list ?ma-centre)
      (then
        (for-each ?man ?ma-centre
          (bind (any /most-substantial {?man gender ?}) ?ma-held)
          (if (or (unsubstantial ?ma-sex) (not (is-belief ?ma-held)) (eq ?ma-held.target ?ma-sex))
              (then (bind (concat ?ma-among [?man]) ?ma-among))))))
  ?ma-among)

; (what-inquiry ?who ?fact) - the question @self asks ?who about what he wonders, ?fact: what ?who meant by a
; he or she the men the talk last named side by side leave open is asked as which of them, the last named
; first, "The man? Or Walter?"; a fact content relation is searched, (any ?fact) - an episode with an @unknown start asks when it began (when-began);
; the rest of a reported man's name, {G name >[n Tom]}, asks for the name
; alone, "Tom who?"; a reported man is asked after himself: which one he is, (which ?fact @self), of
; a name men @self holds could be, and who he is, (who-is ?fact @self) - said by his name - of one
; none could be.
(define-func what-inquiry (?who ?fact)
  (bind (flip (and (is-content-relation ?fact) (eq ?fact.label means)) (meant-among ?fact.target) []) ?wi-among)
  (bind (count ?wi-among) ?wi-count)
  (bind @nothing ?wi-last)
  (bind @nothing ?wi-before)
  (for-each ?man ?wi-among
    (bind ?wi-last ?wi-before)
    (bind ?man ?wi-last))
  (cond (case (> ?wi-count 1) (qs /utterable (which-meant ?fact ?wi-last ?wi-before)))
        (case (and (is-object ?fact) (substantial (held-name ?fact)) (= (held-namesakes ?fact) 0))
              (qs /utterable (who-is ?fact @self)))
        (case (is-object ?fact) (qs /utterable (which ?fact @self)))
        (case (and (is-content-relation ?fact) (unknown (start-time ?fact)))
              (bind (episode-asked ?fact) ?episode)
              (qs /utterable (when-began (every ?episode) @i @false)))
        (case (is-object (named-whom ?fact)) (qs /utterable (any /most-substantial ?fact).target))
        (else (qs /utterable (any /most-substantial ?fact)))))

; (episode-asked ?fact) - the episode the fact content relation ?fact tells, as a when-question asks it: past, at its
; place, at no time.
(define-func episode-asked (?fact)
  (bind ?fact.label ?label)
  (bind (flip (is-object (place-of ?fact)) (place-of ?fact) @nothing) ?place)
  {?fact.subject /past ?label ?fact.target /(at ?place)})

; (asked-in ?question) - what the question func ?question asks after: the content relation of the description its
; search takes, what the search it is asked of asks after (when-began's (every {..})), else
; its first argument, the man it names.
(define-func asked-in (?question)
  (bind (nth 1 ?question) ?asked)
  (bind (as-content-relation ?question) ?searched)
  (cond (case (is-list ?asked) (head ?asked))
        (case (and (not (is-content-relation ?asked)) (not (is-object ?asked)) (not (is-kind ?asked)) (is-content-relation ?searched))
              ?searched)
        (else ?asked)))

; (asked-of ?qs) - what the question ?qs (what-inquiry) asks after (asked-in).
(define-func asked-of (?qs)
  (asked-in (nth k-msg-first-content-field ?qs)))

; (inquiry-in-context ?who ?qs) - the question ?qs as @self puts it to ?who now: about a man ?who reported
; to @self in an earlier talk, it carries the context that tells him which one @self means - the line he
; said it in, "You told me Tom is ailing. Tom who?", or the document he wrote it in, "In your letter you
; wrote that Tom is ailing. Tom who?". A line said in the talk they are in now needs no quoting: the talk
; itself says which one.
(define-func inquiry-in-context (?who ?qs)
  (bind (naming-line ?who (asked-of ?qs)) ?line)
  (cond (case (and (is-belief ?line) (not (said-in-our-talk ?line ?who)))
              (set-msg-rider ?qs /(context quote ?who ?line.target)))
        (case (is-object ?line) (set-msg-rider ?qs /(context doc ?line)))
        (else ?qs)))

; (named-whom ?fact) - the one whose name the fact content relation ?fact is about, {G name ..}, or @nothing.
(define-func named-whom (?fact)
  (bind @nothing ?whom)
  (if (and (is-content-relation ?fact) (eq ?fact.label name))
      (then (bind ?fact.subject ?whom)))
  ?whom)

; (whom-asked ?asked) - the man a question or a wondering ?asked tells apart: the one asked after
; himself, (which ..), or the one whose name it asks the rest of; @nothing for any other.
(define-func whom-asked (?asked)
  (cond (case (is-object ?asked) ?asked)
        (else (named-whom ?asked))))

; (said-in-our-talk ?line ?who) - the line ?line @self heard was said in the talk he and ?who are in
; now.
(define-func said-in-our-talk (?line ?who)
  (bind (shared-talk ?who) ?talk)
  (and (substantial ?talk) (eq (said-in ?line) ?talk)))

; (askable ?who ?fact) - @self may ask ?who for the fact content relation ?fact, or which man ?fact is: he could
; know it - @self takes him to know it, or to be able to tell of it - @self does not take him not to
; know it - of a man, anything but his name - and he has not refused to tell @self it.
(define-func askable (?who ?fact)
  (and (could-know ?who ?fact)
       (not (and (is-content-relation ?fact) (knows /not ?who (as-content-relation ?fact))))
       (not (and (is-object ?fact) (knows /not ?who {?fact !name ?})))
       (none {?who withhold ?fact @self})))

; (knows-of ?who ?fact) - @self takes ?who to know of the fact content relation ?fact (knows): who told him of it may
; tell him more of it ("when was that?").
(define-func knows-of (?who ?fact)
  (bind (cond (case (is-content-relation ?fact) (knows ?who ?fact)) (else @unknown)) ?known)
  (and (neq ?known @unknown) (neq ?known @false)))

; (could-ask ?who ?fact) - @self could ask ?who for ?fact now: a man he has met, wherever he is - one
; known only by report or imagined can be sought out by nobody - whom he is talking with, or may hail and
; has not hailed in vain today, and askable for it.
(define-func could-ask (?who ?fact)
  (and (neq ?who @self)
       (perceived ?who)
       (or (in-same-talk @self ?who) (and (open-to-hail ?who) (not (hailed-in-vain ?who))))
       (askable ?who ?fact)))

; How long a man a hail of @self's failed with goes unhailed for a question.
(define-const k-hailed-in-vain-days 1)

; (hailed-in-vain ?who) - a hail of @self's of ?who failed within k-hailed-in-vain-days: he rebuffed it,
; or turned it down.
(define-func hailed-in-vain (?who)
  (substantial (any {@self hail ?who /fail /ever}
                    (where (< (elapsed /days @o) k-hailed-in-vain-days)))))

; WHAT @self TAKES OTHERS TO KNOW is held as who-knows entries, one of each fact - a content relation with its
; interval and its place - and each person, with the line it rests on: (knows ?who ?fact) answers as
; (prob ..) does for any time that may overlap ?fact's, (knows /not ..) whether he is taken NOT to know
; it, (knows .. /why) the line. A line marks every fact it carries, for its speaker and for everyone
; who heard it.

; (set-fact-told ?fact ?hearer ?SAY) - ?hearer, a person other than @self, knows ?fact by the line ?SAY.
(define-func set-fact-told (?fact ?hearer ?SAY)
  (if (and (is-object ?hearer) (is-a ?hearer human) (neq ?hearer @self))
      (then (set-knows ?hearer ?fact ?SAY))))

; (in-earshot-here) - everyone @self holds to be in his space who is within earshot of him.
(define-func in-earshot-here ()
  (bind [] ?heard)
  (for-each ?person (spatial (spatial @self space) contents human)
    (if (in-earshot ?person speech)
        (then (bind (concat ?heard ?person) ?heard))))
  ?heard)

; (reached-by ?audience) - everyone a line @self said to ?audience reached: the man it was said to, the
; participants of the talk it was said to, and for a line said to nobody everyone @self holds to be
; within earshot of it.
(define-func reached-by (?audience)
  (cond (case (unsubstantial ?audience) (in-earshot-here))
        (case (is-a ?audience talk) (talk-participants ?audience))
        (else [?audience])))

; (set-fact-heard-by ?fact ?audience ?SAY) - everyone who heard the line ?SAY knows ?fact: everyone it
; reached (reached-by), and every bystander @self holds to be within earshot of it, as he heard it too.
(define-func set-fact-heard-by (?fact ?audience ?SAY)
  (for-each ?person (concat (reached-by ?audience) (in-earshot-here))
    (set-fact-told ?fact ?person ?SAY)))

; (set-lies-heard ?SAY ?audience) - every lie the line ?SAY was said with is one @self told everyone it
; reached (reached-by) but himself.
(define-func set-lies-heard (?SAY ?audience)
  (for-each ?person (reached-by ?audience)
    (if (and (is-object ?person) (is-a ?person human) (neq ?person @self))
        (then (set-lies-said ?SAY ?person)))))

; (set-told ?SAY ?audience) - the line ?SAY @self said to ?audience told everyone it reached every
; fact it says (said-content-relations), a bare answer the fact it fills into the question it answers, a formulaic
; what the message it frames says. A question and an "I don't know" say none.
(define-func set-told (?SAY ?audience)
  (bind ?SAY.target ?msg)
  (if (or (matches ?msg (formulaic ?..)) (and (matches ?msg (msg ?..)) (not (matches ?msg (msg @unknown)))))
      (then
        (for-each ?fact (said-content-relations ?msg)
          (set-fact-heard-by (as-content-relation ?fact) ?audience ?SAY)))))

; (told-all ?msg ?listener) - @self takes ?listener to know every fact the line ?msg says.
(define-func told-all (?msg ?listener)
  (bind @true ?told)
  (for-each ?fact (said-content-relations ?msg)
    (if (not (knows ?listener (as-content-relation ?fact)))
        (then (bind @false ?told) (break))))
  ?told)

; (what-teller ?belief) - the man whose line first told @self ?belief, or @nothing when no line did.
(define-func what-teller (?belief)
  (bind @nothing ?teller)
  (for-each ?source (sources ?belief)
    (if (and (is-belief ?source) (eq ?source.label SAY))
        (then (bind ?source.subject ?teller) (break))))
  ?teller)

; (told-only-by ?tob-episodes ?tob-asker) - there are ?tob-episodes and ?tob-asker told @self every one of them.
(define-func told-only-by (?tob-episodes ?tob-asker)
  (bind (> (count ?tob-episodes) 0) ?tob-all)
  (for-each ?tob-one ?tob-episodes
    (if (not (eq (what-teller ?tob-one) ?tob-asker)) (then (bind @false ?tob-all) (break))))
  ?tob-all)

; (speakable ?belief) - ?belief is a thing @self can say: a belief he holds, not forgotten, and still
; true now. Whatever is picked to be told - news, gossip, an aspect of himself - is speakable.
(define-func speakable (?belief)
  (and (is-belief ?belief) (eq (end-time ?belief) @ongoing)))

; (speech-worthy ?belief ?friend) - @self may tell ?friend the belief ?belief: it is speakable,
; ?friend is no participant of it, and @self does not take him to know it - he neither told it to
; @self, nor was told it by @self, nor heard it said. What of it he will say is the vet's.
(define-func speech-worthy (?belief ?friend)
  (and (speakable ?belief)
       (not (involved-in ?friend ?belief))
       (not (knows ?friend (as-content-relation ?belief)))))

; (worthy-for ?belief ?audience) - @self may tell ?belief to someone in ?audience: the man himself,
; or any other participant of the talk ?audience.
(define-func worthy-for (?belief ?audience)
  (bind @false ?worthy)
  (if (is-a ?audience human)
      (then (bind (speech-worthy ?belief ?audience) ?worthy))
      (else
        (for-each ?part (every {?audience participant ? /pres})
          (bind ?part.target ?participant)
          (if (and (neq ?participant @self) (speech-worthy ?belief ?participant))
              (then (bind @true ?worthy) (break))))))
  ?worthy)

; (news-for ?listener) - @self's news worth telling ?listener (speech-worthy) that he learned since he
; last told him his news (tell-news, tasks/tell-news-task.mc) - any of it when he never did - a bond by
; one of its ends, the piece telling earns most first (by-told-worth): what he has to catch up on with
; him, and what "What is new?" asks; empty when caught up.
(define-func news-for (?listener)
  (bind (news-told-ago ?listener) ?ago)
  (bind [] ?worthy)
  (for-each ?news (every {@self news ?})
    (if (and (news-new-for ?news ?ago ?listener) (not (in-list ?worthy (twin ?news.target))))
        (then (bind (concat ?worthy [?news.target]) ?worthy))))
  (by-told-worth ?worthy ?listener))

; (has-news-for ?listener) - news-for ?listener holds anything: the first piece found answers.
(define-func has-news-for (?listener)
  (bind (news-told-ago ?listener) ?hn-ago)
  (bind (substantial (any {@self news ?} (where (and (news-new-for @o ?hn-ago ?listener) (has-told-worth @o.target ?listener))))) ?hn-has)
  ?hn-has)

; (news-told-ago ?listener) - the seconds since @self last told ?listener his news, @nothing when he
; never did.
(define-func news-told-ago (?listener)
  (bind (any /most-substantial {@self tell-news ?listener ? /succ /ever /most-recent}) ?nt-told)
  (bind @nothing ?nt-ago)
  (if (is-belief ?nt-told) (then (bind (elapsed /seconds /float ?nt-told) ?nt-ago)))
  ?nt-ago)

; (news-new-for ?news ?ago ?listener) - the news belief ?news is worth telling ?listener and was
; learned within ?ago seconds, or ever when ?ago is @nothing.
(define-func news-new-for (?news ?ago ?listener)
  (and (or (unsubstantial ?ago) (<= (elapsed /seconds /float ?news) ?ago))
       (speech-worthy ?news.target ?listener)))

; (news-asked ?msg) - the message ?msg asks a man's news, "What is new?" (news-for).
(define-func news-asked (?msg)
  (matches ?msg (qs (news-for ?..))))

; (news-question) - the question @self asks a man his news with, "What is new?".
(define-func news-question ()
  (qs /utterable (news-for @self)))

; (ask-back ?asked) - what @self says to ask a man his news back when he has told his own: "And you?",
; said as his reply to the man's "What is new?", ?asked.
(define-func ask-back (?asked)
  (as-reply-to (formulaic ask-back-response) ?asked))

; (asks-back ?line) - the line ?line is "And you?" said as the reply to a "What is new?" (ask-back).
(define-func asks-back (?line)
  (bind (replied-line ?line) ?asked)
  (and (matches ?line.target (formulaic ask-back-response)) (is-belief ?asked) (news-asked ?asked.target)))

; (asks-news ?line) - the line ?line asks its hearer his news: "What is new?", or "And you?" asked back.
(define-func asks-news (?line)
  (or (news-asked ?line.target) (asks-back ?line)))

; (news-heard-in-talk ?friend) - @self has heard ?friend's news in the talk he is in now: a hear-news of
; him ended /succ after his part in it began.
(define-func news-heard-in-talk (?friend)
  (bind (what-talk @self) ?talk)
  (bind @false ?heard)
  (if (substantial ?talk)
      (then
        (bind (any /most-substantial {?talk participant @self}) ?part)
        (bind (any /most-substantial {@self hear-news ?friend ? /succ /ever /most-recent}) ?hear)
        (bind (and (is-belief ?part) (is-belief ?hear) (>= (end-time ?hear) (start-time ?part))) ?heard)))
  ?heard)

; (told-me-news ?friend) - in the talk @self shares with ?friend, ?friend has answered a "What is new?" of
; @self's: two friends who asked each other at once have each told the other.
(define-func told-me-news (?friend)
  (bind @false ?tmn-told)
  (bind (shared-talk ?friend) ?tmn-talk)
  (if (substantial ?tmn-talk)
      (then
        (for-each ?tmn-line (bb-public-read-keys ?tmn-talk bbk-line)
          (if (and (eq ?tmn-line.subject @self) (asks-news ?tmn-line)
                   (question-answered ?friend ?tmn-line))
              (then (bind @true ?tmn-told) (break))))))
  ?tmn-told)

; (asked-back-by ?friend ?heard) - the line ?friend asked @self his news back with, in the talk they are in
; now, after @self heard his, ?heard: his "And you?" said as the reply to @self's "What is new?"
; (asks-back), which @self's own news is told in answer to; @fail when he has not asked.
(define-func asked-back-by (?friend ?heard)
  (bind @fail ?asked)
  (bind (shared-talk ?friend) ?talk)
  (if (substantial ?talk)
      (then
        (for-each ?line (bb-public-read-keys ?talk bbk-line)
          (bind (replied-line ?line) ?mine)
          (if (and (eq ?line.subject ?friend) (asks-back ?line) (eq ?mine.subject @self)
                   (>= (start-time ?line) (end-time ?heard)))
              (then (bind ?line ?asked) (break))))))
  ?asked)

; (by-told-worth ?beliefs ?listener) - the beliefs ?beliefs in the order telling them earns @self
; most from ?listener first (told-worth), one that earns nothing included: a costless line is still
; said. Beliefs that earn alike keep their order in ?beliefs.
(define-func by-told-worth (?beliefs ?listener)
  (bind [] ?ranked)
  (for-each ?told ?beliefs
    (bind (concat ?ranked [[?told (told-worth [?told] ?listener)]]) ?ranked))
  (bind [] ?ordered)
  (bind @nothing ?ceiling)
  (for-each ?level ?ranked
    (bind @nothing ?worth)
    (for-each ?ranked-entry ?ranked
      (bind (nth 1 ?ranked-entry) ?entry-worth)
      (if (and (or (unsubstantial ?ceiling) (< ?entry-worth ?ceiling))
               (or (unsubstantial ?worth) (> ?entry-worth ?worth)))
          (then (bind ?entry-worth ?worth))))
    (if (unsubstantial ?worth) (then (break)))
    (for-each ?ranked-entry ?ranked
      (if (eq (nth 1 ?ranked-entry) ?worth)
          (then (bind (concat ?ordered (head ?ranked-entry)) ?ordered))))
    (bind ?worth ?ceiling))
  ?ordered)

; (gossip-worthy-for ?heard ?audience) - @self may pass the gossip ?heard on to someone in ?audience (a
; man, or a talk) who has not been told it: it is about someone @self can name, and not about @self.
(define-func gossip-worthy-for (?heard ?audience)
  (and (is-belief ?heard)
       (not (involved-in @self ?heard))
       (substantial (any {?heard.subject name ?}))
       (worthy-for ?heard ?audience)))

; (gossip-for ?listener) - every piece of gossip @self may pass on to ?listener (gossip-worthy-for),
; a bond by one of its ends, the piece telling earns most first (by-told-worth).
(define-func gossip-for (?listener)
  (bind [] ?worthy)
  (for-each ?gossip (every {@self gossip ?})
    (if (and (gossip-worthy-for ?gossip.target ?listener) (not (in-list ?worthy (twin ?gossip.target))))
        (then (bind (concat ?worthy [?gossip.target]) ?worthy))))
  (by-told-worth ?worthy ?listener))

; (has-gossip-for ?listener) - gossip-for ?listener holds anything: the first piece found answers.
(define-func has-gossip-for (?listener)
  (bind (substantial (any {@self gossip ?} (where (and (gossip-worthy-for @o.target ?listener)
             (has-told-worth @o.target ?listener))))) ?hg-has)
  ?hg-has)

; (has-told-worth ?told ?listener) - telling ?listener the belief ?told is worth something known, as
; by-told-worth ranks only what is.
(define-func has-told-worth (?told ?listener)
  (substantial (told-worth [?told] ?listener)))

; (remarked-in ?talk) - @self has made his smalltalk remark in ?talk: one a talk.
(define-func remarked-in (?talk)
  (bind @false ?remarked)
  (for-each ?smalltalk (every {@self smalltalk ? ?talk /ever})
    (if (substantial (any <made-smalltalk @self ? ?smalltalk>))
        (then (bind @true ?remarked) (break))))
  ?remarked)

; Every line said to a man makes a response from him relevant, and its kind decides which: a
; question an answer, an opening an opening's answer, a flirt a flirt's answer, a remark a remark
; or agreement, tidings tidings of his own or a receipt, a statement what he knew of it and felt
; about it. A response itself asks for none. The
; respond driver (drivers/respond-driver.mc) owes it, the respond task says it, caused by the line.

; (line-kind ?line) - the move @self takes the heard line ?line to make, a msg-class leaf
; (ontology/concepts.mon): its own move (msg-class), but a reply when it is tidings of a list or a
; line he construes (an insult): his answer to that is his reaction (reflexes/construe-speech-reflex.mc).
(define-func line-kind (?line)
  (bind ?line.target ?msg)
  (bind (msg-class ?msg) ?move)
  (cond (case (or (eq ?move question) (eq ?move opener) (eq ?move flirtation) (eq ?move smalltalk)) ?move)
        (case (matches ?msg (msg /tidings ~[?])) reply)
        (case (eq ?move tidings) tidings)
        (case (substantial (msg-construal ?msg)) reply)
        (case (substantial ?move) ?move)
        (else reply)))

; WHAT A MAN MAKES OF A LINE SAID TO HIM IS ON THAT LINE'S OWN RECORD in the log of the talk it was
; said in (bbk-line, boards/talk.mc), written by him as he hears it (note-reply-state, run by the
; hear func) and tended at the head of each of his deliberations (tend-replies, the engine's /tend):
; reply says he owes it one; waits-on says what it waits on - a then, there, he, she or it its talk
; leaves unsaid, or, for a statement he owes a reply, a man he must first ask which one he is,
; identity. He
; wonders what was meant by the first such, which has him ask back (tasks/find-out-task.mc); once
; nothing is left unsaid the line is heard again for what waited in it. He replies to a line owed a
; reply that waits on nothing (drivers/respond-driver.mc), the oldest first. Presented, every owed
; line gets its reply; unpresented only a line owed wherever it is said. Nothing else holds any of
; this: that a reply was given is the reply's own record further down the log.

; (line-wait ?line ?owed) - what the line ?line said to @self waits on: the first then, there, he,
; she or it its talk leaves unsaid; else identity, when he owes it a reply (?owed) and it is a
; statement about a man he must first ask which one he is (awaited-identity) - that man is his own
; notion and no board holds him; else @nothing.
(define-func line-wait (?line ?owed)
  (bind (tolerate (unresolved-in ?line)) ?references)
  (cond (case (and (is-list ?references) (not (empty ?references))) (head ?references))
        (case (and ?owed (eq (line-kind ?line) statement) (is-object (awaited-identity ?line))
                   (not (reacts-before-asking ?line)))
          identity)
        (else @nothing)))

; (reacts-before-asking ?line) - the man the statement ?line leaves @self wondering about is one he knows
; only from what he was told, none he holds goes by his name, and what it tells of him befell one @self
; does know: he takes the news as he hears it - "Thomas Baker killed Walter Pike" - "What?! The devil take
; him!" - and asks who he is after, as a line of his own: "Who's this Thomas Baker?" (Marcus 2026-12-10).
; News of the stranger alone - "Walter Burton is ailing" - waits on who he is.
(define-func reacts-before-asking (?line)
  (bind (awaited-identity ?line) ?man)
  (bind (told-fact ?line) ?fact)
  (bind @false ?known-party)
  (if (and (is-object ?man) (is-belief ?fact))
      (then (for-each ?party [?fact.subject ?fact.target]
              (if (and (is-object ?party) (neq ?party ?man) (not (told-of-only ?party)))
                  (then (bind @true ?known-party))))))
  (and (is-object ?man) (told-of-only ?man) (= (held-namesakes ?man) 0) ?known-party))

; (awaited-identity ?line) - the man the statement ?line told @self about whom he wonders which of
; several he is, and could ask its speaker: "Tom is ailing" waits on "Which Tom?"; @nothing for none.
(define-func awaited-identity (?line)
  (bind (told-fact ?line) ?fact)
  (cond (case (not (is-belief ?fact)) @nothing)
        (case (wondered-who ?fact.subject ?line.subject) ?fact.subject)
        (case (wondered-who ?fact.target ?line.subject) ?fact.target)
        (else @nothing)))

; (wondered-who ?thing ?speaker) - @self wonders which man ?thing is, or the rest of his name, and
; could ask ?speaker.
(define-func wondered-who (?thing ?speaker)
  (bind @false ?wondered)
  (if (is-object ?thing)
      (then
        (for-each ?wonder (every {@self wonder ?})
          (if (eq (whom-asked ?wonder.target) ?thing)
              (then (bind (askable ?speaker ?wonder.target) ?wondered) (break))))))
  ?wondered)

; (rehear-line ?SAY) - the line ?SAY that waited on what its speaker meant is heard again now that
; their talk says it: a question's people are noted, a statement's sentences that waited are adopted,
; and the news they tell surprises him as it would have as he heard it.
(define-func rehear-line (?SAY)
  (bind ?SAY.subject ?speaker)
  (bind (shared-talk ?speaker) ?talk)
  (if (matches ?SAY.target (qs ?..))
      (then (record-heard ?SAY ?talk))
      (else
        (bind (tolerate (adopt-msg /waited /described ?SAY ?talk)) ?out)
        (if (is-list ?out)
            (then (for-each ?fact ?out (absorb-heard-fact ?fact ?SAY)))
            (else (absorb-heard-fact ?out ?SAY)))
        (feel-news ?SAY ?SAY))))

; (settle-heard-line ?talk ?line ?was) - the line ?line of ?talk, said to @self and waiting on ?was,
; is tested again: once its talk leaves no reference unsaid it is heard again for what waited in
; it, and its record says what it waits on now, or nothing.
(define-func settle-heard-line (?talk ?line ?was)
  (bind (eq (bb-public-read-rec ?talk bbk-line ?line /reply) owed) ?owed)
  (bind (line-wait ?line ?owed) ?wait)
  (bind (waits-on-identity ?was) ?was-identity)
  (if (and (substantial ?was) (not ?was-identity)
           (or (unsubstantial ?wait) (waits-on-identity ?wait)))
      (then
        (rehear-line ?line)
        (bind (line-wait ?line ?owed) ?wait)))
  (if (flip (waits-on-identity ?wait) (not ?was-identity) (or ?was-identity (neq ?wait ?was)))
      (then (bb-public-write-rec ?talk bbk-line ?line /(waits-on ?wait)))))

; (waits-on-identity ?wait) - the wait ?wait a line's record holds is on which man the line told
; of, not on a reference its talk leaves unsaid.
(define-func waits-on-identity (?wait)
  (and (substantial ?wait) (matches ?wait identity)))

; (settle-line-to-me ?talk ?line) - the line ?line of ?talk, said to @self, is owed and waits for
; nothing more.
(define-func settle-line-to-me (?talk ?line)
  (if (substantial (bb-public-read-rec ?talk bbk-line ?line /reply))
      (then (bb-public-write-rec ?talk bbk-line ?line /(reply @nothing))))
  (if (substantial (bb-public-read-rec ?talk bbk-line ?line /waits-on))
      (then (bb-public-write-rec ?talk bbk-line ?line /(waits-on @nothing)))))

; (settle-lines-to-me ?talk) - every line of ?talk said to @self is owed and waits for nothing more:
; he is leaving it.
(define-func settle-lines-to-me (?talk)
  (for-each ?line (bb-public-read-keys ?talk bbk-line)
    (if (eq ?line.auxiliary @self)
        (then (settle-line-to-me ?talk ?line)))))

; (meaning-wanted ?talk ?speaker ?reference) - a line ?speaker said to @self in ?talk still waits on
; what he meant by ?reference.
(define-func meaning-wanted (?talk ?speaker ?reference)
  (bind @false ?wanted)
  (if (substantial ?talk)
      (then
        (for-each ?line (bb-public-read-keys ?talk bbk-line /(waits-on ?reference))
          (if (and (eq ?line.subject ?speaker) (eq ?line.auxiliary @self))
              (then (bind @true ?wanted) (break))))))
  ?wanted)

; (tend-replies) - at the head of each deliberation: every line of the talk @self is in that was
; said to him and is owed a reply or waits on something is tested again, oldest first; a line whose speaker has left
; the talk is owed and waits for nothing more; a wonder about what a speaker meant ends once no
; line waits on it; and he wonders about the first reference the oldest waiting line leaves
; unsaid, one speaker's at a time.
(define-func /tend tend-replies ()
  (bind (what-talk @self) ?talk)
  (if (substantial ?talk)
      (then
        (for-each ?line (bb-public-read-keys ?talk bbk-line)
          (if (eq ?line.auxiliary @self)
              (then
                (bind (bb-public-read-rec ?talk bbk-line ?line /waits-on) ?was)
                (bind (eq (bb-public-read-rec ?talk bbk-line ?line /reply) owed) ?owed)
                (cond (case (not (in-talk ?line.subject ?talk)) (settle-line-to-me ?talk ?line))
                      (case (or ?owed (substantial ?was)) (settle-heard-line ?talk ?line ?was))))))))
  (for-each ?wonder (every {@self wonder {? means ? ?}})
    (bind ?wonder.target ?meant)
    (if (not (meaning-wanted ?talk ?meant.subject ?meant.target))
        (then (end-belief ?wonder))))
  (if (substantial ?talk)
      (then
        (for-each ?line (bb-public-read-keys ?talk bbk-line)
          (bind ?line.subject ?speaker)
          (if (eq ?line.auxiliary @self)
              (then
                (bind (bb-public-read-rec ?talk bbk-line ?line /waits-on) ?reference)
                (if (and (substantial ?reference) (not (waits-on-identity ?reference))
                         (none {@self wonder {?speaker means ? ?}}))
                    (then (begin-belief {@self wonder {?speaker means ?reference ?}})))))))))

; (told-fact ?line) - the fact the heard line ?line told @self, as he holds it: of the beliefs its
; claims were adopted as, sourced from the line, the one he came to hold last - its first claim when
; he took them all as he heard it, the one that waited when a claim waited on what its speaker meant
; ("He is ailing" - "Who do you mean by he?" - "John Walker") - or @nothing when he took nothing.
(define-func told-fact (?line)
  (bind @nothing ?fact)
  (for-each ?content (msg-sentences ?line.target)
    (if (is-content-relation ?content)
        (then
          (bind ?content.label ?label)
          (bind @nothing ?told)
          (if (not (is-chain-label ?label)) (then (bind (any /most-substantial <ever-held-from ? ?label ? ?line>:@o) ?told)))
          (if (and (is-belief ?told) (or (unsubstantial ?fact) (learned-before ?fact ?told)))
              (then (bind ?told ?fact))))))
  ?fact)

; (misfortune ?fact) - ?fact is a misfortune: a state whose value declares one (ailing, invalid, dead).
(define-func misfortune (?fact)
  (bind ?fact.target ?value)
  (bind @false ?found)
  (if (is-kind ?value)
      (then
        (for-each ?construal (construals-of ?value)
          (if (eq ?construal misfortune-act)
              (then (bind @true ?found) (break))))))
  ?found)

; (courteous) - @self's manners have him show a sympathy he does not feel.
(define-func courteous ()
  (any /most-substantial {@self politeness ?politeness=0.5})
  (> ?politeness k-courtesy-politeness))

; The surprise at news from which he is shocked: he says it back, "What? Thomas Baker killed Walter?",
; where milder news is only news to him.
(define-const k-shocked-surprise 0.4)

; The feelings a man bursts out with at whom they are about: "Damn him!", "Poor Walter."
(define-table outbursts (fields kind)
  (record anger)
  (record grief)
  (record sympathy)
  (record fear)
  (record joy))

; (statement-reply ?line) - what @self answers a heard statement ?line with: a courtesy, never a
; claim. News that shocks him (k-shocked-surprise) he says back as the question it leaves him with - only
; "What?!" when it is of a man he knows only from what he was told (told-of-only), whom he asks after
; next - with the feeling it stirred anew burst out at whom it is about (outburst-of); else whether he knew
; the fact before the line (already-knew) or it is news to him (did-not-know), with the feeling the
; line stirred anew (new-feeling) - never one he already felt, so a man told who killed the friend he
; found dead is not sorry for him again - or, feeling nothing for a misfortune that is news to him, the
; condolence a courteous man offers. A formulaic, so no hearer takes anything from it. @nothing when
; he took nothing from the line. A value he holds otherwise is corrected (told-otherwise): "No, he's
; dead." A crime of his own he is told he did and did not is denied
; (accused-reply); a statement that presses him on a crime of his, or tells of him what his own memory
; says is false, is answered as a claim (honest-reply); one that calls a thing it points at by a kind
; it is not is answered by naming it right: "That knife is not a sweater." (Marcus, F8.11 (a)).
(define-func statement-reply (?line)
  (bind (told-fact ?line) ?fact)
  (bind (misnamed ?line.target) ?misnamed)
  (bind @nothing ?reply)
  (cond
    (case (is-list ?misnamed)
      (bind (nth 0 ?misnamed) ?thing)
      (bind (nth 1 ?misnamed) ?kind)
      (bind (msg /utterable /reply {?thing /not isa ?kind}) ?reply))
    (case (falsely-accused ?line)
      (bind (accused-reply ?line) ?reply))
    (case (or (pressing-statement ?line) (told-false-of-me ?line))
      (bind (honest-reply ?line) ?reply))
    (case (and (is-belief ?fact) (told-otherwise ?line ?fact))
      (bind (formulaic /reply corrected ?fact) ?reply))
    (case (is-belief ?fact)
      (bind (learned-before ?fact ?line) ?knew)
      (bind (flip ?knew already-knew did-not-know) ?knowing)
      (bind (any /most-substantial {@self emotion surprise ?fact}) ?surprise)
      (bind (new-feeling ?fact ?line) ?emotion)
      (cond
        (case (and (not ?knew) (is-belief ?surprise) (>= (emotion-intensity ?surprise) k-shocked-surprise))
          (bind (outburst-of ?emotion) ?outburst)
          (bind (flip (or (told-of-only ?fact.subject) (told-of-only ?fact.target))
                      (formulaic shocked)
                      (formulaic shocked ?fact))
                ?shock)
          (bind (flip (substantial ?outburst)
                      (msg /utterable /reply (msg ?shock) (msg ?outburst))
                      (msg /utterable /reply ?shock))
                ?reply))
        (case (is-belief ?emotion)
          (bind ?emotion.target ?feeling)
          (bind ?emotion.auxiliary ?whom)
          (bind (formulaic /reply ?knowing ?fact {@self emotion ?feeling ?whom}) ?reply))
        (case (and (not ?knew) (misfortune ?fact) (courteous))
          (bind (formulaic /reply ?knowing ?fact condolence) ?reply))
        (else
          (bind (formulaic /reply ?knowing ?fact) ?reply)))))
  ?reply)

; (told-otherwise ?line ?fact) - the heard line ?line said of what @self holds in ?fact a value other than
; the one he holds, which the line did not move: "Walter Pike is alive" to the man who found him dead.
(define-func told-otherwise (?line ?fact)
  (bind @false ?otherwise)
  (for-each ?said (said-content-relations ?line.target)
    (if (and (is-content-relation ?said) (eq ?said.label ?fact.label) (is-kind ?said.target) (is-kind ?fact.target)
             (neq ?said.target ?fact.target))
        (then (bind @true ?otherwise) (break))))
  ?otherwise)

; (new-feeling ?fact ?line) - the strongest feeling the fact ?fact, told in the heard line ?line, stirred
; in @self that he did not feel before it: surprise aside, none he held before the line, and none of a kind
; he already felt for whom ?fact befell (his distress at a killing of the man whose death distressed
; him is no new feeling). @nothing for none.
(define-func new-feeling (?fact ?line)
  (bind @nothing ?strongest)
  (bind 0.0 ?most)
  (bind ?fact.target ?befallen)
  (for-each ?emotion (every {@self emotion ? ? /(caused-by ?fact)})
    (bind ?emotion.target ?kind)
    (if (and (neq ?kind surprise)
             (not (learned-before ?emotion ?line))
             (not (and (is-object ?befallen)
                       (substantial (any {@self emotion ?kind ?befallen} (where (learned-before @o ?line))))))
             (> (emotion-intensity ?emotion) ?most))
        (then (bind ?emotion ?strongest) (bind (emotion-intensity ?emotion) ?most))))
  ?strongest)

; (outburst-of ?emotion) - the feeling ?emotion burst out at whom it is about (outbursts): "Damn him!";
; @nothing when it is about no one, or is no feeling a man bursts out with.
(define-func outburst-of (?emotion)
  (bind @nothing ?outburst)
  (if (and (is-belief ?emotion) (is-object ?emotion.auxiliary))
      (then (for-each-row outbursts /(kind ?kind)
              (if (eq ?kind ?emotion.target)
                  (then (bind (formulaic outburst ?kind ?emotion.auxiliary) ?outburst) (break))))))
  ?outburst)

; (accused-reply ?line) - @self's answer to the heard statement ?line that tells him he did a crime his
; memory says he did not (falsely-accused): the act denied, and what he did instead - the first he did
; to whom the crime was done - "No! I didn't kill him! I found him."
(define-func accused-reply (?line)
  (bind @nothing ?reply)
  (for-each ?told (told-claims ?line)
    (if (and (unsubstantial ?reply) (eq ?told.subject @self) (has-flag ?told.label reportable-crime))
        (then
          (bind (contradicting ?told @nothing) ?against)
          (if (not (empty ?against))
              (then
                (bind (what-interval ?told) ?when)
                (bind ?told.label ?label)
                (bind ?told.target ?target)
                (bind (start-time ?when) ?start)
                (bind (end-time ?when) ?end)
                (bind {@self ?label ?target /not /(i ?start ?end)} ?denied)
                (bind (head ?against) ?instead)
                (bind (flip (says-so ?instead)
                            (msg /utterable /reply (formulaic accused-denial ?denied ?instead))
                            (msg /utterable /reply (formulaic accused-denial ?denied)))
                      ?reply))))))
  ?reply)

; (pressing-statement ?line) - the statement ?line presses @self on a crime of his (pressed-by,
; funcs/links.mc): it says what ties him or a thing of his to it.
(define-func pressing-statement (?line)
  (bind @false ?pressing)
  (for-each ?crime (crimes-done)
    (if (pressed-by ?line ?crime) (then (bind @true ?pressing) (break))))
  ?pressing)

; (told-false-of-me ?line) - the statement ?line tells @self something of himself his own memory says
; is false (contradicting, funcs/lies.mc): "Joseph Lane knows you were not at the Red Lion" to a man
; who drank there till ten.
(define-func told-false-of-me (?line)
  (bind @false ?false)
  (for-each ?told (told-claims ?line)
    (if (and (is-object ?told.subject) (eq ?told.subject @self) (not (empty (contradicting ?told @nothing))))
        (then (bind @true ?false) (break))))
  ?false)

; (falsely-accused ?line) - the statement ?line tells @self he did a crime his own memory says he did not.
(define-func falsely-accused (?line)
  (bind @false ?accused)
  (for-each ?told (told-claims ?line)
    (if (and (eq ?told.subject @self) (has-flag ?told.label reportable-crime)
             (not (empty (contradicting ?told @nothing))))
        (then (bind @true ?accused) (break))))
  ?accused)

; (honest-reply ?line) - the honest reply to the statement ?line that presses @self (Marcus
; 2026-12-03, F8.4 (a)) or tells of him what he holds false, over the claims he took in from it
; (told-claims, funcs/links.mc): No, when he holds a claim of it false, with what his memory holds
; instead ("No, and I went for a drink."), or, for a claim that he was NOT somewhere, which a bare No would
; seem to grant, where his memory puts him said as a whereabouts ("I was at the Red Lion.", bearing-said);
; what bears out a claim he held before the line when it is
; kept for a crime or completes a link to one for its speaker (link-completed, Marcus 2026-12-03,
; ruling 4 (i)), whatever else the line claims, so the vet weighs what conceding it tells; when he
; held every claim before the line, Yes; when
; every claim he held nothing of before is one he cannot test - not of himself - and took in on the
; speaker's word as likely or better, "I dare say", granting it as likely (ruling 4 (ii)); else he does
; not know, as when he took in nothing. The vet (formulate-utterance, funcs/utterance.mc) weighs it like
; any answer, so the denial, the excuse and the refusal are its rewordings; the confession is
; confess-intender's reply to the same line.
(define-func honest-reply (?line)
  (bind (told-claims ?line) ?claims)
  (bind (not (empty ?claims)) ?known)
  (bind ?known ?granted)
  (bind @false ?denied)
  (bind @nothing ?correction)
  (bind @nothing ?corrected)
  (bind @nothing ?kept)
  (for-each ?told ?claims
    (bind (contradicting ?told @nothing) ?against)
    (bind (held-before ?told ?line) ?held)
    (cond (case (not (empty ?against))
                (bind @true ?denied)
                (for-each ?memory ?against
                  (if (and (unsubstantial ?correction) (says-so ?memory))
                      (then (bind ?memory ?correction) (bind ?told ?corrected)))))
          (case (is-belief ?held)
                (if (or (crime-kept ?held) (substantial (link-completed ?held ?line.subject)))
                    (then (bind (bearing-said ?told ?held) ?kept))))
          (else
            (bind @false ?known)
            (if (not (grantable ?told)) (then (bind @false ?granted))))))
  (bind (cond (case (and ?denied (is-belief ?correction) (not (says-so ?corrected))) (bearing-said ?corrected ?correction))
              (else @nothing))
        ?restated)
  (cond (case (substantial ?restated) (msg /utterable /reply ?restated))
        (case (and ?denied (is-belief ?correction)) (msg /utterable /reply @false ?correction))
        (case ?denied (msg /utterable /reply @false))
        (case (substantial ?kept) (msg /utterable /reply ?kept))
        (case ?known (msg /utterable /reply @true))
        (case ?granted (msg /utterable /reply @likely))
        (else (msg /utterable /reply @unknown))))

; (bearing-said ?told ?held) - what @self says bears out the claim ?told by his belief ?held: for a
; claim of where its subject was or was not, where ?held puts him, as a whereabouts answer says it (so
; the vet can move it, elsewhere-lies); else ?held itself.
(define-func bearing-said (?told ?held)
  (bind (place-of ?held) ?place)
  (bind ?held.subject ?subject)
  (bind (start-time ?held) ?start)
  (bind (end-time ?held) ?end)
  (flip (and (eq ?told.label be) (is-object ?place))
        {?subject be _ _ /(at ?place) /(i ?start ?end)}
        ?held))

; (grantable ?told) - the claim ?told, one @self took in from a line, is one he cannot test - not of
; himself, whose own memory would say - and holds on the speaker's word as likely or better.
(define-func grantable (?told)
  (and (not (and (is-object ?told.subject) (eq ?told.subject @self)))
       (>= (certainty-rank (belief-certainty ?told)) 1)))

; (held-before ?told ?line) - a belief @self held before the line ?line that bears out ?told, a claim
; he took in from it: one saying it (beliefs-saying), a state of it holding at any time its claim
; overlaps ("this knife made the wound" of the knife he stabbed with), or, for a claim of where its
; subject was and nothing more, an act of his there then - for one of where he was not, an act of his
; then at a place apart; @nothing when he held none.
(define-func held-before (?told ?line)
  (bind @nothing ?held)
  (bind ?told.subject ?subject)
  (bind (place-of ?told) ?place)
  (bind (what-interval ?told) ?when)
  (bind (beliefs-saying (as-content-relation ?told)) ?bearing)
  (if (and (not (is-act ?told)) (neq ?told.label be) (says-so ?told))
      (then
        (bind ?told.label ?label)
        (bind (flip (unknown ?told.target) ? ?told.target) ?target)
        (bind (flip (unknown ?told.auxiliary) ? ?told.auxiliary) ?auxiliary)
        (bind (concat ?bearing (every {?subject ?label ?target ?auxiliary /(during ?when) /maybe-during} /(limit k-memories-weighed)))
              ?bearing)))
  (if (and (eq ?told.label be) (is-object ?place))
      (then (cond (case (says-so ?told)
                        (bind (concat ?bearing (every <at ?subject ?place ?when /(limit k-memories-weighed)>:@o))
                              ?bearing))
                  (else
                    (for-each ?then (every <doing ?subject ?when /(limit k-memories-weighed)>)
                      (if (apart-places ?place (place-of ?then)) (then (bind (concat ?bearing ?then) ?bearing))))))))
  (for-each ?belief ?bearing
    (if (and (says-so ?belief) (learned-before ?belief ?line)) (then (bind ?belief ?held) (break))))
  ?held)

; (awaits-answer ?talk ?partner ?move) - the last line of the move ?move (a msg-class leaf) ?partner
; said to @self in ?talk is still unanswered.
(define-func awaits-answer (?talk ?partner ?move)
  (bind @nothing ?last)
  (if (substantial ?talk)
      (then
        (for-each ?line (bb-public-read-keys ?talk bbk-line)
          (if (and (eq ?line.subject ?partner) (eq ?line.auxiliary @self) (eq (msg-class ?line.target) ?move))
              (then (bind ?line ?last))))))
  (and (is-belief ?last) (not (replied @self ?last))))

; (smalltalk-line ?talk) - the SMALLTALK remark @self has for ?talk, or @nothing: the weather he has
; seen, said once a talk - rain, snow, fog or wind that is something before the sky - of the region he
; stands in, which he says as "here".
(define-func smalltalk-line (?talk)
  (bind @nothing ?line)
  (bind @nothing ?remarked)
  (bind (spatial @self region) ?here)
  (if (and (substantial ?here) (not (remarked-in ?talk)))
      (then
        (bind (any /most-substantial {?here rain|snow|fog|wind ?} (where (neq @o.target none))) ?remarked)
        (if (unsubstantial ?remarked)
            (then (bind (any /most-substantial {?here sky ?}) ?remarked)))
        (if (is-belief ?remarked)
            (then (bind (msg /utterable /smalltalk ?remarked) ?line)))))
  ?line)

; (flirted-in ?talk) - @self has made his flirt in ?talk: one a talk.
(define-func flirted-in (?talk)
  (bind @false ?flirted)
  (for-each ?flirt (every {@self flirt ? ?talk /ever})
    (if (substantial (any {@self SAY (formulaic compliment) ? /succ /(caused-by ?flirt)}))
        (then (bind @true ?flirted) (break))))
  ?flirted)

; (reckoning-anchor-of ?episode) - what @self reckons a time he no longer knows exactly from: of the
; episodes he holds, his own or of ?episode's subject, within k-reckoning-lookback-hours of its start on
; either side, the one the engine's reckoning-anchor says places that start most closely. @nothing when
; none places it closer than he remembers it.
(define-func reckoning-anchor-of (?episode)
  (reckoning-anchor ?episode (episodes-around @self ?episode) (episodes-around ?episode.subject ?episode)))

; What ?who was doing within k-reckoning-lookback-hours of ?episode's start, before or after it: his acts
; there, each the top of its chain.
(define-func episodes-around (?who ?episode)
  (top-acts <{?who ? ? ? /(during (interval (- (start-time ?episode) (seconds k-reckoning-lookback-hours h))
                                         (+ (start-time ?episode) (seconds k-reckoning-lookback-hours h))))
             /maybe-during}>:@o))

; (reckoned-time ?episode) - when @self says ?episode began, as an answer to a when-question says it: a time, never
; the episode (Marcus 2026-12-20) - the time he remembers, and, once he no longer knows it exactly, the time he reckons
; from an episode on either side of it (reckoning-anchor-of), the answer saying which side - "it was after the church
; service, so at about noon", "it was just before I went home, so at about half past ten". A start he never saw is not
; known: the answer says so, and the beat of it going on at the time he surely saw it at, "I don't know, but she was
; wearing it at eight". When he holds no such episode, @unknown. It binds no local, so a question's unwinding can
; write it into a line whatever the talk binds.
(define-func reckoned-time (?episode)
  (cond (case (not (is-belief ?episode)) @unknown)
        (else (reckoned-reply ?episode (recalled-when /start ?episode) (reckoning-anchor-of ?episode)
                              (recalled-when /start /seen ?episode)))))

; (reckoned-reply ?episode ?when ?anchor ?seen) - reckoned-time's answer of ?episode, which he remembers began at
; ?when, saw going on at ?seen, and can reckon from ?anchor: each answer carries ?episode for the talk to hold what it
; was about, said by its time alone (time-answer). A message holds its arguments as written, so the reckoned time is
; bound before one is made of it.
(define-func reckoned-reply (?episode ?when ?anchor ?seen)
  (bind (cond (case (is-belief ?anchor) (reckoned-when ?anchor ?episode)) (else @nothing)) ?reckoned)
  (cond (case (and (unknown ?when) (unknown ?seen)) (msg /utterable /reply @unknown))
        (case (unknown ?when) (msg /utterable /reply @unknown (msg ?seen ?episode /(verb-aspect progressive))))
        (case (or (remembered-exactly /start ?episode) (unsubstantial ?anchor))
          (msg /utterable /reply (formulaic time-answer ?when ?episode)))
        (case (<= (end-time ?anchor) (start-time ?episode)) (msg /utterable /reply ?reckoned (following ?anchor) ?episode))
        (else (msg /utterable /reply ?reckoned (preceding ?anchor) ?episode))))

; (answer-as-sure ?line ?qs ?partner) - ?line, the answer to ?partner's question ?qs, as sure as @self
; is of what it says: a line he would swear to rides nothing, any other how sure he is.
(define-func answer-as-sure (?line ?qs ?partner)
  (bind (answer-certainty ?line ?qs ?partner) ?certainty)
  (if (= ?certainty @true)
      (then ?line)
      (else (set-msg-rider ?line /(certainty ?certainty)))))

; (talk-place-off ?talk) - where @self goes to talk with whom he talks to in ?talk (what-focus): @nothing
; while he stands within reach of him (stands talk-distance, where a go-to up to him ends) or between
; k-talk-spot-near-m and k-talk-spot-far-m of him already, talks to nobody
; there, or took up the hail that brought him into it - the man hailed stays put and whoever hailed him
; places himself, so two never walk round each other; the space that man stands in, while @self does not
; see him standing in the space @self stands in, since finding a spot by him is looking over the floor
; around him (go-in-sight); else the free standing spot on that floor between the two of him, the
; nearest @self, and @fail when none is free. A seat beats standing: one in that man's space with a spot
; free between the two (talk-seat-spot) is taken whether he stands in the band already or not, and a man
; sitting (seat-held) keeps his seat.
(define-func talk-place-off (?talk)
  (bind (what-focus ?talk) ?tpo-focus)
  (bind (flip (substantial ?tpo-focus) (distance @self ?tpo-focus) 0.0) ?tpo-gap)
  (cond (case (or (unsubstantial ?tpo-focus)
                  (substantial (seat-held))
                  (substantial (caused-by (any /most-substantial {?talk participant @self}) {@self take-up ? /ever})))
              @nothing)
        (else
          (bind (go-in-sight ?tpo-focus) ?tpo-sees)
          (bind (cond (case ?tpo-sees (talk-seat-spot ?tpo-focus)) (else @nothing)) ?tpo-seat)
          (cond (case (is-spot ?tpo-seat) ?tpo-seat)
                (case (or (stands talk-distance ?tpo-focus)
                          (and (>= ?tpo-gap k-talk-spot-near-m) (<= ?tpo-gap k-talk-spot-far-m)))
                      @nothing)
                (case (not ?tpo-sees) (tolerate (spatial ?tpo-focus space)))
                (else (find-spot @self /(on-floor-of (spatial ?tpo-focus space)) /(at-or-near @self)
                                 /(around ?tpo-focus) /(min-m k-talk-spot-near-m)
                                 /(max-m k-talk-spot-far-m)))))))

; (seat-held) - the seat @self sits or stands on: one in his space his box overlaps; @nothing when none.
(define-func seat-held ()
  (bind @nothing ?held)
  (for-each ?seat (spatial (spatial @self space) contents seat)
    (if (overlaps ?seat @self) (then (bind ?seat ?held) (break))))
  ?held)

; (talk-seat-spot ?focus) - a free spot on a seat in ?focus's space between k-talk-spot-near-m and
; k-talk-spot-far-m of him, box to box; @nothing when no seat there has one.
(define-func talk-seat-spot (?focus)
  (bind @nothing ?seat-spot)
  (for-each ?seat (spatial (spatial ?focus space) contents seat)
    (bind (find-spot @self /(seat-of ?seat) /(at-or-near @self) /(around ?focus)
                     /(min-m k-talk-spot-near-m) /(max-m k-talk-spot-far-m)) ?found)
    (if (is-spot ?found) (then (bind ?found ?seat-spot) (break))))
  ?seat-spot)

; (what-focus ?talk) - whom @self faces in ?talk: the participant he means to say a line to, else the first
; other participant in it.
(define-func what-focus (?talk)
  (bind @nothing ?focus)
  (bind (any /most-substantial <intends-to-say @self ? ?>:@o) ?telling)
  (if (is-belief ?telling)
      (then
        (bind ?telling.target ?act)
        (bind ?act.auxiliary ?audience)
        (if (and (is-object ?audience) (in-talk ?audience ?talk))
            (then (bind ?audience ?focus)))))
  (if (unsubstantial ?focus)
      (then
        (for-each ?participant (talk-participants ?talk)
          (if (neq ?participant @self)
              (then (bind ?participant ?focus) (break))))))
  ?focus)

; (can-hail ?thing) - the player can hail ?thing: a living man within k-hail-reach of him, as
; the world has it - the player holds no beliefs - whom his hail can hold with him (sync-takeable),
; unless ?thing is hailing him himself: a man whose hail of the player runs is answered first, taken
; up or turned down, before the player hails anyone. The man hailed stays where he stands, so the
; player is the one who walks up. The host shows its Talk hint and lets T hail him on it.
(define-func can-hail (?thing)
  (and (is-a ?thing human)
       (neq (attr ?thing condition) dead)
       (< (distance (spatial @self bounds /env) (spatial ?thing bounds /env)) k-hail-reach)
       (or (hailed-by ?thing) (sync-takeable hail @self ?thing))))

; (hail-refusal ?thing) - why (can-hail ?thing) refuses a man within k-hail-reach: the first of its other
; tests to fail; "" when he can be hailed or is out of reach. For the host's aim indicator and log.
(define-func /hail-refusal hail-refusal (?thing)
  (cond (case (not (is-a ?thing human)) "not a man")
        (case (eq (attr ?thing condition) dead) "dead")
        (case (not (< (distance (spatial @self bounds /env) (spatial ?thing bounds /env)) k-hail-reach)) "")
        (case (not (or (hailed-by ?thing) (sync-takeable hail @self ?thing))) "his hail sync is not takeable")
        (else "")))

; (engaged-here ?npc) - the player and ?npc talk together (in-same-talk) and the player is still
; within earshot of his speech: the host opens the dialogue on it.
(define-func engaged-here (?npc)
  (and (in-same-talk @self ?npc)
       (in-earshot ?npc speech)))

; (player-add-participant ?npc) - the player takes his part in the talk a hail between him and ?npc is made in
; once it stands taken up: he has no mind to take it with, so the host asks this of him. Hailed back
; by ?npc while his own hail stands, he takes that hail up, as a man's hail does in its opening
; (tasks/hail-task.mc): two who hail each other have each taken the other up. His own hail is over
; once he holds his part, and its record goes, as a man's does when his hail ends; answered, taken or
; turned down, it holds the two of them no longer - before its opening is said it has no answer yet. A
; talk he is in never falls quiet for the men in it (talked-out): it ends by his goodbye (player-goodbye)
; or his leaving.
(define-func player-add-participant (?npc)
  (if (and (hailing ?npc) (hailed-by ?npc))
      (then (set-hail-state ?npc taken)))
  (bind (hail-state @self ?npc) ?answer)
  (if (or (eq ?answer taken) (eq ?answer turned-down))
      (then (sync-give-back hail @self ?npc)))
  (bind (cond (case (hail-taken @self ?npc) (hail-talk @self ?npc))
              (case (hail-taken ?npc @self) (hail-talk ?npc @self))
              (else @nothing))
        ?talk)
  (if (and (substantial ?talk) (not (in-talk @self ?talk)))
      (then
        (bb-public-write-rec ?talk bbk-roster @self /(standing in))
        (if (hail-taken @self ?npc)
            (then (clear-hail ?npc))))))

; (player-hailer) - the man hailing the player: the one a talk's record of him names (hailer-in),
; unless the player is hailing that man himself - the two have then taken each other up; or
; @nothing. The host offers the player to take him up.
(define-func player-hailer ()
  (bind @nothing ?hailer)
  (for-each ?talk (bb-public-every ? bbk-hail @self)
    (bind (hailer-in ?talk) ?hailer)
    (if (substantial ?hailer)
        (then (break))))
  (flip (and (substantial ?hailer) (not (hailing ?hailer))) ?hailer @nothing))

; (player-take-up-reply ?npc) - the player takes up the hail ?npc made to him, as a man's take-up does
; (add-hailed-participant): his answer is on the talk's record of him. The answer is the line the player says back, the response ?npc's opening asks for
; (hail-response) as the reply to it, or @nothing when no opening stands.
(define-func player-take-up-reply (?npc)
  (bind (hail-line ?npc @self) ?opening)
  (if (is-belief ?opening)
      (then
        (set-hail-state ?npc taken)
        (as-reply-to (hail-response ?opening.target) ?opening))
      (else @nothing)))

; (player-refusal ?npc) - the player turns down the hail ?npc made to him, as a man's turn-down does
; (tasks/turn-down-task.mc): his answer, turned-down, is on the talk's record of him, and ?npc's hail
; fails on it. The answer is the refusal the player says, as the reply to the opening, or @nothing
; when no opening stands.
(define-func player-refusal (?npc)
  (bind (hail-line ?npc @self) ?opening)
  (if (is-belief ?opening)
      (then
        (set-hail-state ?npc turned-down)
        (as-reply-to (formulaic busy-refusal) ?opening))
      (else @nothing)))

; (player-clear-hail ?npc) - the player's hail of ?npc is over: its record goes, the hail it held on
; the two of them is given back, and the talk it was made in is let go when nobody is on it.
(define-func player-clear-hail (?npc)
  (bind (hail-talk @self ?npc) ?talk)
  (clear-hail ?npc)
  (sync-give-back hail @self ?npc)
  (let-go-talk ?talk))

; (player-opening ?npc ?authority) - the player hails ?npc as a man's hail does (tasks/hail-task.mc):
; the hail is made by its opening in ?npc's talk when he is in one, else in a new one (record-line),
; and only ?npc taking it up brings ?npc to hold his part in it. It holds the hail on the two of them
; from then until it is over (sync-take), as a man's hail does, so neither hails nor is hailed by
; another meanwhile; a hail running on either (can-hail) makes it @fail, and no hail. A man already hailing the player has his hail taken by it, his own hold standing for both: two who hail each other have
; each taken the other up. The answer is the line he hails him with, its opening - plainly, or, when
; ?authority names the kind of his job, introducing himself by it.
(define-func player-opening (?npc ?authority)
  (player-clear-hail ?npc)
  (bind (hailed-by ?npc) ?hailed-back)
  (if ?hailed-back
      (then (set-hail-state ?npc taken)))
  (if (or ?hailed-back (sync-take hail @self ?npc))
      (then
        (if (is-kind ?authority)
            (then (formulaic authority-opening ?authority))
            (else (formulaic player-hail-opening))))
      (else @fail)))

; (player-goodbye ?npc ?said) - the player leaves the talk with ?npc, and the answer is the line he takes his
; leave with: ?said, a leave-taking he said, else his plain one. He comes off its board, and his hail of ?npc ends.
(define-func player-goodbye (?npc ?said)
  (player-clear-hail ?npc)
  (bind (what-talk @self) ?talk)
  (if (substantial ?talk)
      (then
        (bb-public-clear-rec ?talk bbk-roster @self)
        (let-go-talk ?talk)))
  (flip (substantial ?said) ?said (formulaic player-leave-taking)))

; (owes-player-line) - @self owes the player, as he holds him, a line he has not yet told him
; (drivers/say-obligation-driver.mc). The host asks it of the man the player talks with, and keeps the player in
; their talk until it is told.
(define-func owes-player-line ()
  (bind (substantial (any <obliged-to-say @self ? ? ? (where (is-player @o.auxiliary))>:@o)) ?opl-owed)
  ?opl-owed)

; The most a talk seats: an NPC's hail to a man in a full one is turned down.
(define-const k-talk-size-max 5)

; The most a talk holds before it is crowded: a man in one with more is not hailed (open-to-hail).
(define-const k-talk-crowded-size 4)

; The utility of taking up a hail he is not bound to, in the want band - whom he is answering is the
; act's own utility (act-utility) - and in the obligation band from a man he answers to and from a law
; officer: both above a Sunday's church (the band default), the officer the higher.
(define-const k-hail-want-value 500.0)

(define-const k-hail-answers-to-value 800.0)

(define-const k-hail-authority-value 900.0)

; The utility of taking up the hail of a man he means to speak to himself, in the need band: as keen as
; a question he has for him; and of one whose terms he means to honour, in the obligation band.
(define-const k-hail-means-value 500.0)

(define-const k-hail-terms-value 500.0)

; What a partner's claims on him and a parting just past cost seeking him out in talk are fractions
; of (pursuit-cost): the want band's default.
(define-const k-pursuit-value 500.0)

; Once parted, pursuing a partner has its full utility again only after this long, from this floor.
(define-const k-partner-refresh-minutes 120.0)

(define-const k-partner-fresh-floor 0.2)

; The value span of one utility band (the engine's k_utility_value_max).
(define-const k-band-value-span 1000.0)

; How much less utility pursuing a man has for each other participant of a talk he is in, so a crowd spreads
; over the free rather than piling into one circle.
(define-const k-partner-busy-weight 0.5)

; How close the player stands to a man, box to box, before he can hail him.
(define-const k-hail-reach 2.0)

; How far a man in a talk stands from whom he talks to, box to box: no nearer than the first, no
; further than the second (tasks/attend-talk-task.mc).
(define-const k-talk-spot-near-m 1.0)

; How far back a man looks for an episode to reckon a time he no longer knows from.
(define-const k-reckoning-lookback-hours 6)

; The politeness above which a man who feels nothing for a misfortune he is told of shows a
; sympathy he does not feel.
(define-const k-courtesy-politeness 0.6)

; (occasion-held-here-today) - an occasion @self knows held today in the building he is in, or
; @nothing.
(define-func occasion-held-here-today ()
  (bind @nothing ?ohh-occasion)
  (for-each ?ohh-venue (every {^occasion venue (spatial @self building)})
    (bind ?ohh-venue.subject ?ohh-each)
    (for-each ?ohh-held (every {?ohh-each held-on ?})
      (if (held-today ?ohh-held.target)
          (then (bind ?ohh-each ?ohh-occasion)))))
  ?ohh-occasion)

(define-func may-answer (?speaker)
  (and (not (hailing ?speaker)) (in-shouting-distance ?speaker) (room-with ?speaker)))

; (hail-own-line ?SAY) - ?SAY says the line a hail, a take-up or a turn-down of @self's wanted said.
(define-func hail-own-line (?SAY)
  (bind (caused-by ?SAY {@self intent ? /ever}) ?intent)
  (cond (case (is-belief ?intent) (hail-own-intent ?intent))
        (else @false)))

; (left-talk-since ?SAY ?audience) - @self or the man ?audience left a talk after ?SAY began.
(define-func left-talk-since (?SAY ?audience)
  (or (any-happened-since (every {? participant @self /past}) ?SAY)
      (and (is-a ?audience human) (any-happened-since (every {? participant ?audience /past}) ?SAY))))
