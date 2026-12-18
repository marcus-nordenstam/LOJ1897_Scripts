; ----------------------------------------------------------------------------
; hearing (reflex, react phase) - what a line said to @self makes him feel. construe-speech-reflex.mc
; construes it as the questioning or the telling it is.
;
; A question an officer of the law puts to him makes him anxious of the asker. A question or a statement
; that presses him on a crime of his (pressed-by, funcs/links.mc) makes him fear its discovery: a fear of
; the crime, not of the man, as grave as the crime and as cornered as he is. A
; statement that tells of him what he holds false angers him at its teller. A fact told him that he did
; not hold surprises him, as it tells a misfortune or a crime or as he is tied to whom it is of.
; ----------------------------------------------------------------------------

(define-const k-questioned-anxiety-weight 0.1)

(define-const k-anxiety-hours 1.0)

(define-const k-discovery-fear-weight 0.8)

; The share of the fear of discovery felt with nothing yet cornering him.
(define-const k-uncornered-fear-share 0.5)

(define-const k-discovery-fear-hours 1.0)

(define-const k-told-false-anger-weight 0.4)

(define-const k-told-false-anger-hours 2.0)

; Accused of a crime he did not do, a man is angry at his accuser, and stays so the day.
(define-const k-accused-anger-weight 0.9)

(define-const k-accused-anger-hours 24.0)

(define-const k-news-surprise-weight 0.6)

(define-const k-surprise-hours 0.1)

(reflex {?asker questioning-act @self ?questioning-act}
  (effects (feel-questioned ?asker ?questioning-act)))

(reflex {?teller telling-act @self ?telling-act}
  (effects (feel-told ?teller ?telling-act)))

; (said-to-me ?audience) - a line said to ?audience is said to @self: to him, or to a talk he is in.
(define-func said-to-me (?audience)
  (or (eq ?audience @self)
      (and (is-object ?audience) (is-a ?audience talk) (in-talk @self ?audience))))

; (stir-line ?msg ?own) - the line ?msg stirs what @self feels about each man, place and thing it names,
; and, said by him (?own), about each belief of his it says and what that belief is of.
(define-func stir-line (?msg ?own)
  (for-each ?named (concat (said-persons ?msg) (said-places ?msg) (said-things ?msg))
    (stir-about ?named))
  (if ?own
      (then (for-each ?belief (said-beliefs ?msg)
              (stir-about ?belief)
              (stir-about ?belief.subject)
              (stir-about ?belief.target)))))

; (feel-questioned ?asker ?SAY) - what the question ?asker put to @self in ?SAY makes him feel.
(define-func feel-questioned (?asker ?SAY)
  (if (matches ?asker <a-lawman>)
      (then (feel anxiety ?asker k-questioned-anxiety-weight @false k-anxiety-hours @nothing @nothing @nothing)))
  (fear-discovery (pressed-crime ?SAY) ?asker))

; (graver-crime ?crime ?other) - the graver of the crimes ?crime and ?other, either @nothing for none.
(define-func graver-crime (?crime ?other)
  (cond (case (unsubstantial ?other) ?crime)
        (case (unsubstantial ?crime) ?other)
        (case (> (act-severity ?other) (act-severity ?crime)) ?other)
        (else ?crime)))

; (fear-discovery ?crime ?audience) - @self fears the discovery of his crime ?crime (@nothing for none)
; by those ?audience reaches: as grave as the crime, and as cornered toward them as he is
; (cornered-share).
(define-func fear-discovery (?crime ?audience)
  (if (substantial ?crime)
      (then
        (bind (min (/ (act-severity ?crime) k-gravest-wrong-severity) 1.0) ?gravity)
        (bind (cornered-share [?crime] ?audience) ?cornered)
        (bind (+ k-uncornered-fear-share (* (- 1.0 k-uncornered-fear-share) ?cornered)) ?cornering)
        (feel fear ?crime (* k-discovery-fear-weight ?gravity ?cornering) @false k-discovery-fear-hours
              @nothing @nothing @nothing))))

; (pressed-crime ?line) - the gravest crime of @self's the line ?line presses him on (pressed-by,
; funcs/links.mc), or @nothing.
(define-func pressed-crime (?line)
  (bind @nothing ?pressed)
  (for-each ?crime (crimes-done)
    (if (pressed-by ?line ?crime) (then (bind (graver-crime ?pressed ?crime) ?pressed))))
  ?pressed)

; (feel-told ?teller ?SAY) - what the statement ?SAY ?teller said to @self makes him feel.
(define-func feel-told (?teller ?SAY)
  (fear-discovery (pressed-crime ?SAY) ?teller)
  (cond (case (falsely-accused ?SAY)
          (feel anger ?teller k-accused-anger-weight @false k-accused-anger-hours @nothing @nothing @nothing))
        (case (told-false-of-me ?SAY)
          (feel anger ?teller k-told-false-anger-weight @false k-told-false-anger-hours @nothing @nothing
                @nothing)))
  (feel-news ?SAY @nothing))

; (feel-news ?SAY ?cause) - the fact the statement ?SAY told @self, when he did not hold it, surprises
; him over ?cause: as he hears the line (@nothing, the telling the reflex construes), or as he hears it
; again once he knows what its speaker meant (rehear-line, the line itself).
(define-func feel-news (?SAY ?cause)
  (bind (told-fact ?SAY) ?fact)
  (if (and (is-belief ?fact) (not (knew-of ?fact ?SAY)))
      (then (feel surprise ?fact (* k-news-surprise-weight (news-weight ?fact)) @false k-surprise-hours
                  @nothing ?cause @nothing))))

; (knew-of ?fact ?SAY) -@self knew what the fact ?fact tells before the line ?SAY told it: he held it,
; or it is the death of a man he killed.
(define-func knew-of (?fact ?SAY)
  (or (learned-before ?fact ?SAY)
      (and (death-misfortune ?fact) (killed-by-self ?fact.subject))))

; The tie, by bond-share, below which news of a man is no news to @self: one he is close to.
(define-const k-news-tie-share 0.75)

; (news-weight ?fact) - how much the fact ?fact is news to @self, 0..1: in full when it tells a misfortune
; or a crime, else as closely he is tied to whom it is of (bond-share), when he is close to him.
(define-func news-weight (?fact)
  (bind (flip (or (misfortune ?fact) (crime-act ?fact)) 1.0 0.0) ?weight)
  (for-each ?about [?fact.subject ?fact.target]
    (if (and (is-object ?about) (neq ?about @self))
        (then
          (bind (bond-share @self ?about) ?tie)
          (if (>= ?tie k-news-tie-share) (then (bind (max ?weight ?tie) ?weight))))))
  ?weight)
