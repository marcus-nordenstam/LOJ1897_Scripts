; ----------------------------------------------------------------------------
; act-utility (define-func /act-utility) - what an act is to @self: its reward less its cost, in
; utility value units, one signed number.
;
; The engine asks it at every selection, in @self's own mind, of each act that competes - an act no
; task of his stands above - with ?act the proposed act. It moves the act's value within its band and
; never across it; one it takes to the floor or below is dropped, unless it is an obligation or
; above, or it runs uninterruptable. A sub-act rides its top-task's utility and is never asked.
;
; WHAT KIND OF ACT IT IS (act-kind-utility): for each (construed-act ..) kind of what it is like to do
; that the act declares, his disposition to that kind (a trait) and his state now (the leisure bands):
; the diligent man's toil rewards him and the shirker's costs him, a lonely man's social act rewards
; him and a crowded man's costs him. A distressed man's enjoyed acts reward him the more. A grieving
; man has no taste for talk for its own sake (chat-act): no reward counts for such a chat and it costs
; him twice a band's span, more than any want is worth however many reasons bid for it, so a chat he
; wants is dropped, while a line he owes keeps its band.
;
; WHAT AND WHOM IT INVOLVES (act-involves-utility): everyone and everything the act names - its target
; and its auxiliary, a talk by the others in it - and the kind each thing is. His warmth toward one
; rewards an act with him and his dislike costs it; on an act done AGAINST him (construed as a wrong
; done him) it counts the other way. Dread costs either way.
;
; act-cost (define-func /act-cost) - what makes an act unfitting for @self: the engine asks it of the
; acts it asks act-utility of and takes it off their value, dropping them as above. HOW UNFITTING IT IS
; (impropriety): an act unfitting where he is (tables/propriety.mc) costs him as far as his inhibition
; holds him back.
;
; act-effort (define-func /act-effort) - what carrying an act out takes @self, 0 or more: the engine
; asks it of the same acts and divides their value by one more than it, so effort lowers an act within
; its band and never drops it. HOW FAR (act-place): the walk from where he stands to where the act takes
; him, as far as he knows where that is; the nearer he gets, the less is left. WHO WALKS IT
; (effort-weight): a strained man feels a walk the more, an industrious man the less.
; ----------------------------------------------------------------------------

; What a full measure of warmth (or dislike), and of dread, is worth to an act.
(define-const k-warmth-utility 300.0)
(define-const k-dread-utility 300.0)

; What a trait at either extreme, one leisure band from the comfortable one, a painful act, and
; mood repair are worth to an act.
(define-const k-kind-disposition-utility 200.0)
(define-const k-kind-band-utility 150.0)
(define-const k-pain-act-utility 200.0)
(define-const k-mood-repair-utility 100.0)

; The effort of each metre of a walk to the mean man at ease: a kilometre halves what an act is worth to him.
(define-const k-walk-effort-per-metre 0.001)

; How much more each leisure band of strain weighs an effort, and how far the most industrious man's
; effort falls below the mean man's, and the idlest man's rises above it.
(define-const k-strain-effort-per-band 0.5)
(define-const k-industry-effort-pull 0.5)

; What an act wholly unfitting where he is costs a man wholly inhibited, in band value spans: twice
; the band's span, so only a man held back little does it at all.
(define-const k-propriety-spans 2.0)

; What a chat costs a grieving man, in band value spans: twice the span, below the floor of any want.
(define-const k-grief-chat-spans 2.0)

; The inhibition of a man not yet judged for it: the population's mean.
(define-const k-mean-inhibition 0.5)

(define-func /act-utility act-utility (?act)
  (if (and (construed-as ?act [k chat-act]) (grieving))
      (then (- 0.0 (* k-grief-chat-spans k-band-value-span)))
      (else (+ (act-kind-utility ?act) (act-involves-utility ?act)))))

(define-func /act-cost act-cost (?act)
  (impropriety ?act.label))

