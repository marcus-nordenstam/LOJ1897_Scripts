; The condition of held terms, the first arg of their consequence.
(define-func terms-condition (?terms)
  (nth 1 ?terms.auxiliary))

; Terms that demand an act, an absence condition -{..}, rather than forbid one, a presence (every {..}).
(define-func terms-demand (?terms)
  (bind (terms-condition ?terms) ?condition)
  (eq-func-name ?condition none))

; Standing terms have no deadline: time never lapses them and carrying them out never spends them.
(define-func standing-terms (?terms)
  (eq (nth 3 ?terms.auxiliary) @ongoing))

; (terms-condition-act ?terms) - the content relation the condition of the terms ?terms searches for: the act
; it is met by, over the window it is met in.
(define-func terms-condition-act (?terms)
  (nth 0 (nth 1 (terms-condition ?terms))))

; (terms-act ?terms) - the act the condition of the terms ?terms names, as @self would do it: what a
; demand asks of him, or what a prohibition forbids him.
(define-func terms-act (?terms)
  (bind (terms-condition-act ?terms) ?condition-act)
  (bind ?condition-act.label ?label)
  {@self ?label ?condition-act.target ?condition-act.auxiliary})

; (spend-terms ?intent) - terms carried out are spent: ?intent, an intent to do their outcome which they
; caused, ended /succ, so the terms end with it, standing terms excepted. An intent to do anything else
; they caused on the way - a line said to the man - spends nothing.
(define-func spend-terms (?intent)
  (for-each ?terms (every {@self terms ? ?})
    (if (and (has-cause ?intent ?terms) (terms-outcome-intent ?intent ?terms) (not (standing-terms ?terms)))
        (then (end-belief ?terms)))))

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
    (if (and (unsubstantial ?unanswered) (none {@self intent ?outcome /succ /(caused-by ?met) /ever}))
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
    (on upper 1.5)
    (on middle 1.2)
    (else 1.0)))

; (exposable-deeds ?who) - what ?who could be exposed for, as @self holds it: a lover, a liaison, terms
; he set, a killing by any means or the hiring of one (each a kind of kill).
(define-func exposable-deeds (?who)
  (every {?who lover|HAVE-SEX-WITH|terms|kill ? /ever}))

; (exposed-loss ?deed) - what it costs @self that his deed ?deed is known: the law's penalty for a crime,
; and the shame of it before everyone it is kept from.
(define-func exposed-loss (?deed)
  (+ (flip (crime-act ?deed) (crime-penalty ?deed) 0.0)
     (sum-over ?kept (concealed-from ?deed) (* k-shame-utility (dearness ?kept)))))

; (exposure-loss ?maker) - what being exposed by ?maker brings on @self: his name before the town, and
; the worst deed of his ?maker could reveal, as surely as he holds ?maker to know it.
(define-func exposure-loss (?maker)
  (any /most-substantial {@self class-situation ?class=@nothing})
  (bind 0.0 ?worst)
  (for-each ?deed (exposable-deeds @self)
    (bind (max ?worst (* (exposed-loss ?deed) (flip (told-already ?deed ?maker) 1.0 k-exposure-guess))) ?worst))
  (+ (* k-exposure-repute-utility (class-stake ?class)) ?worst))

; (inheritance-loss ?maker) - what being cut out of ?maker's estate costs @self, by his class.
(define-func inheritance-loss (?maker)
  (any /most-substantial {?maker class-situation ?class=@nothing})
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

; What wedding costs a man to give up, when the one he would wed is as dear to him as anyone can be.
(define-const k-wed-want-utility 400.0)

; (compliance-cost ?act) - what doing ?act costs @self, act by act: the coins a payment counts out;
; nothing for any other act.
(define-func compliance-cost (?act)
  (cond (case (eq ?act.label pay)
              (money-cost-util (carrying-cash-pile-count @self) (described-count ?act.auxiliary)))
        (else 0.0)))

; (act-want ?act) - how much @self wants to do ?act, what holding back from it costs him, act by act: a
; wedding he means, by how dear the one he means to wed is to him; nothing for any other act.
(define-func act-want (?act)
  (bind 0.0 ?want)
  (if (eq ?act.label wed)
      (then
        (for-each ?intent (every {@self intent {@self wed ?}})
          (bind ?intent.target ?wedding)
          (bind (max ?want (* k-wed-want-utility (dearness ?wedding.target))) ?want))))
  ?want)

; (terms-called-for ?terms) - the condition of the terms ?terms holds as their outcome needs: an absence
; nobody ended, a presence something met.
(define-func terms-called-for (?terms)
  (bind (eval (terms-condition ?terms)) ?held)
  (cond (case (is-list ?held) (not (empty ?held)))
        (else (eq ?held @true))))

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
