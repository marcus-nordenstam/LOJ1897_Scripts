; ----------------------------------------------------------------------------
; friendship - seating a friendship for a test as a mind comes to hold one: by the feelings, never by
; the bond. A seated friend is liked, and talked with a day ago; a seated close friend is also adored,
; cared for and trusted. The friend and close-friend classifiers (thinks/classify/) mint the bonds at
; his next think. The gauntlets, the dialogue scripts and the dialogue harness's seating (seat-bond)
; use it.
; ----------------------------------------------------------------------------

; What a seated friendship is felt as on warmth: enough for like at once.
(define-const k-seated-friend-warmth-felt 1.5)

; What a seated close friendship is felt as besides: adore, cherish and trust at once.
(define-const k-seated-close-warmth-felt 3.5)

(define-const k-seated-close-care-felt 2.0)

(define-const k-seated-close-trust-felt 2.0)

; How long ago a seated friendship's shared talk was.
(define-const k-seated-friend-talk-days 1)

; (debug-seat-talk ?talk ?other ?when) - @self and ?other hold their parts in ?talk from ?when (now, or the
; instant a setup-as-of around it stands at), entered as any talk is: ?other's hail of him and his taking
; it up, each a memory of that instant alone - an act implanted open would overlap whatever he has done
; since - and the part of each begun by them. @self's part.
(define-func debug-seat-talk (?talk ?other ?when)
  (bind ?hail (begin-belief {?other hail @self /succ /(i ?when ?when)}))
  (bind ?take-up (begin-belief {@self take-up ?other /succ /(i ?when ?when)}))
  (begin-belief {?talk participant ?other /(caused-by ?hail)})
  (begin-belief {?talk participant @self /(caused-by ?take-up)}))

; (debug-befriend ?other) - @self likes ?other, and talked with him a day ago: the whole past talk.
(define-func debug-befriend (?other)
  (feel-stance ?other warmth k-seated-friend-warmth-felt)
  (bind ?talked (- (time seconds) (seconds k-seated-friend-talk-days d)))
  (setup-as-of ?talked
    (bind ?talk (o /invent talk))
    (debug-seat-talk ?talk ?other ?talked)
    (end-belief {?talk participant ?other})
    (end-belief {?talk participant @self})))

; (debug-befriend-closely ?other) - @self adores, cherishes and trusts ?other, and talked with him a day
; ago.
(define-func debug-befriend-closely (?other)
  (debug-befriend ?other)
  (feel-stance ?other warmth k-seated-close-warmth-felt)
  (feel-stance ?other care k-seated-close-care-felt)
  (feel-stance ?other trust k-seated-close-trust-felt))

; (seat-bond ?bond ?person) - @self comes to hold ?person in the bond ?bond, as the dialogue harness
; seats the player in a tie group and a gauntlet seats its cast: a friend or a close friend by the
; feelings it is held for; any other bond as itself, with what the history behind it left in him
; (seed-bond-history, funcs/life-seeds.mc). The bond's belief, or nothing for a friend.
(define-func seat-bond (?bond ?person)
  (cond
    (case (eq ?bond friend) (debug-befriend ?person))
    (case (eq ?bond close-friend) (debug-befriend-closely ?person))
    (else
      (begin-belief {@self ?bond ?person}): ?sb-seated
      (seed-bond-history ?person ?sb-seated)
      ?sb-seated)))

; A TALK IS A SHARED EPISODE: as @self leaves it (clear-participant, funcs/talk.mc), each man he
; exchanged lines with in it - each said one to the other, or to the talk - warms him, the more the
; better they fit (fit), and to a friend it is care as well. A talk in which that man said a line
; against him is no pleasant episode with him; what the line was felt as is the reactions'
; (reflexes/reactions-reflex.mc). Read off the talk's log while the talk still holds it.

; What one agreeable talk with a man is felt as on warmth, at a neutral fit.
(define-const k-talk-warmth-felt 0.5)

; The share of a talk's warmth a friend's welfare gains as care.
(define-const k-friend-care-share 0.5)

