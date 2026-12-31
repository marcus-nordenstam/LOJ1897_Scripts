; talk-invariants - the talk invariants ruled 2026-11-26, each named by its id in every law here and in
; its audit (rules/thinks/audit/audit-*.mc): I1 NO-HAIL-WITHIN-TALK, I2 NO-SAY-OUTSIDE-TALK, I3
; ONLY-HAIL-THEN-TAKE-UP, I4 ONE-TALK-EACH, I5 ONE-VERBAL-ACT, I6 CROSSING-HAILS-JOIN, I7 NO-PING-PONG,
; I8 NO-HAIL-INTO-CROWD, I9 DECLINER-HAILS-BACK, I10 NO-REHAIL-AFTER-LEAVE (audit only: one he parted
; from he hails again only for a line meant since). The audits count a violation the instant it happens,
; in this run and every other; the laws here judge the outcomes the histories leave. Five households
; far apart, each seeded into a state the corpus's own drivers key on:
;   cross   - two housemates, no friends of each other, each wondering what the other wants of life and
;             nothing else: both try to hail in the same instant and end in one talk, both holding their
;             part, neither turned down (I6), and whichever asks second asks the partner she is already
;             talking with (I1).
;   tell    - the woman of a newly founded house, wondering what each of her two friends wants of life:
;             she wants two men at once (I5), and talking with one wants the other outside it (I2). She
;             sets the house's meal hours aloud to the room, a broadcast that needs no talk (I2).
;   decline - a man worn to the bone, who wants to rest, and his friend, who wonders what he wants of
;             life: she hails him, he turns her down to rest and seeks her out once rested (I9). The jump
;             clock's window opens on a rested town, so only the real clock keeps him worn.
;   crowd   - a cook who knows the supper hour and four men who do not: a talk of four forms round her,
;             and the man left out waits for it to thin rather than hail into it (I8).
;   third   - a woman who knows the supper hour, a man who wonders it, and two friends who each wonder
;             what she wants of life: two men want her while she is in a third talk (I4, I5).
; The funcs are written once here and included by talk-invariants-jump.mc and talk-invariants-real.mc.

(include "talk.mc")

; How far each household's home stands from every other: past the presentation bubble's range (96 m,
; t_presentation_bubble::k_present_range_m), so only the crossing pair is presented in the real run.
(define-const k-inv-apart-m 100.0)

; (inv-apart-home) - the residential unit farthest from every man made so far.
(define-func inv-apart-home ()
  (bind ?apart @nothing)
  (bind ?apart-m 0.0)
  (for-each ?house (env-entities residential-building)
    (head (spatial ?house parts residential-unit /env)): ?unit
    (if (substantial ?unit)
        (then
          (bind ?nearest-m 1000000.0)
          (for-each ?made (env-entities human)
            (distance (spatial ?unit bounds /env) (spatial ?made bounds /env)): ?made-m
            (bind ?nearest-m (min ?nearest-m ?made-m)))
          (if (> ?nearest-m ?apart-m) (then (bind ?apart ?unit) (bind ?apart-m ?nearest-m))))))
  (check (> ?apart-m k-inv-apart-m))
  ?apart)

; (inv-fray ?who) - ?who is worn to the bone: his strain is at its full, and he knows himself frayed.
(define-func inv-fray (?who)
  (set-attr ?who strain 1.0)
  (enter-mind ?who)
  (emit-leisure-bands 1.0 (attr @self tedium) (attr @self social-hunger))
  (exit-mind))

