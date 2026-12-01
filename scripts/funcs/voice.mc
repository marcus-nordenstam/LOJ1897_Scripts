; ----------------------------------------------------------------------------
; voice.mc - the register a speaker takes toward the one she speaks to and the one she speaks
; about, reasoned in her own mind as she says the line and carried on it as its [/reg-des ..],
; [/listener-regard ..] and [/subject-regard ..] riders. How she sounds whatever she means - her personality, her mood - is not reasoned and is
; not here: the language layer reads that off her own self.
; ----------------------------------------------------------------------------

(define-const k-class-deference 1)
(define-const k-owed-deference 1)
(define-const k-closeness-familiarity 2)
(define-const k-formal-deference 1)
(define-const k-deferential-deference 2)

; (voice-line ?msg ?audience) - ?msg as @self says it to ?audience. A broadcast takes no register
; toward a listener; a line to a talk is said as formally as its most deferential participant
; asks, and as nobody's friend.
(define-func voice-line (?msg ?audience)
  (bind (line-subject ?msg) ?subject)
  (cond
    (case (not (is-object ?audience))
      (with-regard ?msg @nothing ?subject))
    (case (is-a ?audience [k talk])
      (with-regard (with-register ?msg (what-formality (talk-deference ?audience)))
                   @nothing ?subject))
    (else
      (with-regard (with-register ?msg
                     (what-formality (deference-toward ?audience))
                     (bond-to ?audience))
                   ?audience ?subject))))

; (line-subject ?msg) - the first one besides @self a sentence of ?msg is about, or @nothing.
(define-func line-subject (?msg)
  (bind @nothing ?subject)
  (for-each ?sentence (msg-content ?msg)
    (if (is-relation ?sentence)
        (then
          (bind ?sentence.subject ?about)
          (if (and (is-object ?about) (neq ?about @self))
              (then (bind ?about ?subject) (break))))))
  ?subject)

(define-func class-rank (?person)
  (cond
    (case {?person class-situation [k upper]} 2)
    (case {?person class-situation [k middle]} 1)
    (case {?person class-situation [k lower]} 0)
    (else -1)))

; (deference-toward ?person) - how far @self defers to ?person: the classes he stands above her,
; and her debt to him, less the familiarity a friend or a closer bond allows.
(define-func deference-toward (?person)
  (bind (class-rank @self) ?own)
  (bind (class-rank ?person) ?theirs)
  (+ (flip (and (>= ?own 0) (>= ?theirs 0)) (* k-class-deference (- ?theirs ?own)) 0)
     (+ (flip (any {@self owe ?person}) k-owed-deference 0)
        (flip (closeness ?person friend+) (- 0 k-closeness-familiarity) 0))))

(define-func talk-deference (?talk)
  (bind @nothing ?most)
  (for-each ?participant (talk-participants ?talk)
    (if (neq ?participant @self)
        (then
          (bind (deference-toward ?participant) ?deference)
          (bind (flip (unsubstantial ?most) ?deference (max ?most ?deference)) ?most))))
  (flip (unsubstantial ?most) 0 ?most))

(define-func what-formality (?deference)
  (cond
    (case (>= ?deference k-deferential-deference) deferential)
    (case (>= ?deference k-formal-deference) formal)
    (case (<= ?deference (- 0 k-deferential-deference)) intimate)
    (case (<= ?deference (- 0 k-formal-deference)) familiar)
    (else @nothing)))

(define-func bond-to (?person)
  (cond
    (case (closeness ?person close_friend+) close)
    (case (closeness ?person friend+) friend)
    (else @nothing)))
