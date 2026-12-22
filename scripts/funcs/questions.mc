; THE QUESTIONS - every question a pack asks, each a function defined once and named as-is by every
; pack line that asks it, its holes the args (description plan, Forms: FORMS DESCRIBE, QUESTIONS ARE
; FUNCTIONS). A relation's label names its question; a value within one meaning is an arg - a tense as
; a rider list ((/pres), (/past), (/ever)), an emotion, a token, a kind. The pack unwinds each to the
; search it makes; in the corpus each runs as a function. The witness questions are in witness.mc.

; A name is asked of a man or a thing, never of a place: a place's name is in its address, and no place
; bears a name belief either question could find.
(define-func what-name (?who ?tense)
  (any /most-substantial {?who /(riders ?tense) name}).target)

(define-func what-full-name (?name)
  (any /most-substantial {?name name >?name}).target)

; What ?who meant by the then, there, he, she or it ?token.
(define-func what-meant (?who ?token)
  (any /most-substantial {?who means ?token ?}))

; Which of ?one and ?other a man meant, asked of a he or she that could be either - ?meant, what he meant
; by it, {<him> means @he ?}: the two he may have meant.
(define-func which-meant (?meant ?one ?other)
  (bind [?one ?other] ?wm-either)
  ?wm-either)

; Who ?who holds ?relation to: a bond the REL word class names, kin or not (mother, spouse, fiancee).
(define-func who-related (?who ?relation ?tense)
  (o /known {?who /(riders ?tense) ?relation @o}))

(define-func who-all-related (?who ?relation ?tense)
  (every {?who /(riders ?tense) ?relation ?}).target)

(define-func where-home (?who ?tense)
  (any /most-substantial <what-home ?who ?tense>))

; When ?occasion is held: an occasion, or a description of one (<occasion-at ..>).
(define-func when-held (?occasion)
  (any /most-substantial <when ?occasion>))

(define-func when-born (?who)
  (any /most-substantial {?who /pres birth-date}).target)

(define-func how-old (?who)
  (any /most-substantial {?who /pres age}).target)

(define-func is-in-condition (?who ?condition)
  (prob {?who /pres condition ?condition}))

(define-func when-died (?who)
  (any /most-substantial {?who /pres death-date}).target)

(define-func is-interested-in (?who ?interest)
  (prob {?who /pres interest ?interest}))

(define-func what-nationality (?who)
  (any /most-substantial {?who /pres nationality}).target)

(define-func what-class (?who)
  (any /most-substantial {?who /pres class-situation}).target)

(define-func is-married (?who ?tense)
  (prob {?who /(riders ?tense) spouse ?}))

(define-func has-children (?who)
  (prob {?who /pres child ?}))

(define-func what-studied (?who)
  (any /most-substantial {?who /ever study ?}).target)

(define-func was-schooled (?who)
  (prob {?who /ever study ?}))

(define-func was-apprenticed (?who)
  (prob {?who /ever master ?}))

(define-func who-master (?who)
  (o /known {?who /ever master @o}))

; The skills ?who holds at one of ?levels, or at any (?).
(define-func what-skills (?who ?levels)
  (every {?who /pres skill-level ? ?levels}).target)

(define-func is-skilled-in (?who ?skill ?levels)
  (prob {?who /pres skill-level ?skill ?levels}))

(define-func did-serve (?who)
  (prob {?who /ever serve ?}))

(define-func what-service (?who)
  (any /most-substantial {?who /ever serve ?}).target)

; (what-job ?who) - ?who's job, as @self holds: his present one, else the one he had - a dead man's.
(define-func what-job (?who)
  (cond (case (substantial (any {?who /pres job})) (any /most-substantial {?who /pres job}).target)
        (else (any /most-substantial {?who /ever job}).target)))

(define-func what-interests (?who)
  (any /most-substantial {?who /pres interest}).target)

(define-func who-employs (?who ?tense)
  (any /most-substantial {?who /(riders ?tense) job.org}).target)

(define-func was-employed (?who ?tense)
  (prob {?who /(riders ?tense) job ?}))