(define-func inv-startup ()
  (seed-property)
  (talk-first-home): ?cross-home
  (make-human ?cross-home lower female): ?cross-a
  (setup-cast cross-a ?cross-a)
  (make-human ?cross-home lower female): ?cross-b
  (setup-cast cross-b ?cross-b)

  (inv-apart-home): ?tell-home
  (make-human ?tell-home lower female): ?teller
  (setup-cast teller ?teller)
  (make-human ?tell-home lower male): ?tell-first
  (setup-cast tell-first ?tell-first)
  (make-human ?tell-home lower male): ?tell-second
  (setup-cast tell-second ?tell-second)

  (inv-apart-home): ?decline-home
  (make-human ?decline-home lower male): ?decliner
  (setup-cast decliner ?decliner)
  (make-human ?decline-home lower female): ?declined
  (setup-cast declined ?declined)

  (inv-apart-home): ?crowd-home
  (make-human ?crowd-home lower female): ?crowd-cook
  (setup-cast crowd-cook ?crowd-cook)
  (make-human ?crowd-home lower male): ?crowd-1
  (setup-cast crowd-1 ?crowd-1)
  (make-human ?crowd-home lower male): ?crowd-2
  (setup-cast crowd-2 ?crowd-2)
  (make-human ?crowd-home lower male): ?crowd-3
  (setup-cast crowd-3 ?crowd-3)
  (make-human ?crowd-home lower male): ?crowd-4
  (setup-cast crowd-4 ?crowd-4)

  (inv-apart-home): ?third-home
  (make-human ?third-home lower female): ?third-woman
  (setup-cast third-woman ?third-woman)
  (make-human ?third-home lower male): ?third-asker
  (setup-cast third-asker ?third-asker)
  (make-human ?third-home lower male): ?third-friend-1
  (setup-cast third-friend-1 ?third-friend-1)
  (make-human ?third-home lower male): ?third-friend-2
  (setup-cast third-friend-2 ?third-friend-2)

  (initialize-minds)
  (talk-household ?cross-home)
  (talk-household ?tell-home)
  (talk-household ?decline-home)
  (talk-household ?crowd-home)
  (talk-household ?third-home)
  (talk-found-households ?crowd-home)
  (talk-found-households ?third-home)

  (talk-knows-mealtimes ?cross-a ?cross-home)
  (talk-knows-mealtimes ?cross-b ?cross-home)
  (talk-wonder-life-aim ?cross-a ?cross-b)
  (talk-wonder-life-aim ?cross-b ?cross-a)

  (found-household ?teller)
  (found-household ?tell-first)
  (found-household ?tell-second)
  (talk-befriend ?teller ?tell-first)
  (talk-befriend ?teller ?tell-second)
  (talk-wonder-life-aim ?teller ?tell-first)
  (talk-wonder-life-aim ?teller ?tell-second)

  (talk-knows-mealtimes ?decliner ?decline-home)
  (talk-knows-mealtimes ?declined ?decline-home)
  (talk-befriend ?decliner ?declined)
  (talk-wonder-life-aim ?declined ?decliner)
  (inv-fray ?decliner)

  (talk-knows-mealtimes ?crowd-cook ?crowd-home)

  (talk-knows-mealtimes ?third-woman ?third-home)
  (talk-knows-mealtimes ?third-friend-1 ?third-home)
  (talk-knows-mealtimes ?third-friend-2 ?third-home)
  (talk-befriend ?third-woman ?third-friend-1)
  (talk-befriend ?third-woman ?third-friend-2)
  (talk-wonder-life-aim ?third-friend-1 ?third-woman)
  (talk-wonder-life-aim ?third-friend-2 ?third-woman))

; (inv-trying-since ?who ?other) - how many seconds ago ?who began trying to say something to ?other: his
; find-out of what ?other wants of life, which is what hails ?other (rules/tasks/find-out-task.mc); -1 when
; he never tried.
(define-func inv-trying-since (?who ?other)
  (enter-mind ?who)
  (bind ?since -1.0)
  (for-each ?find-out (every {@self find-out {(debug-to-mind ?other) life-aim ?} /ever})
    (bind ?since (max ?since (seconds-between (time seconds) (start-time ?find-out)))))
  (exit-mind)
  ?since)

; (inv-engaged-since ?who ?other) - how many seconds ago ?who first hailed ?other or took up a hail of
; ?other's; -1 when he never did.
(define-func inv-engaged-since (?who ?other)
  (enter-mind ?who)
  (bind ?his-other (debug-to-mind ?other))
  (bind ?since -1.0)
  (for-each ?hail (every {@self hail ?his-other /ever})
    (bind ?since (max ?since (seconds-between (time seconds) (start-time ?hail)))))
  (for-each ?take-up (every {@self take-up ?his-other /ever})
    (bind ?since (max ?since (seconds-between (time seconds) (start-time ?take-up)))))
  (exit-mind)
  ?since)