(define-func /act-effort act-effort (?act)
  (bind (act-place ?act) ?place)
  (cond (case (is-object ?place) (* (walk-effort ?place) (effort-weight)))
        (else 0.0)))

; (effort-weight) - how heavily an effort weighs on @self now: more for each band of strain, less the
; more industrious he is.
(define-func effort-weight ()
  (any {@self industriousness ?industriousness=0.5})
  (* (+ 1.0 (* k-strain-effort-per-band (strain-bands)))
     (- 1.0 (* k-industry-effort-pull (trait-pull ?industriousness)))))

; (act-place ?act) - where ?act takes @self: what a walk ends at, else its target when that is a
; building, a unit or a space, else the whereabouts of the man it is done to or addressed to - its
; target, else its auxiliary; @nothing when none.
(define-func act-place (?act)
  (cond (case (and (eq ?act.label go-to) (is-object ?act.target)) ?act.target)
        (case (and (is-object ?act.target)
                   (or (is-a ?act.target [k building]) (is-a ?act.target [k unit]) (is-a ?act.target [k space])))
              ?act.target)
        (case (and (is-object ?act.target) (is-a ?act.target [k human])) (whereabouts ?act.target))
        (case (and (is-object ?act.auxiliary) (is-a ?act.auxiliary [k human])) (whereabouts ?act.auxiliary))
        (else @nothing)))

; (whereabouts ?man) - where @self believes ?man is, as he would look for him (tasks/find-person-task.mc):
; the man himself where @self can place him, else the premises he last saw him in, else his home;
; @nothing when he knows none of these.
(define-func whereabouts (?man)
  (bind (place-holding (tolerate (spatial ?man space /most-recent-memory))) ?wb-seen)
  (bind (any {?man home ?}) ?wb-home)
  (cond (case (substantial (tolerate (spatial ?man space))) ?man)
        (case (substantial ?wb-seen) ?wb-seen)
        (case (is-belief ?wb-home) ?wb-home.target)
        (else @nothing)))

; (walk-effort ?dest) - the effort of walking from where @self stands to ?dest, nothing where he does
; not know where that is.
(define-func walk-effort (?dest)
  (bind (tolerate (distance @self ?dest)) ?metres)
  (flip (unknown ?metres) 0.0 (* k-walk-effort-per-metre ?metres)))

; (impropriety ?label) - what doing an act of ?label here costs @self: how unfitting it is here
; (tables/propriety.mc), times how far his inhibition holds him back.
(define-func impropriety (?label)
  (cond (case (not (table-match propriety act ?label)) 0.0)
        (else (any {@self inhibition ?inhibition=k-mean-inhibition})
              (* k-propriety-spans k-band-value-span (unfitting ?label) ?inhibition))))

; (unfitting ?label) - how unfitting an act of ?label is where @self is now: the worst row a setting
; here matches, else the act's `_` row.
(define-func unfitting (?label)
  (bind (spatial @self building) ?building)
  (bind (occasion-held-here-today) ?occasion)
  (bind (max (setting-unfitting ?label (flip (is-object ?building) (kind ?building) @nothing))
             (setting-unfitting ?label (flip (is-object ?occasion) (kind ?occasion) @nothing))
             (setting-unfitting ?label (flip (at-work) at-work @nothing))
             (setting-unfitting ?label (flip (officer-in-talk) [k law-officer] @nothing)))
        ?worst)
  (flip (< ?worst 0.0) (default-unfitting ?label) ?worst))

; (setting-unfitting ?label ?setting) - the worst row of ?label naming ?setting, or a kind it is a kind
; of; -1.0 when none does or ?setting is absent.
(define-func setting-unfitting (?label ?setting)
  (bind -1.0 ?worst)
  (if (substantial ?setting)
      (then
        (for-each-row propriety [/act ?row-act] [/setting ?row-setting] [/unfitting ?row-unfitting]
          (if (and (eq ?row-act ?label) (substantial ?row-setting) (setting-is ?setting ?row-setting))
              (then (bind (max ?worst ?row-unfitting) ?worst))))))
  ?worst)

