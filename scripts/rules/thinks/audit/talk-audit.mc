; ----------------------------------------------------------------------------
; talk-audit - a man pursues one partner at a time in each kind of talk: he gets acquainted
; with one man, flirts with one, catches up with one, and so on, each driver holding its (lock).
; Two of one kind running at once is the thrash the lock exists to prevent: each pursuit hails its
; own partner, every hail takes its leave of the talk he is in, and he is passed from talk to talk
; without finishing any. Each rule admits that state and counts it.
; ----------------------------------------------------------------------------

(audit audit-two-get-acquainted
  (on-begin {@self get-acquainted ?}:?get-acquainted)
  (when (>= (count (every {@self get-acquainted ? /pres})) 2))
  (effects (expect @false "talk: getting acquainted with two at once")))

(audit audit-two-flirts
  (on-begin {@self flirt ? ?}:?flirt)
  (when (>= (count (every {@self flirt ? ? /pres})) 2))
  (effects (expect @false "talk: flirting with two at once")))

(audit audit-two-catch-ups
  (on-begin {@self catch-up ?}:?catch-up)
  (when (>= (count (every {@self catch-up ? /pres})) 2))
  (effects (expect @false "talk: catching up with two at once")))

(audit audit-two-gossip-tellings
  (on-begin {@self tell-gossip ?}:?tell-gossip)
  (when (>= (count (every {@self tell-gossip ? /pres})) 2))
  (effects (expect @false "talk: telling gossip to two at once")))

; Two questions asked in one talk are no thrash: only a find-out in another talk, or in none, counts.
(audit audit-two-find-outs
  (on-begin {@self find-out ?}:?find-out)
  (when (find-out-apart ?find-out))
  (effects (expect @false "talk: finding out two things at once")))

(audit audit-two-inquiries
  (on-begin {@self inquire ? ?}:?inquire)
  (when (>= (count (every {@self inquire ? ? /pres})) 2))
  (effects (expect @false "talk: inquiring of two at once")))

(audit audit-talks-with-one-man-an-hour
  (on-begin {?talk participant @self}:?part)
  (role ?other {?talk participant ?other}
    (when (and (neq ?other @self) (> (talks-with-lately ?other) k-talks-with-one-man-an-hour)))
    (effects
      (debug-print "talk-limit: @self began (talks-with-lately ?other) talks with ?other within the hour")
      (expect @false "talk: more talks begun with one man within an hour than k-talks-with-one-man-an-hour"))))

; A man tells only what he does not take his listener to know (speech-worthy, funcs/talk.mc), so
; tidings he has told a man are never told that man again.
(audit audit-tidings-retold
  (lint-waive say-search)
  (on-begin {@self SAY (msg /tidings ?..):?msg ?audience}:?SAY)
  (when (substantial (any {@self SAY ?msg ?audience /succ /past})))
  (effects
    (debug-print "tidings-retold: @self tells ?audience again ?msg")
    (expect @false "talk: tidings told again to one already told them")))

; A hail is always answered, taken up or turned down (drivers/answer-hail-driver.mc): judged from the
; hailer's side, a hail still standing unanswered half the time a hail waits for its answer, while the
; man hailed could answer it - within shouting distance, in the room, not hailing him back - is a
; hail ignored, and would lapse while he was free to answer it.
(define-const k-hail-ignored-s 60)

(audit audit-unanswered-hail
  (on-begin {@self hail ?partner}:?hail)
  (after-seconds k-hail-ignored-s)
  (when (and (eq (hail-state @self ?partner) hailed)
             (not (hailed-by ?partner))
             (in-shouting-distance ?partner)
             (room-with ?partner)))
  (effects
    (debug-print "unanswered-hail: ?partner has not answered @self's hail")
    (expect @false "talk: a hail he could answer stands unanswered")))

(audit audit-two-smalltalks
  (on-begin {@self smalltalk ? ?}:?smalltalk)
  (when (>= (count (every {@self smalltalk ? ? /pres})) 2))
  (effects (expect @false "talk: making smalltalk with two at once")))

; The most talks a man begins with one other within an hour before it is a thrash.
(define-const k-talks-with-one-man-an-hour 2)

; (find-out-apart ?begun) - another find-out of @self's runs beside the find-out ?begun in no talk they
; share.
(define-func find-out-apart (?begun)
  (bind (act-activity ?begun) ?talk)
  (bind @false ?apart)
  (for-each ?find-out (every {@self find-out ? /pres})
    (if (and (neq ?find-out ?begun) (or (unsubstantial ?talk) (neq (act-activity ?find-out) ?talk)))
        (then (bind @true ?apart) (break))))
  ?apart)

; (taking-up ?hailer) - @self has begun taking up ?hailer's talk.
(define-func taking-up (?hailer)
  (substantial (any {@self take-up ?hailer})))

; (talks-with-lately ?other) - how many talks @self has begun with ?other within the last hour
; k-talks-lately-seconds.
(define-func talks-with-lately (?other)
  (bind 0 ?count)
  (bind (time seconds) ?twl-now)
  (bind (- ?twl-now (seconds k-talks-lately-seconds s)) ?twl-since)
  (for-each ?mine (every {? participant @self /during ?twl-since ?twl-now})
    (bind ?mine.subject ?talk)
    (if (and (<= (seconds-between ?twl-now (start-time ?mine)) k-talks-lately-seconds)
             (substantial (any {?talk participant ?other /ever})))
        (then (bind (+ ?count 1) ?count))))
  ?count)

; (turning-down ?speaker) - @self has begun turning down ?speaker's talk.
(define-func turning-down (?speaker)
  (substantial (any {@self turn-down ?speaker ?})))