; (owes ?debtor ?creditor) and (owed ?debtor ?creditor) - whether ?debtor owes ?creditor, and whether he ever did, a
; dead man's debt; either may be anyone (?).
(define-func owes (?debtor ?creditor)
  (prob {?debtor /pres owe ?creditor}))

(define-func owed (?debtor ?creditor)
  (prob {?debtor /ever owe ?creditor}))

; (who-owed ?debtor) and (who-owes ?creditor) - whom ?debtor owes or ever owed, and who owes or ever owed ?creditor,
; as @self holds.
(define-func who-owed (?debtor)
  (o /known {?debtor /ever owe @o}))

(define-func who-owes (?creditor)
  (o /known {@o /ever owe ?creditor}))

; Where ?who is wont to be: a place of the kind ?kind, in the part of the day ?part; either may be any (?).
(define-func where-frequents (?who ?kind ?part)
  (any /most-substantial {?who /pres frequent ?kind ?part}).target)

(define-func is-member (?who ?org)
  (prob {?who /pres member-of ?org}))

(define-func what-memberships (?who)
  (every {?who /pres member-of ?}).target)

(define-func trusts (?who ?whom)
  (prob {?who /pres trust ?whom}))

(define-func is-honest (?who)
  (prob {?who /pres honesty good}))

(define-func distrusts (?who ?whom)
  (prob {?who /pres distrust ?whom}))

(define-func likes (?who ?whom)
  (prob {?who /pres like ?whom}))

(define-func dislikes (?who ?whom)
  (prob {?who /pres dislike ?whom}))

(define-func admires (?who ?whom)
  (prob {?who /pres admire ?whom}))

(define-func despises (?who ?whom)
  (prob {?who /pres despise ?whom}))

(define-func relies-on (?who ?whom)
  (prob {?who /pres rely ?whom}))

(define-func is-friend-of (?who ?whom)
  (prob {?who /pres friend ?whom}))

(define-func is-acquainted (?who ?whom)
  (prob {?who /ever acquaintance ?whom}))

(define-func who-trusted (?who)
  (o /known {?who /pres trust @o}))

; How ?who knew ?whom: the bond he held to him, kin or else the closest tie (he was my cousin, a friend);
; with none, whether he knew him at all - a man knows his own acquaintance (flags self-known), so his own "No".
(define-func how-known (?who ?whom)
  (bind (any /most-substantial {?who /ever kinship ?whom}) ?hk-kin)
  (bind (any /most-substantial {?who /ever (flag-labels intimate-partner) ?whom}) ?hk-intimate)
  (bind (any /most-substantial <ever-close ?who ?whom>:@o) ?hk-close)
  (bind (any /most-substantial {?who /ever friend ?whom}) ?hk-friend)
  (bind (any /most-substantial {?who /ever relationship ?whom}) ?hk-acquainted)
  (cond (case (substantial ?hk-kin) ?hk-kin)
        (case (substantial ?hk-intimate) ?hk-intimate)
        (case (substantial ?hk-close) ?hk-close)
        (case (substantial ?hk-friend) ?hk-friend)
        (case (substantial ?hk-acquainted) ?hk-acquainted)
        (else (prob <ever-acquainted ?who ?whom>))))

; (knew ?who ?whom) - whether ?who knew ?whom, a yes or a no: any bond how-known finds is a yes, else whether he held
; him an acquaintance - of his own acquaintance a man knows, so his own "No".
(define-func knew (?who ?whom)
  (bind (how-known ?who ?whom) ?k-how)
  (cond (case (is-belief ?k-how) @true)
        (else ?k-how)))

; What ?who thought of ?whom: the stance he holds toward him, as its band says it.
(define-func thought-of (?who ?whom)
  (any /most-substantial {?who /ever like|adore|dislike|detest|admire|revere|disdain|despise|cherish|love|begrudge|wish-ill ?whom}))

(define-func fancies (?who ?whom)
  (prob {?who /pres fancy ?whom}))

(define-func who-fancied (?who)
  (o /known {?who /pres fancy @o}))

(define-func is-betrothed (?who ?tense)
  (prob {?who /(riders ?tense) fiancee ?}))

(define-func who-betrothed (?who)
  (o /known {?who /pres fiancee @o}))

