; ----------------------------------------------------------------------------
; terms - terms told and lived under (relationship plan, the hearer's side). Each scenario seeds the
; terms both men hold, as a coerce or a father's word would leave them, and the coins a man has to
; pay with; nothing here proposes (mlint gauntlet-purity). The funcs are written once here;
; terms-jump.mc runs them under the jump clock; terms-real.mc runs its first minutes under the real
; clock, where what happens within them is judged: the payment, the meaning to pay, the holding back
; and the defiance.
;
; A DEMAND, pay or be exposed:
;   pays       - a man carrying coins enough that paying costs him less than his name goes to the
;                blackmailer and pays him his price in time, and is not exposed. The blackmailer,
;                handed what he asked, holds his terms met; the payer judges them kept once their time
;                has passed, trusts him the more, and no longer holds them.
;   misses     - a man as able to pay means to, but the blackmailer is at his work in the other
;                town, where the payer does not know to look, and the deadline is the morning: he calls at his house, finds
;                nobody, calls again, and the morning passes unpaid. From then on each looks for the other: the
;                blackmailer exposes him, or he pays late, once, and is not exposed.
;   refuses    - the same threat to a married man whose coins are worth more to him than what exposure
;                costs him: he never pays, and after the deadline the blackmailer tells his wife of his
;                lover. She faces him with it, so he concludes who exposed him, judges the terms kept -
;                the outcome followed what he did - and no longer holds them. He mistrusts the man who
;                exposed him, for all that he kept his word.
; A PROHIBITION, wed and be cut off:
;   holds-back - a son bound to wed a girl he does not care for holds back while his father's word
;                stands: he never goes to propose, and his intent to wed stands.
;   defies     - a son bound to wed a girl dear to him, his father of the lower class: what he would
;                lose weighs less than she does, and he goes to propose.
;   goes-ahead - a son like the one who holds back, his father's word given for the morning alone:
;                once it has passed he goes to propose.
; DISINHERITANCE:
;   cut-off    - a widowed father, living alone, holds that his elder son is cut off if he weds; the
;                son wed, and lives with his bride. The father rewrites his will, which named that son,
;                for the younger, and goes to tell the elder, who learns it. Disinheriting is lawful:
;                nothing in it makes him mean to buy the son's silence.
;   sole-heir  - a father whose only son wed against his word, a friend his one other tie: the will he
;                rewrites names the friend, never the son.
; ----------------------------------------------------------------------------

; The days past the first lived day a demand gives: the deadline is the Tuesday.
(define-const k-terms-gauntlet-grace-days 1)
; The hour of the first lived day by which the man who misses has to pay, and the son who goes ahead
; holds back.
(define-const k-terms-gauntlet-morning-hour 10)
; The coins a demand names.
(define-const k-terms-gauntlet-price 20)

; The coins each threatened man carries: enough that paying is cheap, and too few to part with.
(define-const k-terms-gauntlet-rich-coins 200)
(define-const k-terms-gauntlet-poor-coins 40)
; How far the father's word and his son's wedding lie in the past, and how long a father's word stands.
(define-const k-terms-gauntlet-word-days 30)
(define-const k-terms-gauntlet-wed-days 1)
; How dear the girl a defiant son is bound to wed is to him, felt on care and on esteem.
(define-const k-terms-gauntlet-dear-felt 4.0)

; The first lived day's instant at ?hour o'clock.
(define-func terms-first-day-at (?hour)
  (- (next-end (day-interval (next-lived-date (time date))) (time seconds)) (seconds (- 24 ?hour) h)))

; The day after the first the run lives, whole: a demand's deadline.
(define-func terms-day-deadline ()
  (day-interval (+ (next-end (day-interval (next-lived-date (time date))) (time seconds)) (seconds k-terms-gauntlet-grace-days d))))

; The first lived day's morning, to its hour.
(define-func terms-morning-deadline ()
  (bind ?morning (terms-first-day-at k-terms-gauntlet-morning-hour))
  (between ?morning ?morning))

; A month hence, whole: a father's word that outlasts the run.
(define-func terms-month-deadline ()
  (day-interval (+ (time seconds) (seconds k-terms-gauntlet-word-days d))))

; ?maker has threatened to expose ?victim unless he pays him the gauntlet's price by ?deadline: both
; hold the threat.
(define-func terms-threaten (?maker ?victim ?deadline)
  (bind ?window (between (time seconds) (deadline-end ?deadline)))
  (enter-mind ?victim)
  (observe ?maker): ?tt-maker
  (begin-belief {?tt-maker terms @self (consequence -{@self pay ?tt-maker <a-coin-pile k-terms-gauntlet-price> /succ /(during ?window)} {?tt-maker expose @self} ?deadline)})
  (exit-mind)
  (enter-mind ?maker)
  (observe ?victim): ?tt-victim
  (begin-belief {@self terms ?tt-victim (consequence -{?tt-victim pay @self <a-coin-pile k-terms-gauntlet-price> /succ /(during ?window)} {@self expose ?tt-victim} ?deadline)})
  (exit-mind))

; ?one holds ?other, by name, in the bond ?bond, and ?other him.
(define-func terms-tie (?bond ?one ?other)
  (terms-tied ?bond ?one ?other)
  (terms-tied ?bond ?other ?one))

(define-func terms-tied (?bond ?one ?other)
  (enter-mind ?one)
  (observe /omniscient ?other): ?tt-other
  (begin-belief {?tt-other name (attr ?other name)})
  (seat-bond ?bond ?tt-other)
  (exit-mind))

; ?victim, the husband of ?wife, has a lover, ?lover. ?maker knows it, all three by name, and that ?wife,
; who lives with ?victim at ?home, does not.
(define-func terms-knows-liaison (?maker ?victim ?wife ?home ?lover)
  (terms-tie spouse ?victim ?wife)
  (terms-tie lover ?victim ?lover)
  (household-knows-home ?maker ?wife ?home)
  (enter-mind ?maker)
  (observe ?victim): ?tl-victim
  (observe /omniscient ?wife): ?tl-wife
  (observe /omniscient ?lover): ?tl-lover
  (begin-belief {?tl-lover name (attr ?lover name)})
  (begin-belief {?tl-victim spouse ?tl-wife})
  (begin-belief {?tl-victim lover ?tl-lover})
  (exit-mind))

; ?man works in ?room the first lived day's morning, and stands there at its start.
(define-func terms-at-work (?man ?room)
  (relocate ?man (find-spot ?man /(on-floor-of ?room)))
  (attr (spatial ?room building /env) address): ?address
  (enter-mind ?man)
  (o org [n Terms Works]): ?org
  (begin-belief {?org name [n Terms Works]})
  (begin-belief {?org workplace ?address})
  (o job {org ?org}): ?job
  (begin-belief {?job org ?org})
  (begin-belief {@self job ?job})
  (begin-belief {?job working-hours (weekly [monday] #6:00 #13:00)})
  (exit-mind))

; ?father holds ?son his son, and has said ?son is cut off if he weds by ?deadline; both hold it.
(define-func terms-forbid-wedding (?father ?son ?deadline)
  (bind ?window (between (time seconds) (deadline-end ?deadline)))
  (enter-mind ?father)
  (observe ?son): ?tf-son
  (seat-bond child ?tf-son)
  (begin-belief {@self terms ?tf-son (consequence (every {?tf-son wed ? /(during ?window)}) {@self disinherit ?tf-son} ?deadline)})
  (exit-mind)
  (enter-mind ?son)
  (observe ?father): ?tf-father
  (begin-belief {?tf-father child @self})
  (begin-belief {?tf-father terms @self (consequence (every {@self wed ? /(during ?window)}) {?tf-father disinherit @self} ?deadline)})
  (exit-mind))

; ?son is bound to wed ?bride, whose home ?home he knows; ?felt is how dear she is to him.
(define-func terms-bound-to-wed (?son ?bride ?home ?felt)
  (household-knows-home ?son ?bride ?home)
  (enter-mind ?son)
  (observe ?bride): ?tb-bride
  (begin-belief {@self obligation {@self wed ?tb-bride} ?tb-bride})
  (if (> ?felt 0.0)
      (then (feel-stance ?tb-bride care ?felt)
            (feel-stance ?tb-bride esteem ?felt)))
  (exit-mind))

; ?father holds ?elder his son, by name, and ?younger too unless he is @nothing; his last will was
; written for ?elder; he has said ?elder is cut off if he weds, and ?elder wed ?bride a day ago.
(define-func terms-cut-off (?father ?elder ?younger ?bride)
  (bind ?now (time seconds))
  (enter-mind ?father)
  (observe ?elder): ?tc-elder
  (observe ?bride): ?tc-bride
  (if (substantial ?younger)
      (then (observe ?younger): ?tc-younger
            (begin-belief {?tc-younger name (attr ?younger name)})
            (seat-bond child ?tc-younger)))
  (begin-belief {?tc-bride name (attr ?bride name)})
  (seat-bond child ?tc-elder)
  (setup-implant-act {@self write-will ?tc-elder} (- ?now (seconds k-terms-gauntlet-word-days d)) /succ)
  (bind ?window (between (- ?now (seconds k-terms-gauntlet-word-days d)) (+ ?now (seconds k-terms-gauntlet-word-days d))))
  (begin-belief {@self terms ?tc-elder (consequence (every {?tc-elder wed ? /(during ?window)}) {@self disinherit ?tc-elder} @ongoing)})
  (bind ?wed (- ?now (seconds k-terms-gauntlet-wed-days d)))
  (begin-belief {?tc-elder wed ?tc-bride /succ /(i ?wed ?wed)})
  (exit-mind))

; ?man holds ?friend a friend, by name.
(define-func terms-befriend (?man ?friend)
  (enter-mind ?man)
  (observe ?friend): ?tb-friend
  (begin-belief {?tb-friend name (attr ?friend name)})
  (debug-befriend ?tb-friend)
  (exit-mind))

(define-func terms-startup ()
  (seed-property)
  (nth 0 (env-entities pub-building)): ?pub-a
  (nth 1 (env-entities pub-building)): ?pub-b
  (spatial ?pub-a space /env): ?town-a
  (spatial ?pub-b space /env): ?town-b

  (movement-nth-home ?town-a 0): ?payer-home
  (make-human ?payer-home lower male): ?payer
  (setup-cast payer ?payer)
  (movement-nth-home ?town-a 1): ?payee-home
  (make-human ?payee-home lower male): ?payee
  (setup-cast payee ?payee)
  (pile-add (attr ?payer carrying-cash-pile) k-terms-gauntlet-rich-coins)
  (household-knows-home ?payer ?payee ?payee-home)

  (movement-nth-home ?town-a 2): ?refuser-home
  (make-human ?refuser-home lower male): ?refuser
  (setup-cast refuser ?refuser)
  (make-human ?refuser-home lower female): ?refuser-wife
  (setup-cast refuser-wife ?refuser-wife)
  (movement-nth-home ?town-a 3): ?exposer-home
  (make-human ?exposer-home lower male): ?exposer
  (setup-cast exposer ?exposer)
  (movement-nth-home ?town-a 4): ?lover-home
  (make-human ?lover-home lower female): ?lover
  (setup-cast lover ?lover)
  (pile-add (attr ?refuser carrying-cash-pile) k-terms-gauntlet-poor-coins)
  (household-knows-home ?exposer ?refuser ?refuser-home)

  (movement-nth-home ?town-a 5): ?father-home
  (make-human ?father-home middle male): ?father
  (setup-cast father ?father)
  (make-human ?lover-home middle male): ?younger
  (setup-cast younger ?younger)
  (movement-nth-home ?town-a 6): ?bride-home
  (make-human ?bride-home middle male): ?elder
  (setup-cast elder ?elder)
  (make-human ?bride-home middle female): ?bride
  (setup-cast bride ?bride)

  (movement-nth-home ?town-b 0): ?misser-home
  (make-human ?misser-home lower male): ?misser
  (setup-cast misser ?misser)
  (make-human ?misser-home lower female): ?misser-wife
  (movement-nth-home ?town-b 1): ?dunner-home
  (make-human ?dunner-home lower male): ?dunner
  (setup-cast dunner ?dunner)
  (make-human ?dunner-home lower female): ?misser-lover
  (pile-add (attr ?misser carrying-cash-pile) k-terms-gauntlet-rich-coins)

  (movement-nth-home ?town-b 2): ?holder-home
  (make-human ?holder-home middle male): ?holder
  (setup-cast holder ?holder)
  (make-human ?holder-home middle male): ?holder-father
  (movement-nth-home ?town-b 3): ?holder-bride-home
  (make-human ?holder-bride-home middle female): ?holder-bride

  (movement-nth-home ?town-b 4): ?defier-home
  (make-human ?defier-home lower male): ?defier
  (setup-cast defier ?defier)
  (make-human ?defier-home lower male): ?defier-father
  (movement-nth-home ?town-b 5): ?defier-bride-home
  (make-human ?defier-bride-home lower female): ?defier-bride

  (movement-nth-home ?town-b 6): ?waiter-home
  (make-human ?waiter-home middle male): ?waiter
  (setup-cast waiter ?waiter)
  (make-human ?waiter-home middle male): ?waiter-father
  (movement-nth-home ?town-b 7): ?waiter-bride-home
  (make-human ?waiter-bride-home middle female): ?waiter-bride

  (movement-nth-home ?town-b 8): ?sole-father-home
  (make-human ?sole-father-home middle male): ?sole-father
  (setup-cast sole-father ?sole-father)
  (make-human ?sole-father-home middle male): ?sole-friend
  (setup-cast sole-friend ?sole-friend)
  (movement-nth-home ?town-b 9): ?sole-son-home
  (make-human ?sole-son-home middle male): ?sole-son
  (setup-cast sole-son ?sole-son)
  (make-human ?sole-son-home middle female): ?sole-bride

  (initialize-minds)
  (household-knows-home ?father ?elder ?bride-home)
  (terms-threaten ?payee ?payer (terms-day-deadline))
  (terms-threaten ?exposer ?refuser (terms-day-deadline))
  (terms-knows-liaison ?exposer ?refuser ?refuser-wife ?refuser-home ?lover)
  (terms-cut-off ?father ?elder ?younger ?bride)

  (household-knows-home ?misser ?dunner ?dunner-home)
  (household-knows-home ?dunner ?misser ?misser-home)
  (terms-threaten ?dunner ?misser (terms-morning-deadline))
  (terms-knows-liaison ?dunner ?misser ?misser-wife ?misser-home ?misser-lover)
  (terms-at-work ?dunner (what-bar-room ?pub-a))

  (terms-forbid-wedding ?holder-father ?holder (terms-month-deadline))
  (terms-bound-to-wed ?holder ?holder-bride ?holder-bride-home 0.0)
  (terms-forbid-wedding ?defier-father ?defier (terms-month-deadline))
  (terms-bound-to-wed ?defier ?defier-bride ?defier-bride-home k-terms-gauntlet-dear-felt)
  (terms-forbid-wedding ?waiter-father ?waiter (terms-morning-deadline))
  (terms-bound-to-wed ?waiter ?waiter-bride ?waiter-bride-home 0.0)

  (household-knows-home ?sole-father ?sole-son ?sole-son-home)
  (terms-cut-off ?sole-father ?sole-son @nothing ?sole-bride)
  (terms-befriend ?sole-father ?sole-friend))

; Whether ?man holds terms, set by anyone or set him.
(define-func terms-held (?man)
  (enter-mind ?man)
  (substantial (any {? terms ? ?})): ?held
  (exit-mind)
  ?held)

; Whether ?man, by his own knowledge, did not do in time what the terms set him demand.
(define-func terms-missed (?man)
  (enter-mind ?man)
  (bind ?terms (any {? terms @self ? /ever}))
  (and (substantial ?terms) (eval (terms-condition ?terms))): ?missed
  (exit-mind)
  ?missed)

; ?man's trust in ?other.
(define-func terms-trust (?man ?other)
  (enter-mind ?man)
  (stance (debug-to-mind ?other) trust): ?trust
  (exit-mind)
  ?trust)

; Whether ?man ever meant to do an act labelled ?label, and whether he means to now.
(define-func terms-meant (?man ?label)
  (enter-mind ?man)
  (substantial (any {@self intent {@self ?label ?} /ever})): ?meant
  (exit-mind)
  ?meant)
(define-func terms-means (?man ?label)
  (enter-mind ?man)
  (substantial (any {@self intent {@self ?label ?}})): ?means
  (exit-mind)
  ?means)

; Whether ?man holds back from an act now, and whether he ever did.
(define-func terms-forgoes (?man)
  (enter-mind ?man)
  (substantial (any {@self forgo ?})): ?forgoes
  (exit-mind)
  ?forgoes)
(define-func terms-forwent (?man)
  (enter-mind ?man)
  (substantial (any {@self forgo ? /ever})): ?forwent
  (exit-mind)
  ?forwent)

; Whether ?benefactor told ?man he is cut off.
(define-func terms-told-disinherited (?man ?benefactor)
  (enter-mind ?man)
  (substantial (any {(debug-to-mind ?benefactor) SAY (msg {@i /past disinherit @you}) @self /past})): ?told
  (exit-mind)
  ?told)

; Whether ?man holds that ?benefactor cut him off.
(define-func terms-knows-disinherited (?man ?benefactor)
  (enter-mind ?man)
  (substantial (any {(debug-to-mind ?benefactor) disinherit @self /ever})): ?knows
  (exit-mind)
  ?knows)

; Whether the last will ?man wrote names ?heir.
(define-func terms-will-names (?man ?heir)
  (enter-mind ?man)
  (eq (will-heir) (debug-to-mind ?heir)): ?names
  (exit-mind)
  ?names)

; Whether ?wife holds that ?husband has a lover.
(define-func terms-knows-unfaithful (?wife ?husband)
  (enter-mind ?wife)
  (substantial (any {(debug-to-mind ?husband) lover ?})): ?knows
  (exit-mind)
  ?knows)

(define-func terms-validate ()
  (setup-cast payer): ?payer
  (setup-cast payee): ?payee
  (expect (> (acts ?payer pay succ) 0) "pays: he never paid the blackmailer")
  (expect (= (acts ?payee expose started) 0) "pays: he was exposed though he paid")
  (expect (not (terms-held ?payee)) "pays: the blackmailer still holds the terms he was paid off")

  (setup-cast misser): ?misser
  (expect (terms-meant ?misser pay) "misses: he never meant to pay")
  (expect (terms-missed ?misser) "misses: he paid by the deadline though the blackmailer was not home")

  (setup-cast holder): ?holder
  (expect (terms-forgoes ?holder) "holds-back: he does not hold back from wedding while his father's word stands")
  (expect (terms-means ?holder wed) "holds-back: his intent to wed is gone")
  (expect (= (acts ?holder propose-marriage started) 0) "holds-back: he went to propose against his father's word")

  (setup-cast defier): ?defier
  (expect (not (terms-forgoes ?defier)) "defies: he holds back from the girl dearer to him than what he would lose")
  (expect (> (acts ?defier propose-marriage started) 0) "defies: he never went to propose")

  (if (not (real-clock))
      (then
        (expect (not (terms-held ?payer)) "pays: the payer still holds the terms, their time long past")
        (expect (> (terms-trust ?payer ?payee) 0.0) "pays: the payer does not trust the blackmailer who kept his word")

        (expect (not (terms-means ?misser pay)) "misses: he still means to pay, the deadline long past")
        (expect (> (+ (acts (setup-cast dunner) expose succ) (acts ?misser pay succ)) 0) "misses: he was neither exposed nor paid late")
        (expect (= (* (acts (setup-cast dunner) expose succ) (acts ?misser pay succ)) 0) "misses: he was exposed and paid too")
        (expect (< (acts ?misser pay succ) 2) "misses: he paid more than once")

        (setup-cast refuser): ?refuser
        (setup-cast exposer): ?exposer
        (expect (= (acts ?refuser pay started) 0) "refuses: he paid what was worth more to him than his name")
        (expect (> (acts ?exposer expose succ) 0) "refuses: the blackmailer never exposed him")
        (expect (terms-knows-unfaithful (setup-cast refuser-wife) ?refuser) "refuses: his wife never learned of his lover")
        (expect (not (terms-held ?refuser)) "refuses: he still holds the terms carried out on him")
        (expect (< (terms-trust ?refuser ?exposer) 0.0) "refuses: he does not mistrust the man who exposed him")

        (setup-cast waiter): ?waiter
        (expect (terms-forwent ?waiter) "goes-ahead: he never held back while his father's word stood")
        (expect (not (terms-forgoes ?waiter)) "goes-ahead: he still holds back, his father's word long past")
        (expect (> (acts ?waiter propose-marriage started) 0) "goes-ahead: he never went to propose once his father's word had passed")

        (setup-cast father): ?father
        (setup-cast elder): ?elder
        (expect (> (acts ?father disinherit succ) 0) "cut-off: the father never disinherited the son who wed")
        (expect (> (acts ?father write-will succ) 0) "cut-off: the father never rewrote his will")
        (expect (terms-will-names ?father (setup-cast younger)) "cut-off: the father's last will does not name the younger son")
        (expect (terms-told-disinherited ?elder ?father) "cut-off: the elder son was never told he is cut off")
        (expect (terms-knows-disinherited ?elder ?father) "cut-off: the elder son, told, does not hold that he is cut off")
        (expect (not (terms-meant ?father bribe)) "cut-off: the father meant to buy the silence of the son he cut off")

        (setup-cast sole-father): ?sole-father
        (expect (> (acts ?sole-father write-will succ) 0) "sole-heir: the father never rewrote his will")
        (expect (not (terms-will-names ?sole-father (setup-cast sole-son))) "sole-heir: the father's last will still names the son he cut off")
        (expect (terms-will-names ?sole-father (setup-cast sole-friend)) "sole-heir: the father's last will does not name his friend"))))

(define-setup terms
  level "Theatres/demo_tech_level_v2.gr-scene"
  start "1700-01-01"
  presented payer
  inhibit errands idle-go-home-driver get-acquainted-driver want-work
  make terms-startup)