; (inv-crossing-tried ?a ?b) - ?a and ?b were each trying to hail the other before either had hailed or
; taken the other up: the crossing was exercised, whatever then brought them into one talk. Read from each
; man's own mind.
(define-func inv-crossing-tried (?a ?b)
  (bind ?a-trying (inv-trying-since ?a ?b))
  (bind ?b-trying (inv-trying-since ?b ?a))
  (bind ?first-engaged (max (inv-engaged-since ?a ?b) (inv-engaged-since ?b ?a)))
  (and (>= ?first-engaged 0.0) (>= ?a-trying ?first-engaged) (>= ?b-trying ?first-engaged)))

; (turned-down ?other) - in a mind: @self turned a hail of ?other's down.
(define-func turned-down (?other)
  (substantial (any {@self turn-down ?other ? /succ /ever})))

; (turned-down-busy ?other) - in a mind: @self turned a hail of ?other's down naming what he had under
; way, which leaves him owing ?other a hail of his own.
(define-func turned-down-busy (?other)
  (bind ?busy @false)
  (for-each ?turn-down (every {@self turn-down ?other ? /succ /ever})
    (if (is-content-relation (named-business ?turn-down.auxiliary))
        (then (bind ?busy @true) (break))))
  ?busy)

; (hailed-back ?other) - in a mind: since @self last turned ?other down he hailed ?other, or took up a
; hail of ?other's, which ended the need.
(define-func hailed-back (?other)
  (bind ?turn-down (any /most-substantial {@self turn-down ?other ? /succ /ever /most-recent}))
  (or (any-happened-since (every {@self hail ?other /ever}) ?turn-down)
      (any-happened-since (every {@self take-up ?other /succ /ever}) ?turn-down)))

; (inv-hailed-back-if-owed ?who ?other) - ?who, if he turned ?other down for something keener, hailed
; ?other back since, or the need ended.
(define-func inv-hailed-back-if-owed (?who ?other)
  (enter-mind ?who)
  (bind ?his-other (debug-to-mind ?other))
  (bind ?settled (or (not (turned-down-busy ?his-other)) (hailed-back ?his-other)))
  (exit-mind)
  ?settled)

; (inv-knows-life-aim ?who ?other) - ?who knows what ?other wants her life to amount to.
(define-func inv-knows-life-aim (?who ?other)
  (enter-mind ?who)
  (bind ?knows (is-life-aim-known (debug-to-mind ?other)))
  (exit-mind)
  ?knows)

; (inv-knows-supper ?who) - ?who knows his house's supper hour.
(define-func inv-knows-supper (?who)
  (enter-mind ?who)
  (bind ?knows (knows-supper-hour))
  (exit-mind)
  ?knows)

; (inv-on-two-boards) - how many men are on more than one talk's board now.
(define-func inv-on-two-boards ()
  (bind ?doubled 0)
  (for-each ?who (env-entities human)
    (if (> (count (bb-public-every ? bbk-roster ?who)) 1)
        (then (bind ?doubled (+ ?doubled 1)))))
  ?doubled)

