; ----------------------------------------------------------------------------
; hail ?partner - @self hails ?partner into a talk, never from inside a talk of his own (out-of-talk: he
; leaves it first, his excuse that he goes to hail ?partner, and the hail waits until his part has ended), seeing ?partner from where ?partner would hear him
; (sees-within-earshot: the walk up to him stands in for the hail, and so is part of what the hail is
; part of - a guest walking over to a fellow guest walks within the wedding). It is
; the same hail at both levels of detail (funcs/talk.mc). It is made IN a talk, the one its opening
; goes into (what-talk-has-line): ?partner's when he is in one, where @self waits for its turn like anyone;
; else a new one the opening makes, on whose board neither goes. The opening said
; to its end IS the hail: that talk's record of ?partner says he is hailed, by @self (bbk-hail,
; boards/talk.mc), and the hail keeps that talk. ?partner answers it on
; that record, taken or turned-down, and @self clears it when his hail is over. It happens within
; the activity the two take part in, when they do, else the talk they talk in (hail-within), and
; the talk it opens is started within that activity (note-talk-within, funcs/talk.mc). ?partner
; holds his part in it once he takes the hail up (tasks/take-up-task.mc), @self his once it is taken
; up.
; One man's hail stands on ?partner at a time, and on @self (sync, held from its start to its end): a
; hail that wins its selection asks for both men, one is granted in the step, and a hail proposed while
; another holds either man waits, starting nothing, until that one is over. A hail is one verbal act
; with the answers to one and with a response (exclusive-group verbal-act): no man hails beside
; another hail of his, while he answers one, or while he responds to a line (tasks/respond-task.mc).
; It is PREPARATION - an open talk is what his part in it needs - so only a driver proposes it.
; HOW IT OPENS (opening-transition). Hailed by ?partner before he has begun his own opening, he takes
; ?partner's hail up instead and his own is done: until then he has only made to hail, and his
; proposer letting go ends it. Else he says his opening and waits for the answer, whatever his
; proposer does from then: taken up, or ?partner hailing him back in the one talk they are in - two
; men who hail each other have each taken the other up - and the two talk. Taken up is taken up
; however it ends: a proposer that let go during the opening withdraws it the moment the opening is
; done (done-opening-transition), and its (cease ..) says it was taken up, whatever talk he was in.
; It fails when ?partner turns it down, when he can no longer answer it before it is taken up (asleep,
; or no seat left for the one who would join the other - a talk grown crowded meanwhile does not end it), or when
; no answer comes within the opening's give-up budget, from the instant he set out to hail - a hail
; always gets an answer, unless ?partner is in a crisis nothing pauses. Turned down or never answered,
; it is a parting: @self hails ?partner again only for a line he comes to mean after it
; (new-reason-to-hail, funcs/talk.mc). Over without being taken up, it lets go of a new talk it made
; that nobody is on (let-go-talk).
; ----------------------------------------------------------------------------

; (hail-taken-up ?partner ?hail) - @self's hail of ?partner is taken up: he holds his part in the talk
; it was made in, and the hail is done.
(define-func hail-taken-up (?partner ?hail)
  (if (not (in-talk @self (hail-talk @self ?partner)))
      (then (add-participant (hail-talk @self ?partner) ?hail)))
  (set-outcome ?hail /succ))

; (hail-within ?partner) - the activity @self's hail of ?partner is part of: the occasion or shift the
; two take part in (activity-with), within which the talk it opens is started; else the talk the two talk
; in (talk-with).
(define-func hail-within (?partner)
  (bind (activity-with ?partner) ?within)
  (flip (substantial ?within) ?within (talk-with ?partner)))

(task {@self hail ?partner}:?hail
  (activity (hail-within ?partner))
  (belief-timeout 15 min)
  (construed-act social-act)
  (tar @excl [k human] @object)
  (exclusive-group verbal-act)
  (flags preparatory)
  (preconditions (out-of-talk ?partner) (sees-within-earshot ?partner))
  (running-requirements (hearing-of ?partner))
  (failure-cond (or (hail-turned-down ?partner)
                    (not (hail-stands-for ?partner))))
  (sync hail @self ?partner)
  (init
    (check (is-a ?partner [k human])))
  (cease
    (if (hail-accepted ?partner)
        (then (hail-taken-up ?partner ?hail)))
    (clear-hail ?partner)
    (clear-hail-in (bb-read ?hail bbk-talk))
    (let-go-talk (bb-read ?hail bbk-talk)))
  (opening-transition
    (give-up k-hail-answer-minutes min)
    (sequence
      (stage
        (effects
          (if (and (hailed-by ?partner) (not (hailing ?partner)) (not (saying-opening ?partner)))
              (then
                (if (add-hailed-participant ?partner ?hail)
                    (then
                      (set-hail-state ?partner taken)
                      (set-outcome ?hail /succ))
                    (else (set-outcome ?hail /fail)))))))
      (stage
        (in-transition)
        (when (not (hailing ?partner)))
        (bind (hail-opening ?partner) ?opening)
        (effects (maintain-intent {@self intent {@self SAY ?opening ?partner}})))
      (stage
        (effects
          (bb-write ?hail bbk-talk (hail-talk @self ?partner))
          (note-talk-within (hail-talk @self ?partner) ?partner)))
      (stage
        (when (or (hail-accepted ?partner) (hailed-by ?partner)))
        (effects
          (if (hailed-by ?partner)
              (then (set-hail-state ?partner taken)))
          (if (hail-accepted ?partner)
              (then (hail-taken-up ?partner ?hail))
              (else (done-opening-transition ?hail)))))))
  (try
    (lint-waive cacheable-read-in-when)
    (when (hail-accepted ?partner))
    (effects
      (add-participant (hail-talk @self ?partner) ?hail)
      (set-outcome ?hail /succ))))

; (clear-hail-in ?talk) - @self's hail in ?talk is over: its record goes, whoever the man it is kept
; under is to @self now - his body may have left the object @self hailed it as.
(define-func clear-hail-in (?talk)
  (if (substantial ?talk)
      (then
        (for-each ?hailed (bb-public-members ?talk bbk-hail)
          (if (eq (bb-public-read-rec ?talk bbk-hail ?hailed hailer) @self)
              (then (bb-public-clear-rec ?talk bbk-hail ?hailed)))))))

; (hail-accepted ?partner) - ?partner took up @self's hail of him - by answering it, or by hailing
; @self himself - and holds his part in the talk it is made in.
(define-func hail-accepted (?partner)
  (and (hail-taken @self ?partner) (in-talk ?partner (hail-talk @self ?partner))))

; (hail-stands-for ?partner) - @self's hail of ?partner may still be answered: taken up already, or
; still answerable. A talk of his that grows crowded while the hail stands does not end it.
(define-func hail-stands-for (?partner)
  (or (hail-accepted ?partner) (hail-answerable ?partner)))