; (feel-talk ?talk ?part) - @self, leaving ?talk, feels it with each man he exchanged lines with in it;
; his part in it, ?part, is the cause.
(define-func feel-talk (?talk ?part)
  (bind ?lines (bb-public-read-keys ?talk bbk-line))
  (for-each ?other (talk-participants ?talk)
    (if (and (neq ?other @self) (said-to-in ?lines ?other @self ?talk) (said-to-in ?lines @self ?other ?talk)
             (not (slighted-in ?lines ?other)))
        (then
          (bind ?felt (* k-talk-warmth-felt (/ (+ 1.0 (fit ?other)) 2.0)))
          (feel-stance ?other warmth ?felt ?part)
          (if (substantial (any {@self friend ?other}))
              (then (feel-stance ?other care (* k-friend-care-share ?felt) ?part)))))))

; (said-to-in ?lines ?speaker ?listener ?talk) - one of the logged ?lines is ?speaker's, to ?listener or
; to ?talk.
(define-func said-to-in (?lines ?speaker ?listener ?talk)
  (bind ?said @false)
  (for-each ?line ?lines
    (if (and (eq ?line.subject ?speaker) (or (eq ?line.auxiliary ?listener) (eq ?line.auxiliary ?talk)))
        (then (bind ?said @true) (break))))
  ?said)

; (slighted-in ?lines ?other) - one of the logged ?lines is ?other's, said against @self.
(define-func slighted-in (?lines ?other)
  (bind ?slighted @false)
  (for-each ?line ?lines
    (if (and (eq ?line.subject ?other) (act-against ?line))
        (then (bind ?slighted @true) (break))))
  ?slighted)

; (fit ?other) - how well ?other fits @self, -1..1, from what @self perceives of him: the mean, over
; what he knows of it, of their class, their interests and values in common, and each conduct of his
; against @self's own. 0 when he knows none of it.
(define-func fit (?other)
  (bind ?terms (concat (class-fit ?other) (shared-fit ?other interest) (shared-fit ?other value)
                       (conduct-fits ?other)))
  (bind ?sum 0.0)
  (for-each ?term ?terms (bind ?sum (+ ?sum ?term)))
  (if (> (count ?terms) 0)
      (then (/ ?sum (+ /float (count ?terms) 0)))
      (else 0.0)))

; (class-fit ?other) - 1 when ?other's class is @self's, -1 when not, @nothing when either is unknown.
(define-func class-fit (?other)
  (any /most-substantial {@self class-situation ?mine=@nothing})
  (any /most-substantial {?other class-situation ?theirs=@nothing})
  (cond (case (or (unsubstantial ?mine) (unsubstantial ?theirs)) @nothing)
        (case (= ?mine ?theirs) 1.0)
        (else -1.0)))

; (shared-fit ?other ?label) - of ?other's known ?label beliefs (interest, value), how many @self
; shares, from -1 (none) to 1 (all); @nothing when he knows none.
(define-func shared-fit (?other ?label)
  (bind ?known 0)
  (bind ?shared 0)
  (for-each ?his (every {?other ?label ?})
    (bind ?known (+ ?known 1))
    (if (substantial (any {@self ?label ?his.target}))
        (then (bind ?shared (+ ?shared 1)))))
  (if (> ?known 0)
      (then (- (* 2.0 (/ (+ /float ?shared 0) (+ /float ?known 0))) 1.0))
      (else @nothing)))

; (conduct-fits ?other) - for each conduct of ?other's @self has judged (standing.mc's conduct-stance
; rows), how near it is to his own, 1 alike to -1 opposite.
(define-func conduct-fits (?other)
  (bind ?fits (concat))
  (for-each-row conduct-stance /(dim ?dim)
    (bind ?theirs (band-virtue ?other ?dim @nothing))
    (if (substantial ?theirs)
        (then (bind ?fits (concat ?fits (- 1.0 (* 2.0 (difference ?theirs (band-virtue @self ?dim k-unknown-band-virtue)))))))))
  ?fits)

