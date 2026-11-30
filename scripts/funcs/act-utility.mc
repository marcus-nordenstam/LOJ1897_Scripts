; ----------------------------------------------------------------------------
; act-utility (define-func /act-utility) - what an act is to @self: its reward less its cost, in
; utility value units, one signed number.
;
; The engine asks it at every selection, in @self's own mind, of each act that competes - an act no
; task of his stands above - with ?act the proposed act. It moves the act's value within its band and
; never across it; one it takes to the floor or below is dropped, unless it is an obligation or
; above, or it runs uninterruptable. A sub-act rides its activity's utility and is never asked.
;
; WHAT KIND OF ACT IT IS (act-kind-utility): for each (construed-act ..) kind of what it is like to do
; that the act declares, his disposition to that kind (a trait) and his state now (the leisure bands):
; the diligent man's toil rewards him and the shirker's costs him, a lonely man's social act rewards
; him and a crowded man's costs him. A distressed man's enjoyed acts reward him the more.
;
; WHAT AND WHOM IT INVOLVES (act-involves-utility): everyone and everything the act names - its target
; and its auxiliary, a talk by the others in it - and the kind each thing is. His warmth toward one
; rewards an act with him and his dislike costs it; on an act done AGAINST him (construed as a wrong
; done him) it counts the other way. Dread costs either way.
;
; act-cost (define-func /act-cost) - what doing an act costs @self, whatever proposed it: the engine
; asks it of every act he proposes, a sub-act too, and takes it off the value the act rides, dropping
; it as above. HOW SOON AFTER HE LEFT (act-awkwardness): hailing a man who has just taken leave of him
; is awkward, the more so the sooner. HOW FAR (act-walk-cost): a walk costs him by its length, as far
; as he knows where it ends, so the further it goes the more it must be worth to him.
; ----------------------------------------------------------------------------

; What a full measure of warmth (or dislike), and of dread, is worth to an act.
(define-macro warmth-utility () 300.0)
(define-macro dread-utility ()  300.0)

; What a trait at either extreme, one leisure band from the comfortable one, a painful act, and
; mood repair are worth to an act.
(define-macro kind-disposition-utility () 200.0)
(define-macro kind-band-utility ()        150.0)
(define-macro pain-act-utility ()         200.0)
(define-macro mood-repair-utility ()      100.0)

; What each metre of a walk costs him.
(define-macro walk-cost-per-metre () 0.5)

(define-func /act-utility act-utility (?act)
  (+ (act-kind-utility ?act) (act-involves-utility ?act)))

(define-func /act-cost act-cost (?act)
  (+ (act-awkwardness ?act) (act-walk-cost ?act)))

; (act-walk-cost ?act) - a go-to costs what walking from where @self stands to where it ends does,
; nothing where he does not know where that is.
(define-func act-walk-cost (?act)
  (cond (case (eq ?act.label go-to) (walk-cost ?act.target))
        (else 0.0)))

(define-func walk-cost (?dest)
  (bind (tolerate (distance @self ?dest)) ?metres)
  (flip (unknown ?metres) 0.0 (* (walk-cost-per-metre) ?metres)))

; (act-awkwardness ?act) - hailing a man he is not talking with, who has just taken leave of him and
; is not hailing him, costs what hailing him again so soon does (rehail-awkwardness, funcs/talk.mc).
(define-func act-awkwardness (?act)
  (cond (case (eq ?act.label hail) (awkwardness-with ?act.target))
        (else 0.0)))

(define-func awkwardness-with (?partner)
  (cond (case (not (is-object ?partner)) 0.0)
        (case (not (is-a ?partner [k human])) 0.0)
        (case (in-same-talk @self ?partner) 0.0)
        (case (hailed-by ?partner) 0.0)
        (else (awkwardness-now ?partner))))

(define-func act-kind-utility (?act)
  (* (kind-band-utility) (strain-bands)): ?strain
  (+ (cond (case (or (construed-as ?act [k social-act]) (talk-approach ?act)) (social-act-utility)) (else 0.0))
     (cond (case (construed-as ?act [k toil-act]) (toil-act-utility)) (else 0.0))
     (cond (case (construed-as ?act [k rest-act]) ?strain) (else 0.0))
     (cond (case (construed-as ?act [k play-act]) (play-act-utility)) (else 0.0))
     (cond (case (construed-as ?act [k devotion-act]) (devotion-act-utility)) (else 0.0))
     (cond (case (construed-as ?act [k exertion-act]) (- 0.0 ?strain)) (else 0.0))
     (cond (case (construed-as ?act [k pain-act]) (- 0.0 (pain-act-utility))) (else 0.0))
     (cond (case (and (enjoyed-act ?act) (distressed)) (mood-repair-utility)) (else 0.0))))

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
  (+ (* (kind-disposition-utility) (- ?enthusiasm ?withdrawal))
     (* (kind-band-utility) (company-bands))))

(define-func toil-act-utility ()
  (any {@self industriousness ?industriousness=0.5})
  (- (* (kind-disposition-utility) (trait-pull ?industriousness))
     (* (kind-band-utility) (strain-bands))))

(define-func play-act-utility ()
  (any {@self openness ?openness=0.5})
  (any {@self enthusiasm ?enthusiasm=0.5})
  (+ (* (kind-disposition-utility) (trait-pull (* 0.5 (+ ?openness ?enthusiasm))))
     (* (kind-band-utility) (tedium-bands))))

(define-func devotion-act-utility ()
  (any {@self devoutness ?devoutness=0.5})
  (* (kind-disposition-utility) (trait-pull ?devoutness)))

(define-func enjoyed-act (?act)
  (construed-as ?act [k social-act] [k play-act] [k sensual-act] [k rest-act] [k devotion-act]))

(define-func distressed ()
  (substantial (any {@self emotion [k grief|distress|fear|shame|guilt]})))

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
  (- (* ?sign (stance ?x warmth) (warmth-utility))
     (* (stance ?x dread) (dread-utility))))
