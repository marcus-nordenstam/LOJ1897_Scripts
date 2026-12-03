; ----------------------------------------------------------------------------
; terms - terms told and judged (relationship plan step 3, the hearer's side). Each scenario seeds
; the terms both men hold, as a coerce or a father's word would leave them; nothing here proposes
; (mlint gauntlet-purity). The funcs are written once here; terms-jump.mc runs them under the jump
; clock.
;
;   pays     - a man threatened with exposure unless he pays by the Tuesday of the week, carrying coins enough that
;              paying costs him less than his name: he goes to the blackmailer and pays him in time,
;              and is not exposed. The blackmailer's terms lapse; the payer judges them kept once
;              their time has passed, trusts him the more, and no longer holds them.
;   refuses  - the same threat to a man whose coins are worth more to him than what exposure costs
;              him: he never pays, and at the deadline the blackmailer names his liaison to his face.
;              He judges the terms kept - the outcome followed what he did - trusts the blackmailer's
;              word the more, and no longer holds them.
;   cut-off  - a widowed father, living alone, holds that his elder son is cut off if he weds; the
;              son wed, and lives with his bride. The father rewrites his will, which named that son, for the
;              younger, and goes to tell the elder, who learns it.
; ----------------------------------------------------------------------------

(include "gauntlet-helpers.mc")

; The days past the first lived day the threats give: the deadline is the Tuesday.
(define-const k-terms-gauntlet-grace-days 1)

; The coins each threatened man carries: enough that paying is cheap, and too few to part with.
(define-const k-terms-gauntlet-rich-coins 200)
(define-const k-terms-gauntlet-poor-coins 40)
; How far the father's word and his son's wedding lie in the past, and how long his word stands.
(define-const k-terms-gauntlet-word-days 30)
(define-const k-terms-gauntlet-wed-days 1)

; ?maker has threatened to expose ?victim unless he pays him by the day after the first the run lives:
; both hold the threat.
(define-func terms-threaten (?maker ?victim)
  (bind (time seconds) ?told)
  (bind (day-interval (+ (next-end (day-interval (next-lived-date (time date))) ?told) (seconds k-terms-gauntlet-grace-days d))) ?deadline)
  (bind (between ?told ?deadline) ?window)
  (enter-mind ?victim)
  (observe ?maker): ?tt-maker
  (begin-belief {?tt-maker terms @self (consequence -{@self pay ?tt-maker /succ /during ?window} {?tt-maker expose @self} ?deadline)})
  (exit-mind)
  (enter-mind ?maker)
  (observe ?victim): ?tt-victim
  (begin-belief {@self terms ?tt-victim (consequence -{?tt-victim pay @self /succ /during ?window} {@self expose ?tt-victim} ?deadline)})
  (exit-mind))

; ?maker knows ?victim for the lover of ?lover, whom he knows by name.
(define-func terms-knows-liaison (?maker ?victim ?lover)
  (enter-mind ?maker)
  (observe ?victim): ?tl-victim
  (observe ?lover): ?tl-lover
  (begin-belief {?tl-lover name (attr ?lover name)})
  (begin-belief {?tl-victim lover ?tl-lover})
  (exit-mind))

; ?father holds ?elder and ?younger his sons, by name, his last will written for ?elder; he has said ?elder is cut
; off if he weds, and ?elder wed ?bride a day ago.
(define-func terms-cut-off (?father ?elder ?younger ?bride)
  (bind (time seconds) ?now)
  (enter-mind ?father)
  (observe ?elder): ?tc-elder
  (observe ?younger): ?tc-younger
  (observe ?bride): ?tc-bride
  (begin-belief {?tc-younger name (attr ?younger name)})
  (begin-belief {?tc-bride name (attr ?bride name)})
  (begin-belief {@self child ?tc-elder})
  (begin-belief {@self child ?tc-younger})
  (debug-implant-act {@self write-will ?tc-elder} (- ?now (seconds k-terms-gauntlet-word-days d)) /succ)
  (bind (between (- ?now (seconds k-terms-gauntlet-word-days d)) (+ ?now (seconds k-terms-gauntlet-word-days d))) ?window)
  (begin-belief {@self terms ?tc-elder (consequence (every {?tc-elder wed ? /during ?window}) {@self disinherit ?tc-elder} @ongoing)})
  (bind (- ?now (seconds k-terms-gauntlet-wed-days d)) ?wed)
  (begin-belief {?tc-elder wed ?tc-bride /succ /i ?wed ?wed})
  (exit-mind))

(define-func terms-startup ()
  (seed_property)
  (spatial (head (env-entities [k pub-building])) space /env): ?town

  (movement-nth-home ?town 0): ?payer-home
  (make-human ?payer-home [k lower] [k male]): ?payer
  (cast payer ?payer)
  (movement-nth-home ?town 1): ?payee-home
  (make-human ?payee-home [k lower] [k male]): ?payee
  (cast payee ?payee)
  (pile-add (attr ?payer carrying-cash-pile) k-terms-gauntlet-rich-coins)
  (household-knows-home ?payer ?payee ?payee-home)

  (movement-nth-home ?town 2): ?refuser-home
  (make-human ?refuser-home [k lower] [k male]): ?refuser
  (cast refuser ?refuser)
  (movement-nth-home ?town 3): ?exposer-home
  (make-human ?exposer-home [k lower] [k male]): ?exposer
  (cast exposer ?exposer)
  (movement-nth-home ?town 4): ?lover-home
  (make-human ?lover-home [k lower] [k female]): ?lover
  (cast lover ?lover)
  (pile-add (attr ?refuser carrying-cash-pile) k-terms-gauntlet-poor-coins)
  (household-knows-home ?exposer ?refuser ?refuser-home)

  (movement-nth-home ?town 5): ?father-home
  (make-human ?father-home [k middle] [k male]): ?father
  (cast father ?father)
  (make-human ?lover-home [k middle] [k male]): ?younger
  (cast younger ?younger)
  (movement-nth-home ?town 6): ?bride-home
  (make-human ?bride-home [k middle] [k male]): ?elder
  (cast elder ?elder)
  (make-human ?bride-home [k middle] [k female]): ?bride
  (cast bride ?bride)

  (initialize-minds)
  (household-knows-home ?father ?elder ?bride-home)
  (terms-threaten ?payee ?payer)
  (terms-threaten ?exposer ?refuser)
  (terms-knows-liaison ?exposer ?refuser ?lover)
  (terms-cut-off ?father ?elder ?younger ?bride))

; Whether ?man holds terms, set by anyone or set him.
(define-func terms-held (?man)
  (enter-mind ?man)
  (substantial (any {? terms ? ?})): ?held
  (exit-mind)
  ?held)

; ?man's trust in ?other.
(define-func terms-trust (?man ?other)
  (enter-mind ?man)
  (stance (debug-to-mind ?other) trust): ?trust
  (exit-mind)
  ?trust)

; Whether ?benefactor told ?man he is cut off.
(define-func terms-told-disinherited (?man ?benefactor)
  (enter-mind ?man)
  (substantial (any {(debug-to-mind ?benefactor) SAY (msg {@i disinherit @you}) @self /past})): ?told
  (exit-mind)
  ?told)

; Whether the last will ?man wrote names ?heir.
(define-func terms-will-names (?man ?heir)
  (enter-mind ?man)
  (eq (will-heir) (debug-to-mind ?heir)): ?names
  (exit-mind)
  ?names)

(define-func terms-validate ()
  (cast payer): ?payer
  (cast payee): ?payee
  (expect (> (acts ?payer pay succ) 0) "pays: he never paid the blackmailer")
  (expect (= (acts ?payee expose started) 0) "pays: he was exposed though he paid")
  (expect (not (terms-held ?payee)) "pays: the blackmailer still holds the terms he was paid off")
  (expect (not (terms-held ?payer)) "pays: the payer still holds the terms, their time long past")
  (expect (> (terms-trust ?payer ?payee) 0.0) "pays: the payer does not trust the blackmailer who kept his word")

  (cast refuser): ?refuser
  (cast exposer): ?exposer
  (expect (= (acts ?refuser pay started) 0) "refuses: he paid what was worth more to him than his name")
  (expect (> (acts ?exposer expose succ) 0) "refuses: the blackmailer never exposed him")
  (expect (not (terms-held ?refuser)) "refuses: he still holds the terms carried out on him")
  (expect (> (terms-trust ?refuser ?exposer) 0.0) "refuses: he does not trust the blackmailer who did what he said")

  (cast father): ?father
  (cast elder): ?elder
  (cast younger): ?younger
  (expect (> (acts ?father disinherit succ) 0) "cut-off: the father never disinherited the son who wed")
  (expect (> (acts ?father write-will succ) 0) "cut-off: the father never rewrote his will")
  (expect (terms-will-names ?father ?younger) "cut-off: the father's last will does not name the younger son")
  (expect (terms-told-disinherited ?elder ?father) "cut-off: the elder son was never told he is cut off"))