(define-func inv-validate ()
  (setup-cast cross-a): ?cross-a
  (setup-cast cross-b): ?cross-b
  (setup-cast teller): ?teller
  (setup-cast tell-first): ?tell-first
  (setup-cast tell-second): ?tell-second
  (setup-cast decliner): ?decliner
  (setup-cast declined): ?declined
  (setup-cast crowd-1): ?crowd-1
  (setup-cast crowd-2): ?crowd-2
  (setup-cast crowd-3): ?crowd-3
  (setup-cast crowd-4): ?crowd-4
  (setup-cast third-woman): ?third-woman
  (setup-cast third-asker): ?third-asker
  (setup-cast third-friend-1): ?third-friend-1
  (setup-cast third-friend-2): ?third-friend-2

  ; cross: both hails stood at once, both are in one talk and neither turned the other down; the
  ; second question is asked inside it.
  (enter-mind ?cross-a)
  (bind ?a-other (debug-to-mind ?cross-b))
  (expect (knows-talk-with @self ?a-other) "I6 CROSSING-HAILS-JOIN: cross-a never held her part in one talk with cross-b")
  (expect (not (turned-down ?a-other)) "I6 CROSSING-HAILS-JOIN: cross-a turned cross-b's hail down")
  (expect (is-life-aim-answered ?a-other) "I1 NO-HAIL-WITHIN-TALK: cross-a never had her answer from cross-b")
  (exit-mind)
  (enter-mind ?cross-b)
  (bind ?b-other (debug-to-mind ?cross-a))
  (expect (knows-talk-with @self ?b-other) "I6 CROSSING-HAILS-JOIN: cross-b never held her part in one talk with cross-a")
  (expect (not (turned-down ?b-other)) "I6 CROSSING-HAILS-JOIN: cross-b turned cross-a's hail down")
  (expect (is-life-aim-answered ?b-other) "I1 NO-HAIL-WITHIN-TALK: cross-b never had her answer from cross-a")
  (exit-mind)
  (expect (inv-crossing-tried ?cross-a ?cross-b)
          "I6 CROSSING-HAILS-JOIN: cross-a and cross-b were never both trying to hail each other at once - no crossing was exercised")

  ; tell: both friends asked, one talk at a time, and the meal hours said to the room.
  (expect (and (inv-knows-life-aim ?teller ?tell-first) (inv-knows-life-aim ?teller ?tell-second))
          "I5 ONE-VERBAL-ACT: the teller never learned what both her friends want of life")
  (expect (> (acts ?teller set-mealtimes succ) 0) "I2 NO-SAY-OUTSIDE-TALK: the teller never said her meal hours to the room")
  (expect (or (inv-knows-supper ?tell-first) (inv-knows-supper ?tell-second))
          "I2 NO-SAY-OUTSIDE-TALK: neither of the teller's housemates knows the supper hour she set")

  ; decline: turned down while he rests, he hails her back once rested, unless the need ended.
  (expect (inv-knows-life-aim ?declined ?decliner) "I9 DECLINER-HAILS-BACK: the declined never learned what the decliner wants of life")
  (expect (inv-hailed-back-if-owed ?decliner ?declined)
          "I9 DECLINER-HAILS-BACK: the decliner turned his friend down and never hailed her back")

  ; crowd: every man asked the cook, none into a talk of four.
  (expect (and (inv-knows-supper ?crowd-1) (inv-knows-supper ?crowd-2) (inv-knows-supper ?crowd-3)
               (inv-knows-supper ?crowd-4))
          "I8 NO-HAIL-INTO-CROWD: a man of the crowd does not know the supper hour")

  ; third: three men want her, each in one talk at a time.
  (expect (inv-knows-supper ?third-asker) "I4 ONE-TALK-EACH: third-asker does not know the supper hour")
  (expect (and (inv-knows-life-aim ?third-friend-1 ?third-woman) (inv-knows-life-aim ?third-friend-2 ?third-woman))
          "I4 ONE-TALK-EACH: a friend of the third woman never learned what she wants of life")
  (expect (= (inv-on-two-boards) 0) "I4 ONE-TALK-EACH: a man is on two talks' boards"))

; THE SELF-TEST (talk-invariants-selftest.txt, run by talk-invariants-selftest.ps1): each func below
; implants one forbidden state with board writes and the debug implants, called from the trace REPL's
; eval at the instant the script stops, so the audit that guards it must count it. Nothing here runs in
; the gauntlet itself.

; (inv-ago ?seconds) - the instant ?seconds before now.
(define-func inv-ago (?seconds)
  (- (time seconds) (seconds ?seconds s)))

; (inv-hailing-now ?a ?b) - ?a or ?b has a hail of the other under way: the hailer, else @nothing.
(define-func inv-hailing-now (?a ?b)
  (enter-mind ?a)
  (bind ?a-hails (substantial (any {@self hail (debug-to-mind ?b)})))
  (exit-mind)
  (enter-mind ?b)
  (bind ?b-hails (substantial (any {@self hail (debug-to-mind ?a)})))
  (exit-mind)
  (cond (case ?a-hails ?a) (case ?b-hails ?b) (else @nothing)))

; (inv-what-other ?who ?a ?b) - whichever of ?a and ?b is not ?who.
(define-func inv-what-other (?who ?a ?b)
  (flip (eq ?who ?a) ?b ?a))