; (setting-is ?setting ?row-setting) - the setting ?setting is the one a row names: a kind of its kind, or
; the same word.
(define-func setting-is (?setting ?row-setting)
  (cond (case (and (is-kind ?setting) (is-kind ?row-setting)) (is-a ?setting ?row-setting))
        (case (or (is-kind ?setting) (is-kind ?row-setting)) @false)
        (else (eq ?setting ?row-setting))))

; (default-unfitting ?label) - the `_` row of ?label, 0.0 when it has none.
(define-func default-unfitting (?label)
  (bind 0.0 ?default)
  (for-each-row propriety [/act ?row-act] [/setting ?row-setting] [/unfitting ?row-unfitting]
    (if (and (eq ?row-act ?label) (unsubstantial ?row-setting))
        (then (bind ?row-unfitting ?default) (break))))
  ?default)

; (at-work) - @self stands in the workplace of an org he holds a job at.
(define-func at-work ()
  (bind (spatial @self building) ?building)
  (and (is-object ?building) (works-at ?building)))

; (works-at ?place) - ?place, a building or a unit, is the workplace of an org @self holds a job at, or
; lies in it (a shop's unit in its building).
(define-func works-at (?place)
  (bind @false ?works)
  (for-each ?held (every {@self job ?})
    (bind (job-workplace ?held.target) ?workplace)
    (if (and (is-object ?workplace) (or (eq ?workplace ?place) (within-place ?place ?workplace)))
        (then (bind @true ?works) (break))))
  ?works)

; (officer-in-talk) - someone in the talk @self is in holds, as he believes, an officer of the law's job.
(define-func officer-in-talk ()
  (bind (what-talk @self) ?talk)
  (bind @false ?present)
  (if (substantial ?talk)
      (then
        (for-each ?participant (talk-participants ?talk)
          (if (and (neq ?participant @self) (matches ?participant <a-lawman>))
              (then (bind @true ?present) (break))))))
  ?present)

(define-func act-kind-utility (?act)
  (* k-kind-band-utility (strain-bands)): ?strain
  (+ (cond (case (or (construed-as ?act [k social-act]) (talk-approach ?act)) (social-act-utility)) (else 0.0))
     (cond (case (construed-as ?act [k toil-act]) (toil-act-utility)) (else 0.0))
     (cond (case (construed-as ?act [k rest-act]) ?strain) (else 0.0))
     (cond (case (construed-as ?act [k play-act]) (play-act-utility)) (else 0.0))
     (cond (case (construed-as ?act [k devotion-act]) (devotion-act-utility)) (else 0.0))
     (cond (case (construed-as ?act [k exertion-act]) (- 0.0 ?strain)) (else 0.0))
     (cond (case (construed-as ?act [k pain-act]) (- 0.0 k-pain-act-utility)) (else 0.0))
     (cond (case (and (enjoyed-act ?act) (distressed)) k-mood-repair-utility) (else 0.0))))

; (talk-approach ?act) - ?act is a walk up to a man to talk with him: as social as the talk it is for, so
; it never outbids the hail it prepares.
(define-func talk-approach (?act)
  (and (eq ?act.label go-to) (eq ?act.auxiliary [k talk-distance])))

; A trait's pull, -1 at 0 through 1 at 1 (the population mean is 0.5).
(define-func trait-pull (?trait)
  (* 2.0 (- ?trait 0.5)))

; How far his leisure bands are from comfortable: strained 1, frayed 2; bored 1, restless 2;
; lonely 1, isolated 2, crowded -2 (company wanted, or too much of it).
(define-func strain-bands ()
  (cond (case {@self ease [k frayed]} 2.0) (case {@self ease [k strained]} 1.0) (else 0.0)))

(define-func tedium-bands ()
  (cond (case {@self stimulation [k restless]} 2.0) (case {@self stimulation [k bored]} 1.0) (else 0.0)))

(define-func company-bands ()
  (cond (case {@self company [k isolated]} 2.0) (case {@self company [k lonely]} 1.0)
        (case {@self company [k crowded]} -2.0) (else 0.0)))

(define-func social-act-utility ()
  (any {@self enthusiasm ?enthusiasm=0.5})
  (any {@self withdrawal ?withdrawal=0.5})
  (+ (* k-kind-disposition-utility (- ?enthusiasm ?withdrawal))
     (* k-kind-band-utility (company-bands))))

(define-func toil-act-utility ()
  (any {@self industriousness ?industriousness=0.5})
  (- (* k-kind-disposition-utility (trait-pull ?industriousness))
     (* k-kind-band-utility (strain-bands))))

(define-func play-act-utility ()
  (any {@self openness ?openness=0.5})
  (any {@self enthusiasm ?enthusiasm=0.5})
  (+ (* k-kind-disposition-utility (trait-pull (* 0.5 (+ ?openness ?enthusiasm))))
     (* k-kind-band-utility (tedium-bands))))

(define-func devotion-act-utility ()
  (any {@self devoutness ?devoutness=0.5})
  (* k-kind-disposition-utility (trait-pull ?devoutness)))

(define-func enjoyed-act (?act)
  (construed-as ?act [k social-act] [k play-act] [k sensual-act] [k rest-act] [k devotion-act]))

; (grieving) - @self feels grief for someone now.
(define-func grieving ()
  (> (sum-over ?e {@self emotion [k grief] ?} (emotion-intensity ?e)) k-felt-floor))

(define-func distressed ()
  (> (sum-over ?e {@self emotion [k grief|distress|fear|shame|guilt] ?} (emotion-intensity ?e)) k-felt-floor))

(define-func act-involves-utility (?act)
  (bind (flip (act-against ?act) -1.0 1.0) ?sign)
  (+ (named-utility ?act.target ?sign) (named-utility ?act.auxiliary ?sign)))

; (act-against ?act) - ?act is done against the one it names: its label, or the line a SAY says, is
; construed as a wrong done him (the wronging construals, ontology/concepts.mon).
(define-func act-against (?act)
  (bind (msg-construal ?act.target) ?line)
  (or (construed-against ?act)
      (and (is-kind ?line) (construed-against ?line))))

(define-func construed-against (?x)
  (construed-as ?x [k wrong-act] [k harm-act] [k slight-act] [k appropriation-act] [k coercion-act]
                   [k abandonment-act] [k betray-act] [k expose-act] [k threaten-act] [k rivalrous-act]
                   [k repudiation-act] [k degrade-act]))

; (named-utility ?named ?sign) - what one thing an act names is to @self: a person, a thing and the
; kind it is, a kind, or a talk by the others in it; nothing for himself or for a value.
(define-func named-utility (?named ?sign)
  (cond (case (is-kind ?named) (felt-utility ?named ?sign))
        (case (not (is-object ?named)) 0.0)
        (case (eq ?named @self) 0.0)
        (case (is-a ?named [k talk]) (talk-utility ?named ?sign))
        (else (+ (felt-utility ?named ?sign) (felt-utility (kind ?named) ?sign)))))

; The mean of what the others in ?talk are to @self.
(define-func talk-utility (?talk ?sign)
  (bind 0.0 ?sum)
  (bind 0.0 ?count)
  (for-each ?participant (talk-participants ?talk)
    (if (neq ?participant @self)
        (then (bind (+ ?sum (felt-utility ?participant ?sign)) ?sum)
              (bind (+ ?count 1.0) ?count))))
  (flip (> ?count 0.0) (/ ?sum ?count) 0.0))

(define-func felt-utility (?x ?sign)
  (- (* ?sign (stance ?x [k warmth]) k-warmth-utility)
     (* (stance ?x [k dread]) k-dread-utility)))