(define-func has-lover (?who)
  (prob {?who /pres lover ?}))

(define-func loves (?who ?whom ?tense)
  (prob {?who /(riders ?tense) love ?whom}))

; Whether ?who feels ?emotion about ?about (?, anything).
(define-func feels (?who ?emotion ?about ?tense)
  (prob <feeling ?who ?emotion ?about ?tense>))

(define-func what-repute (?who)
  (any /most-substantial {?who /pres repute}).target)

(define-func is-respectable (?who)
  (prob {?who /pres repute exemplary|respectable}))

(define-func stole (?who ?whom)
  (prob {?who /ever steal ?whom}))

(define-func who-works-as (?who ?job)
  (o /known human {@o /pres job (o ?job)}))

(define-func wrote (?who ?doc)
  (prob {?who /ever WRITE ?doc}))

(define-func who-wrote (?doc)
  (o /known {@o /ever WRITE ?doc}))

(define-func killed (?who ?whom)
  (prob {?who /ever kill ?whom}))

; (who-killed ?asker ?whom) - "who killed Walter Pike?": the man @self holds killed ?whom, or, when ?asker
; himself told him, only that: "Only what you told me: that Thomas Baker killed him."
(define-func who-killed (?asker ?whom)
  (bind (asked-man ?whom ?asker) ?man)
  (bind (cond (case (is-object ?man) ?man) (else ?whom)) ?victim)
  (bind (any /most-substantial {? /ever kill ?victim}) ?kill)
  (cond (case (not (is-belief ?kill)) @unknown)
        (case (eq (what-teller ?kill) ?asker) (formulaic /reply only-told-response ?kill))
        (else ?kill.subject)))

(define-func who-suspected (?who)
  (o /known {?who /pres suspect @o}))

(define-func suspects (?who ?whom)
  (prob {?who /pres suspect ?whom}))

; (who-friends ?who) - a friend of ?who's, as @self holds: one ?who holds his friend, or one who holds him his;
; @unknown for none.
(define-func who-friends (?who)
  (any /most-substantial {?who /ever friend ?wf-his})
  (any /most-substantial {?wf-theirs /ever friend ?who})
  (cond (case (substantial ?wf-his) ?wf-his)
        (case (substantial ?wf-theirs) ?wf-theirs)
        (else @unknown)))

(define-func which-school (?who)
  (o /known {?who /ever study ? @o}))

; Who was at ?where during ?when, besides ?besides: ?where a place, or where someone was then
; (<whereabouts ..>).
(define-func who-was-there (?where ?when ?besides)
  (every <who-there ?where ?when ?besides>))

(define-func what-worn (?who ?when)
  (every {?who wear ? ? /(during ?when)}).target)

(define-func what-worn-now (?who)
  (every {?who /pres wear ?}).target)

(define-func what-worn-on (?who ?part ?when)
  (every {?who wear ? ?part /(during ?when)}).target)

(define-func was-wearing (?who ?article ?when)
  (prob {?who wear ?article ? /(during ?when)}))

; Whether the door or window ?barrier stood open during ?when, or stands open now when ?when is
; @nothing.
(define-func was-open (?barrier ?when)
  (flip (substantial ?when)
        (prob {?barrier opening-status ajar /(during ?when)})
        (prob {?barrier /pres opening-status ajar})))

; Whether any of the doors or windows of ?kind out of ?place stood open during ?when (now, for
; @nothing), of the ones @self has met: yes when he saw one open, no when he saw every one shut.
(define-func any-open (?place ?kind ?when)
  (bind @false ?open)
  (for-each ?barrier (spatial ?place exits ?kind)
    (bind (was-open ?barrier ?when) ?seen)
    (cond (case (eq ?seen @true) (bind @true ?open) (break))
          (case (and (neq ?seen @false) (eq ?open @false)) (bind ?seen ?open))))
  ?open)

; More about ?kind: what the asker probes.
(define-func probe-about (?kind)
  (formulaic probe ?kind))

; THE QUESTIONS OF A MAN, asked by his name or of the man himself: each gives what is true of him, and
; the line that says it describes whom it names as the speaker voices it (funcs/describe.mc).