; (inv-selftest-i1 ?hailer ?hailed) - I1: ?hailer's hail of ?hailed is under way while the two have held
; their parts in his talk since a minute before it, each by a take-up of the other.
(define-func inv-selftest-i1 (?hailer ?hailed)
  (enter-mind ?hailer)
  (bind ?partner (debug-to-mind ?hailed))
  (check (substantial (any {@self hail ?partner})))
  (bind ?talk (what-talk @self))
  (if (unsubstantial ?talk) (then (bind ?talk (new-talk))))
  (bb-public-write-rec ?talk bbk-roster @self /(standing in))
  (bb-public-write-rec ?talk bbk-roster ?partner /(standing in))
  (setup-implant-act {@self take-up ?partner} (inv-ago 60) /succ)
  (bind ?take-up (any /most-substantial {@self take-up ?partner /succ /ever}))
  (setup-as-of (inv-ago 50)
    (begin-belief {?talk participant @self /(caused-by ?take-up)})
    (begin-belief {?talk participant ?partner}))
  (exit-mind))

; (inv-speaking-in-talk ?who) - ?who says a line, not a hail's own, to a man he talks with, whose part
; in the talk began before the line did.
(define-func inv-speaking-in-talk (?who)
  (enter-mind ?who)
  (bind ?SAY (any /most-substantial {@self SAY ? ?}))
  (bind ?talk (what-talk @self))
  (bind ?speaking (and (is-belief ?SAY) (is-object ?SAY.auxiliary) (is-a ?SAY.auxiliary human)
                       (not (hail-own-line ?SAY)) (in-same-talk @self ?SAY.auxiliary)
                       (< (start-time (any /most-substantial {?talk participant ?SAY.auxiliary})) (start-time ?SAY))))
  (exit-mind)
  ?speaking)

; (inv-selftest-i2 ?speaker) - I2: the man ?speaker is saying a line to had left their talk a second
; before the line began: he is off its board, and his part in it ended then in ?speaker's mind.
(define-func inv-selftest-i2 (?speaker)
  (setup-cast i2-speaker ?speaker)
  (enter-mind ?speaker)
  (bind ?SAY (any /most-substantial {@self SAY ? ?}))
  (check (is-belief ?SAY))
  (bind ?listener ?SAY.auxiliary)
  (bind ?talk (what-talk @self))
  (bind ?his-part (any /most-substantial {?talk participant ?listener}))
  (check (< (start-time ?his-part) (start-time ?SAY)))
  (bb-public-clear-rec ?talk bbk-roster ?listener)
  (setup-as-of (- (start-time ?SAY) (seconds 1 s)) (end-belief ?his-part))
  (exit-mind))

; (inv-selftest-i3 ?who) - I3: ?who holds his part in a talk he entered by no hail or take-up.
(define-func inv-selftest-i3 (?who)
  (enter-mind ?who)
  (new-talk): ?talk
  (bb-public-write-rec ?talk bbk-roster @self /(standing in))
  (exit-mind))

; (inv-selftest-i4 ?who) - I4: ?who is on two talks' boards at once.
(define-func inv-selftest-i4 (?who)
  (enter-mind ?who)
  (new-talk): ?first
  (bb-public-write-rec ?first bbk-roster @self /(standing in))
  (new-talk): ?second
  (bb-public-write-rec ?second bbk-roster @self /(standing in))
  (exit-mind))

; (inv-selftest-i4-undo ?who) - once I4 is counted, ?who comes off the boards of the talks only he is
; on, so the impossible state drives nothing after it: a man joining a talk leaves every other he is on.
(define-func inv-selftest-i4-undo (?who)
  (enter-mind ?who)
  (for-each ?talk (bb-public-every ? bbk-roster @self)
    (if (not (other-participant-in ?talk))
        (then (bb-public-clear-rec ?talk bbk-roster @self))))
  (exit-mind))

; (inv-selftest-i7 ?hailer ?hailed) - I7: within the last half hour ?hailer hailed ?hailed, took up a hail
; of hers and turned another down: three hails between them, so the next he makes is the fourth. One
; implant of each act: a second implant of a hail, a preparatory act, replaces the first.
(define-func inv-selftest-i7 (?hailer ?hailed)
  (enter-mind ?hailer)
  (bind ?partner (debug-to-mind ?hailed))
  (setup-implant-act {@self hail ?partner} (inv-ago 1500) /fail)
  (setup-implant-act {@self take-up ?partner} (inv-ago 1000) /fail)
  (setup-implant-act {@self turn-down ?partner (formulaic busy-refusal)} (inv-ago 600) /succ)
  (exit-mind))

