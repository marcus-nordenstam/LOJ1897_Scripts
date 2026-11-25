; ----------------------------------------------------------------------------
; act-utility (define-func /act-utility) - what an act is to @self: its reward less its cost, in
; utility value units, one signed number.
;
; The engine asks it at every selection, in @self's own mind, of each act that competes - an act no
; task of his stands above - with ?act the proposed act. It moves the act's value within its band and
; never across it; one it takes to the floor or below is dropped, unless it is an obligation or
; above, or it runs uninterruptable. A sub-act rides its activity's utility and is never asked.
;
; WHAT AND WHOM IT INVOLVES (act-involves-utility): everyone and everything the act names - its target
; and its auxiliary, a talk by the others in it - and the kind each thing is. His warmth toward one
; rewards an act with him and his dislike costs it; on an act done AGAINST him (construed as a wrong
; done him) it counts the other way. Dread costs either way.
; ----------------------------------------------------------------------------

; What a full measure of warmth (or dislike), and of dread, is worth to an act.
(define-macro warmth-utility () 300.0)
(define-macro dread-utility ()  300.0)

(define-func /act-utility act-utility (?act)
  (act-involves-utility ?act))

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
