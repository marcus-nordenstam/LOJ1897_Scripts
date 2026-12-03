; The condition of held terms, the first arg of their consequence.
(define-func terms-condition (?terms)
  (nth 1 ?terms.auxiliary))

; Standing terms have no deadline: time never lapses them and carrying them out never spends them.
(define-func standing-terms (?terms)
  (eq (nth 3 ?terms.auxiliary) @ongoing))

; (terms-outcome-intent ?intent ?terms) - ?intent is an intent to do the outcome of the terms ?terms.
(define-func terms-outcome-intent (?intent ?terms)
  (bind ?intent.target ?act)
  (bind (nth 2 ?terms.auxiliary) ?outcome)
  (eq ?act.label ?outcome.label))

; The first of ?meeting, the beliefs a presence condition found, that the outcome has not yet
; answered, @fail when none.
(define-func unanswered-met (?meeting ?outcome)
  (bind @fail ?unanswered)
  (for-each ?met ?meeting
    (if (and (unsubstantial ?unanswered) (none {@self intent ?outcome /succ /caused_by ?met /ever}))
        (then (bind ?met ?unanswered))))
  ?unanswered)

; ---------------------------------------------------------------- the hearer's judgement

; What exposure costs a man of the lower class in repute alone, whatever it reveals; a class with more
; to lose loses it by its stake (class-stake).
(define-const k-exposure-repute-utility 150.0)
; The chance he takes a man threatening to expose him to know a deed of his he holds him not to know.
(define-const k-exposure-guess 0.5)
; What being cut out of the estate of a man of the lower class costs his heir; more by its stake.
(define-const k-estate-utility 300.0)
; How far terms kept and terms broken move his trust in the man who set them.
(define-const k-terms-kept-felt 0.5)
(define-const k-terms-broken-felt -1.0)
; The hours past a deadline he waits for the outcome before he judges that it never came.
(define-const k-terms-overdue-hours 48)
; How long before a deadline paying it begins to press, and how much it presses before that.
(define-const k-terms-lead-hours 48.0)
(define-const k-terms-urgency-floor 0.2)

; (class-stake ?class) - how much a man of the class ?class stands to lose by his name or his estate,
; the lower class's the measure.
(define-func class-stake (?class)
  (switch (kind ?class)
    (on [k upper] 1.5)
    (on [k middle] 1.2)
    (else 1.0)))

; (exposable-deeds ?who) - what ?who could be exposed for, as @self holds it: a lover, a liaison, terms
; he set, a killing or the hiring of one.
(define-func exposable-deeds (?who)
  (every {?who lover|HAVE-SEX-WITH|terms|hire-assassin|kill ? /ever}))

; (exposed-loss ?deed) - what it costs @self that his deed ?deed is known: the law's penalty for a crime,
; and the shame of it before everyone it is kept from.
(define-func exposed-loss (?deed)
  (+ (flip (crime-act ?deed) (crime-penalty ?deed) 0.0)
     (sum-over ?kept (concealed-from ?deed) (* k-shame-utility (dearness ?kept)))))

; (exposure-loss ?maker) - what being exposed by ?maker brings on @self: his name before the town, and
; the worst deed of his ?maker could reveal, as surely as he holds ?maker to know it.
(define-func exposure-loss (?maker)
  (any {@self class-situation ?class=@nothing})
  (bind 0.0 ?worst)
  (for-each ?deed (exposable-deeds @self)
    (bind (max ?worst (* (exposed-loss ?deed) (flip (told-already ?deed ?maker) 1.0 k-exposure-guess))) ?worst))
  (+ (* k-exposure-repute-utility (class-stake ?class)) ?worst))

; (inheritance-loss ?maker) - what being cut out of ?maker's estate costs @self, by his class.
(define-func inheritance-loss (?maker)
  (any {?maker class-situation ?class=@nothing})
  (* k-estate-utility (class-stake ?class)))

; (terms-loss ?outcome ?maker) - what the outcome ?maker's terms threaten brings on @self, as he reckons
; it, outcome by outcome; nothing for an outcome he does not fear.
(define-func terms-loss (?outcome ?maker)
  (cond (case (eq ?outcome.label expose) (exposure-loss ?maker))
        (case (eq ?outcome.label disinherit) (inheritance-loss ?maker))
        (else 0.0)))

; (terms-credence ?maker) - how surely @self takes ?maker to carry out what he says: wholly, unless he
; has come to distrust him.
(define-func terms-credence (?maker)
  (clamp (+ 1.0 (stance ?maker trust)) 0.0 1.0))

; (terms-weight ?maker ?outcome) - what the outcome ?maker threatens weighs with @self: its loss, as
; surely as he believes ?maker.
(define-func terms-weight (?maker ?outcome)
  (* (terms-credence ?maker) (terms-loss ?outcome ?maker)))

; (terms-called-for ?terms) - the condition of the terms ?terms holds as their outcome needs: an absence
; nobody ended, a presence something met.
(define-func terms-called-for (?terms)
  (bind (eval (terms-condition ?terms)) ?held)
  (cond (case (eq ?held @true) @true)
        (case (eq ?held @false) @false)
        (else (not (empty ?held)))))

; (deadline-end ?deadline) - the last instant the deadline ?deadline gives.
(define-func deadline-end (?deadline)
  (next-end ?deadline ?deadline))

; (terms-judged-at ?deadline) - the instant @self gives up waiting for the outcome of terms whose
; deadline is ?deadline.
(define-func terms-judged-at (?deadline)
  (+ (deadline-end ?deadline) (seconds k-terms-overdue-hours h)))

; (judge-terms ?terms ?maker ?kept) - @self has seen how the terms ?maker set him came out: ?kept when what
; followed was what they said, and his trust in ?maker moves as it was; his copy of them ends.
(define-func judge-terms (?terms ?maker ?kept)
  (feel-stance ?maker trust (flip ?kept k-terms-kept-felt k-terms-broken-felt) ?terms)
  (end-belief ?terms))