; (inv-selftest-i10 ?hailer ?hailed) - I10: ?hailed took leave of ?hailer, in a talk the two were in,
; five seconds before ?hailer's hail of him began.
(define-func inv-selftest-i10 (?hailer ?hailed)
  (enter-mind ?hailer)
  (bind ?partner (debug-to-mind ?hailed))
  (bind ?hail (any /most-substantial {@self hail ?partner}))
  (check (is-belief ?hail))
  (new-talk): ?talk
  (setup-as-of (- (start-time ?hail) (seconds 60 s))
    (begin-belief {?talk participant @self})
    (begin-belief {?talk participant ?partner}))
  (setup-as-of (- (start-time ?hail) (seconds 5 s))
    (end-belief {?talk participant ?partner}))
  (exit-mind))

; (inv-selftest-i6 ?a ?b) - I6's exercise check: ?a and ?b were each trying to find out about the other
; when ?a hailed ?b.
(define-func inv-selftest-i6 (?a ?b)
  (enter-mind ?a)
  (setup-implant-act {@self find-out {(debug-to-mind ?b) life-aim ?}} (inv-ago 30) /succ)
  (setup-implant-act {@self hail (debug-to-mind ?b)} (inv-ago 20) /succ)
  (exit-mind)
  (enter-mind ?b)
  (setup-implant-act {@self find-out {(debug-to-mind ?a) life-aim ?}} (inv-ago 30) /succ)
  (exit-mind))

; (inv-selftest-i9 ?decliner ?hailer) - I9's law: ?decliner remembers turning ?hailer down for the rest
; he had under way, naming it, and has not hailed him since.
(define-func inv-selftest-i9 (?decliner ?hailer)
  (enter-mind ?decliner)
  (bind ?rest (setup-implant-act {@self rest (spatial @self unit)} (inv-ago 60) /succ))
  (bind ?reason (under-way ?rest))
  (setup-implant-act {@self turn-down (debug-to-mind ?hailer) (formulaic excused-refusal ?reason)} (inv-ago 20) /succ)
  (exit-mind))

; (inv-what-hailer ?hailed) - a man with a hail of ?hailed under way, or @nothing.
(define-func inv-what-hailer (?hailed)
  (bind ?hailer @nothing)
  (for-each ?who (env-entities human)
    (if (neq ?who ?hailed)
        (then
          (enter-mind ?who)
          (bind ?known (debug-to-mind ?hailed))
          (bind ?hails (and (substantial ?known) (substantial (any {@self hail ?known}))))
          (exit-mind)
          (if ?hails (then (bind ?hailer ?who) (break))))))
  ?hailer)

; (inv-selftest-check ?holds ?what) - the self-test's own verdict on a law or a check it implanted for.
(define-func inv-selftest-check (?holds ?what)
  (bind ?verdict (flip ?holds "PROVEN" "FAILED"))
  (debug-print "talk-invariants selftest ?verdict: ?what"))

; (inv-i2-gate-holds) - in the I2 implant's speaker's mind: the line he is saying is one I2's audit counts.
(define-func inv-i2-gate-holds ()
  (enter-mind (setup-cast i2-speaker))
  (bind ?SAY (any /most-substantial {@self SAY ? ?}))
  (bind ?counted (and (is-belief ?SAY) (substantial ?SAY.auxiliary) (not (participant-with ?SAY.auxiliary))
                      (not (hail-own-line ?SAY)) (not (left-talk-since ?SAY ?SAY.auxiliary))))
  (exit-mind)
  ?counted)

; Everything that would take the cast out of the house or busy them elsewhere, the introductions and
; getting acquainted that would open talks beside the ones judged, and the wedding each engagement
; would set planning, are inhibited: what is judged is how the talks are entered and kept.
(define-setup inv
  level "Theatres/demo_tech_level_v2.gr-scene"
  start "1700-01-01"
  presented cross-a
  inhibit errands household-table-driver want-drink-driver get-acquainted-driver honour-betrothal
          decide-wed-for-love borrowing-driver want-work
  make inv-startup)