; (asked-man ?asked ?asker) - the one ?asked means to @self: the man himself, or the one he holds by the
; name ?asker said; @fail when he holds none.
(define-func asked-man (?asked ?asker)
  (cond (case (is-object ?asked) ?asked)
        (else (named-held ?asked ?asker))))

; Which one ?asked means: asked by a name, what tells him from the others of it @self holds - a relation
; he alone of them stands in to a fixed point; asked of one @self holds, his name. @unknown when it means
; none he holds, or nothing tells him apart.
(define-func which (?asked ?asker)
  (bind (asked-man ?asked ?asker) ?one)
  (cond (case (not (is-object ?one)) @unknown)
        (case (is-object ?asked) (held-name-or-unknown ?one))
        (else (told-apart ?one ?asker))))

; (told-apart ?one ?asker) - what tells ?one from the others of his name @self holds, said to ?asker: the
; relation he alone of them stands in to a fixed point; @unknown when none does.
(define-func told-apart (?one ?asker)
  (bind (identifying-belief ?one @nothing ?asker (concat [?one] (unsettled-namesakes ?one))) ?held)
  (cond (case (substantial ?held) (relation-description ?held))
        (else @unknown)))

; Who ?asked is, introduced: a bond he stands in to @self, ?asker, or a man ?asker is no stranger to - "my
; son"; else his job - "a clerk at Smithfield's"; else the state he is best known for. @unknown when @self
; holds none it means, or nothing of him but the name.
(define-func who-is (?asked ?asker)
  (bind (asked-man ?asked ?asker) ?man)
  (bind (cond (case (is-object ?man) (known-bond-belief ?man ?asker)) (else @nothing)) ?bond)
  (bind (cond (case (is-object ?man) (any /most-substantial <holds-job ?man ?>:@o)) (else @nothing)) ?job)
  (bind (cond (case (is-object ?man) (most-notable ?man)) (else @nothing)) ?notable)
  (cond (case (not (is-object ?man)) @unknown)
        (case (substantial ?bond) (relation-description ?bond))
        (case (and (substantial ?job) (is-object ?job.target))
          (bind ?job.target ?post)
          {?man /pres job ?post})
        (case (substantial ?notable)
          (bind ?notable.label ?label)
          (bind ?notable.target ?value)
          '(o {@o /pres ?label ?value}))
        (else @unknown)))

; (self-introduction ?name ?job) - "who are you?": @self says who he is: his name ?name, its first part
; with it, and the job ?job he holds - "The name's Elias. Elias Pirouet. Lamplighter at Port Christie.";
; the line identifying him by that name. @unknown when he holds no name of his own.
(define-func self-introduction (?name ?job)
  (bind (formulaic own-name (name-part /first ?name) ?name) ?si-named)
  (bind (flip (substantial ?job) ?job.target @nothing) ?si-post)
  (cond (case (unsubstantial ?name) @unknown)
        (case (unsubstantial ?si-post)
              (set-msg-rider (formulaic self-introduction ?si-named) /(identifies @self ?name)))
        (else (set-msg-rider (formulaic self-introduction ?si-named (formulaic own-job ?si-post))
                             /(identifies @self ?name)))))

; What @self tells ?asker of ?asked: his name said back, then his own bond to the man, the closest (how-known), unless
; ?by-bond - the
; asker named the man by it, "tell me about your friend" - then the facts of him a description says, his name apart -
; those he holds now, else those he held, a dead man's - that he volunteers in his voice, in the order such facts are told, as an account a fact a sentence; what
; of it he will say is the vet's (formulate-utterance). @unknown when he holds none it means, or
; nothing to tell.
(define-func tell-about (?asked ?asker ?by-bond)
  (bind (asked-man ?asked ?asker) ?man)
  (bind [] ?told)
  (if (and (is-object ?man) (is-object ?asker))
      (then
        (bind (describing-facts ?man (/pres)) ?told)
        (if (empty ?told) (then (bind (describing-facts ?man (/ever)) ?told)))))
  (bind (cond (case (empty ?told) []) (else (volunteered ?man (tell-ordered ?told) (speaker-voice)))) ?said)
  (if (and (is-object ?man) (not ?by-bond) (is-belief (how-known @self ?man)))
      (then (bind (concat [(how-known @self ?man)] ?said) ?said)))
  (bind (cond (case (is-object ?man) (any /most-substantial <ever-named ?man ?>:@o)) (else @nothing)) ?ta-named)
  (if (and (not (empty ?said)) (not ?by-bond) (is-belief ?ta-named))
      (then (bind (concat [(formulaic name-echo ?ta-named.target)] ?said) ?said)))
  (cond (case (empty ?said) @unknown)
        (else (set-msg-rider (with-sentences (msg /utterable /reply) ?said) /(telling account)))))

; (describing-facts ?man ?tense) - the facts of ?man @self holds in ?tense that a description says, his name and his
; ties to @self apart.
(define-func describing-facts (?man ?tense)
  (bind [] ?df-told)
  (for-each ?df-fact (every {?man /(riders ?tense) ? ?})
    (bind (cond (case (is-object ?df-fact.target) (eq ?df-fact.target @self)) (else @false)) ?df-to-self)
    (if (and (describing-label ?df-fact.label) (neq ?df-fact.label name) (not ?df-to-self))
        (then (bind (concat ?df-told [?df-fact]) ?df-told))))
  ?df-told)

; (known-bond-belief ?man ?asker) - the bond belief @self holds of one standing to ?man that ?asker knows
; the holder of: @self first, then ?asker, then a man ?asker is no stranger to. @nothing for none.
(define-func known-bond-belief (?man ?asker)
  (bind @nothing ?best)
  (bind k-no-fixed-point-rank ?best-rank)
  (for-each ?held (every <holds-now ? ? ?man>:@o)
    (bind ?held.subject ?holder)
    (bind (fixed-point-rank ?holder ?asker) ?rank)
    (if (and (< ?rank ?best-rank)
             (tie-label ?held.label)
             (or (< ?rank k-named-fixed-point-rank)
                 (substantial (any {?holder relationship ?asker}))
                 (substantial (any {?asker relationship ?holder}))))
        (then (bind ?held ?best) (bind ?rank ?best-rank))))
  ?best)

; (most-notable ?man) - the news-worthy state of ?man told first, a bond, his job and his name apart; @nothing
; for none.
(define-func most-notable (?man)
  (bind [] ?candidates)
  (for-each ?fact (every <holds-now ?man ? ?>:@o)
    (if (and (not (tie-label ?fact.label)) (neq ?fact.label job) (neq ?fact.label name) (has-flag ?fact news-worthy))
        (then (bind (concat ?candidates [?fact]) ?candidates))))
  (cond (case (empty ?candidates) @nothing)
        (else (nth 0 (tell-ordered ?candidates)))))

; (held-name-or-unknown ?man) - the name @self holds ?man by now, else @unknown.
(define-func held-name-or-unknown (?man)
  (any /most-substantial {?man /pres name ?named})
  (cond (case (substantial ?named) ?named)
        (else @unknown)))

; ----------------------------------------------------------------------------
; A MAN AND HIS TROUBLES, as a detective asks after the dead: who knew him, who bore him ill will or had reason to
; harm him, whether he was in trouble, threatened, meaning to leave and why, and his games of cards - each read from
; what @self holds.
; ----------------------------------------------------------------------------

; (liked ?who ?whom) - ?who liked ?whom, as @self holds: any warm stance.
(define-func liked (?who ?whom)
  (prob {?who /ever like|adore|admire|revere|cherish|love ?whom}))

; (who-knew ?whom) - one @self holds knew ?whom: a tie of any kind, else an acquaintance; @unknown for none.
(define-func who-knew (?whom)
  (any /most-substantial {?wk-tied /ever relationship ?whom})
  (cond (case (substantial ?wk-tied) ?wk-tied)
        (case (substantial (any /most-substantial {?wk-acquainted /ever acquaintance ?whom})) ?wk-acquainted)
        (else @unknown)))

; (bore-ill-will ?whom) and (who-bore-ill-will ?whom) - whether anyone @self holds disliked ?whom, and who.
(define-func bore-ill-will (?whom)
  (prob {? /ever dislike|detest|despise|disdain|begrudge|wish-ill ?whom}))

(define-func who-bore-ill-will (?whom)
  (any /most-substantial {?wbi-stance /ever dislike|detest|despise|disdain|begrudge|wish-ill ?whom})
  (cond (case (substantial ?wbi-stance) ?wbi-stance)
        (else @unknown)))

; (who-against ?whom) - one @self holds had reason to harm ?whom: who set him terms, who he owed, who bore him ill
; will; @unknown for none.
(define-func who-against (?whom)
  (any /most-substantial {?wa-terms /ever terms ?whom})
  (any /most-substantial {?whom /ever owe ?wa-debt})
  (cond (case (substantial ?wa-terms) ?wa-terms)
        (case (substantial ?wa-debt) ?wa-debt)
        (else (who-bore-ill-will ?whom))))

; (had-reason-against ?whom) - whether anyone @self holds had reason to harm ?whom; @unknown when he holds none.
(define-func had-reason-against (?whom)
  (flip (substantial (who-against ?whom)) @true @unknown))

; (in-trouble ?who) - ?who owed money or lived under another's terms, as @self holds; @unknown when he holds neither.
(define-func in-trouble (?who)
  (flip (substantial (his-trouble ?who)) @true @unknown))

; (his-trouble ?who) - the trouble ?who was in, as @self holds it: the terms set him, else his debt; @unknown for
; none.
(define-func his-trouble (?who)
  (bind (any /most-substantial {? /ever terms ?who}) ?ht-trouble)
  (if (unsubstantial ?ht-trouble) (then (bind (any /most-substantial {?who /ever owe ?}) ?ht-trouble)))
  (cond (case (substantial ?ht-trouble) ?ht-trouble)
        (else @unknown)))

; (threatened ?whom) and (who-threatened ?whom) - whether anyone set ?whom terms, and who.
(define-func threatened (?whom)
  (prob {? /ever terms ?whom}))

(define-func who-threatened (?whom)
  (any /most-substantial {?wt-terms /ever terms ?whom})
  (cond (case (substantial ?wt-terms) ?wt-terms)
        (else @unknown)))

; (feared ?who ?whom) and (who-feared ?who) - whether ?who feared ?whom (anyone, ?), and whom, as @self holds.
(define-func feared (?who ?whom)
  (prob {?who /ever emotion fear ?whom}))

(define-func who-feared (?who)
  (any /most-substantial {?who /ever emotion fear ?wf-fear})
  (cond (case (substantial ?wf-fear) ?wf-fear)
        (else @unknown)))

; (meant-to-leave ?who) - ?who meant to leave the island, as @self holds.
(define-func meant-to-leave (?who)
  (prob {?who /ever intent {?who emigrate}}))

; (why-leaving ?who) - why ?who meant to leave, as @self holds: what his intent to was caused by; @unknown when he
; holds no cause, or no such intent.
(define-func why-leaving (?who)
  (bind (any /most-substantial {?who /ever intent {?who emigrate}}) ?wl-intent)
  (cond (case (unsubstantial ?wl-intent) @unknown)
        (case (is-belief (caused-by ?wl-intent {? /ever ? ?})) (caused-by ?wl-intent {? /ever ? ?}))
        (else @unknown)))

; (gambled ?who) - ?who played at a game of chance, as @self holds; of himself he knows, and none is a no.
(define-func gambled (?who)
  (cond (case (eq ?who @self) (substantial (any {@self /ever PLAY-GAME})))
        (else (prob {?who /ever PLAY-GAME}))))

; (a-game-of ?who) - a game of ?who's @self holds; @nothing for none.
(define-func a-game-of (?who)
  (any /most-substantial <ever-played ?who>:@o))

; (same-game ?game ?other) - ?other is another man's game at the same table: under way while ?game was.
(define-func same-game (?game ?other)
  (and (neq ?other.subject ?game.subject)
       (<= (start-time ?other) (end-time ?game))
       (>= (end-time ?other) (start-time ?game))))

; (where-gambled ?who) - where ?who played at a game of chance, as @self holds; @unknown for nowhere he holds.
(define-func where-gambled (?who)
  (bind (a-game-of ?who) ?wg-game)
  (bind (cond (case (substantial ?wg-game) (place-of ?wg-game)) (else @nothing)) ?wg-place)
  (cond (case (substantial ?wg-place) ?wg-place)
        (else @unknown)))

; (who-played-with ?who) - the men @self holds played at the same table as ?who: one, or a list of them; @unknown for
; none.
(define-func who-played-with (?who)
  (bind (a-game-of ?who) ?wpw-game)
  (bind [] ?wpw-men)
  (if (substantial ?wpw-game)
      (then (for-each ?wpw-other (every <ever-played ?>:@o)
              (if (same-game ?wpw-game ?wpw-other) (then (bind (concat ?wpw-men [?wpw-other.subject]) ?wpw-men))))))
  (cond (case (empty ?wpw-men) @unknown)
        (case (= (count ?wpw-men) 1) (nth 0 ?wpw-men))
        (else ?wpw-men)))

(define-func played-with (?who ?whom)
  (bind (a-game-of ?who) ?pw-game)
  (bind @false ?pw-with)
  (if (substantial ?pw-game)
      (then (bind (substantial (any <ever-played ?whom (where (same-game ?pw-game @o))>:@o)) ?pw-with)))
  ?pw-with)

; (how-much-owed ?who) - how much ?who owed, as @self holds; @unknown when he holds no sum.
(define-func how-much-owed (?who)
  (any /most-substantial {?who /ever owe ? ?hmo-debt})
  (cond (case (unsubstantial ?hmo-debt) @unknown)
        (case (substantial ?hmo-debt) ?hmo-debt)
        (else @unknown)))

; (where-bound ?who) - where ?who meant to go when he left the island, as @self holds; @unknown for nowhere he holds.
(define-func where-bound (?who)
  (any /most-substantial {?who /ever intent {?who emigrate ?wb-where}})
  (flip (substantial ?wb-where) ?wb-where @unknown))

; (bore-ill-will-to ?who ?whom) - ?who disliked ?whom, as @self holds.
(define-func bore-ill-will-to (?who ?whom)
  (prob {?who /ever dislike|detest|despise|disdain|begrudge|wish-ill ?whom}))

; (whose ?thing) - who owned ?thing, as @self holds: its owner, else the one he holds owned a thing of its kind;
; @unknown for none.
(define-func whose (?thing)
  (any /most-substantial {?wh-owner /ever own ?thing})
  (cond (case (substantial ?wh-owner) ?wh-owner)
        (else (bind (owning-its-kind ? ?thing) ?wh-kin-owning)
              (flip (substantial ?wh-kin-owning) ?wh-kin-owning.subject @unknown))))

; (owned-by ?thing ?who) - ?who owned ?thing, or a thing of its kind, as @self holds; @unknown when he holds neither.
(define-func owned-by (?thing ?who)
  (cond (case (substantial (any {?who /ever own ?thing})) @true)
        (case (substantial (owning-its-kind ?who ?thing)) @true)
        (else @unknown)))

; (owning-its-kind ?who ?thing) - @self's belief that ?who (any man, ?) owned a thing of ?thing's kind; @nothing for
; none.
(define-func owning-its-kind (?who ?thing)
  (pick (bind (any /most-substantial {?who /ever own ?} (where (and (is-object @o.target) (eq (kind @o.target) (kind ?thing)))))
              ?oik-owning)
        /(substantial-pick ?oik-owning) /(else-pick @nothing)))

; (why-has ?who ?thing) - why ?who had ?thing, as @self holds: a steamer ticket, for he meant to leave the island;
; @unknown for anything else.
(define-func why-has (?who ?thing)
  (cond (case (is-a ?thing ferry-ticket) (why-leaving ?who))
        (else @unknown)))

; (lost-at-cards ?who) - ?who owes a debt a game he played caused, as @self holds.
(define-func lost-at-cards (?who)
  (flip (substantial (any {?who /ever owe ?} (where (is-belief (caused-by @o {?who PLAY-GAME /ever})))))
        @true @unknown))