; (talked-within ?other ?days) - the last talk @self knows ?other took part in was one @self took part in
; too, and it ended no more than ?days ago, or he is in it now. Read off that last talk alone: a man
; talks with his household many times a day, past what one search may list.
(define-func talked-within (?other ?days)
  (bind ?talked @false)
  (if (substantial (any <ever-in-talk ? ?other>))
      (then
        (any /most-substantial {?his participant ?other /ever /most-recent})
        (bind ?talk ?his)
        (bind ?talked (substantial (any <ever-in-talk ?talk @self (where (<= (elapsed /days @o) ?days))>:@o)))))
  ?talked)

; (in-contact-within ?other ?days) - @self has dealt with ?other within ?days: a talk both took part
; in - every line one says to the other is said in one - or a letter of ?other's he read. Seeing him
; pass is none.
(define-func in-contact-within (?other ?days)
  (or (talked-within ?other ?days) (read-from-within ?other ?days)))

; (read-from-within ?other ?days) - @self read a paper ?other wrote no more than ?days ago.
(define-func read-from-within (?other ?days)
  (bind ?read @false)
  (for-each ?authored (every {? author ?other})
    (bind ?reading (any /most-substantial {@self READ ?authored.subject /succ /ever}))
    (if (and (is-belief ?reading) (<= (elapsed /days ?reading) ?days)) (then (bind ?read @true) (break))))
  ?read)

; (averse-to ?other) - @self is angry at ?other or fears him, or dislikes, detests, despises, wishes him
; ill or dreads him: he starts nothing social with him, and turns his hail down (answer-hail-driver.mc).
(define-func averse-to (?other)
  (or (> (sum-over ?e {@self emotion anger|fear ?other} (emotion-intensity ?e)) k-felt-floor)
      (substantial (any {@self dislike-feeling|despise|wish-ill|dread|terror ?other}))))

; (org-of-job ?job) - the org the job ?job is held at, as @self holds it, or @nothing.
(define-func org-of-job (?job)
  (bind ?oj-org (any /most-substantial {?job org ?}))
  (flip (is-belief ?oj-org) ?oj-org.target @nothing))

; (shared-places) - the places @self shares with men he knows, each with them, as [place men] pairs:
; his home, with those he holds living there; the workplace of the org he works for, with those he
; holds working for it; the place of each club or society he belongs to, with those he holds its
; members.
(define-func shared-places ()
  (bind ?sp-shared (concat))
  (bind ?sp-home (any /most-substantial {@self home ?}))
  (if (is-belief ?sp-home)
      (then
        (bind ?sp-housemates (concat))
        (for-each ?sp-lives (every {? home ?sp-home.target})
          (bind ?sp-housemates (concat ?sp-housemates [?sp-lives.subject])))
        (bind ?sp-shared (concat ?sp-shared [[?sp-home.target ?sp-housemates]]))))
  (bind ?sp-org (org-of-job (pick (any /most-substantial {@self job ?job}) /(substantial-pick ?job))))
  (bind ?sp-work (any /most-substantial {?sp-org workplace ?}))
  (if (is-belief ?sp-work)
      (then
        (bind ?sp-staff (concat))
        (for-each ?sp-held (every {? job ?})
          (if (eq (org-of-job ?sp-held.target) ?sp-org)
              (then (bind ?sp-staff (concat ?sp-staff [?sp-held.subject])))))
        (bind ?sp-shared (concat ?sp-shared [[?sp-work.target ?sp-staff]]))))
  (for-each ?sp-member (every {@self member-of ?})
    (bind ?sp-club (any /most-substantial {?sp-member.target workplace ?}))
    (if (is-belief ?sp-club)
        (then
          (bind ?sp-members (concat))
          (for-each ?sp-belongs (every {? member-of ?sp-member.target})
            (bind ?sp-members (concat ?sp-members [?sp-belongs.subject])))
          (bind ?sp-shared (concat ?sp-shared [[?sp-club.target ?sp-members]])))))
  ?sp-shared)
