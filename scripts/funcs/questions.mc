; THE QUESTIONS - every question a pack asks, each a function defined once and named as-is by every
; pack line that asks it, its holes the args (description plan, Forms: FORMS DESCRIBE, QUESTIONS ARE
; FUNCTIONS). A relation's label names its question; a value within one meaning is an arg - a tense as
; a rider list ((/pres), (/past), (/ever)), an emotion, a token, a kind. The pack unwinds each to the
; search it makes; in the corpus each runs as a function. The witness questions are in witness.mc.

; A name is asked of a man or a thing, never of a place: a place's name is in its address, and no place
; bears a name belief either question could find.
(define-func what-name (?who ?tense)
  (any {?who /(riders ?tense) name}).target)

(define-func what-full-name (?name)
  (any {?name name >?name}).target)

; What ?who meant by the then, there, he, she or it ?token.
(define-func what-meant (?who ?token)
  (any {?who means ?token ?}))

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
  (any <what-home ?who ?tense>))

; When ?occasion is held: an occasion, or a description of one (<occasion-at ..>).
(define-func when-held (?occasion)
  (any <when ?occasion>))

(define-func when-born (?who)
  (any {?who /pres birth-date}).target)

(define-func how-old (?who)
  (any {?who /pres age}).target)

(define-func is-in-condition (?who ?condition)
  (prob {?who /pres condition ?condition}))

(define-func when-died (?who)
  (any {?who /pres death-date}).target)

(define-func is-interested-in (?who ?interest)
  (prob {?who /pres interest ?interest}))

(define-func what-nationality (?who)
  (any {?who /pres nationality}).target)

(define-func what-class (?who)
  (any {?who /pres class-situation}).target)

(define-func is-married (?who ?tense)
  (prob {?who /(riders ?tense) spouse ?}))

(define-func has-children (?who)
  (prob {?who /pres child ?}))

(define-func what-studied (?who)
  (any {?who /ever study ?}).target)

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
  (any {?who /ever serve ?}).target)

(define-func what-job (?who)
  (any {?who /pres job}).target)

(define-func what-interests (?who)
  (any {?who /pres interest}).target)

(define-func who-employs (?who ?tense)
  (any {?who /(riders ?tense) job.org}).target)

(define-func was-employed (?who ?tense)
  (prob {?who /(riders ?tense) job ?}))

; Whether ?debtor owes ?creditor; either may be anyone (?).
(define-func owes (?debtor ?creditor)
  (prob {?debtor /pres owe ?creditor}))

(define-func who-owed (?debtor)
  (o /known {?debtor /pres owe @o}))

(define-func who-owes (?creditor)
  (o /known {@o /pres owe ?creditor}))

; Where ?who is wont to be: a place of the kind ?kind, in the part of the day ?part; either may be any (?).
(define-func where-frequents (?who ?kind ?part)
  (any {?who /pres frequent ?kind ?part}).target)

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
  (prob {?who /pres acquaintance ?whom}))

(define-func who-trusted (?who)
  (o /known {?who /pres trust @o}))

; How ?who knew ?whom: the bond he held to him, kin or else the closest tie (he was my cousin, a friend);
; with none, whether he knew him at all - a man knows his own acquaintance (flags self-known), so his own "No".
(define-func how-known (?who ?whom)
  (bind (any {?who /ever kinship ?whom}) ?hk-kin)
  (bind (any {?who /ever (flag-labels intimate-partner) ?whom}) ?hk-intimate)
  (bind (any {?who /ever (flag-labels close-to) ?whom}) ?hk-close)
  (bind (any {?who /ever friend ?whom}) ?hk-friend)
  (bind (any {?who /ever relationship ?whom}) ?hk-acquainted)
  (cond (case (substantial ?hk-kin) ?hk-kin)
        (case (substantial ?hk-intimate) ?hk-intimate)
        (case (substantial ?hk-close) ?hk-close)
        (case (substantial ?hk-friend) ?hk-friend)
        (case (substantial ?hk-acquainted) ?hk-acquainted)
        (else (prob {?who /ever acquaintance ?whom}))))

; What ?who thought of ?whom: the stance he holds toward him, as its band says it.
(define-func thought-of (?who ?whom)
  (any {?who /ever like|adore|dislike|detest|admire|revere|disdain|despise|cherish|love|begrudge|wish-ill ?whom}))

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
  (any {?who /pres repute}).target)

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
  (bind (any {? /ever kill ?victim}) ?kill)
  (cond (case (not (is-belief ?kill)) @unknown)
        (case (eq (what-teller ?kill) ?asker) (formulaic /reply only-told-response ?kill))
        (else ?kill.subject)))

(define-func who-suspected (?who)
  (o /known {?who /pres suspect @o}))

(define-func suspects (?who ?whom)
  (prob {?who /pres suspect ?whom}))

(define-func who-friends (?who)
  (o /known {?who /pres friend @o}))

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
  (bind (cond (case (is-object ?man) (any {?man /pres job ?})) (else @nothing)) ?job)
  (bind (cond (case (is-object ?man) (most-notable ?man)) (else @nothing)) ?notable)
  (cond (case (not (is-object ?man)) @unknown)
        (case (substantial ?bond) (relation-description ?bond))
        (case (and (substantial ?job) (is-object ?job.target))
          (bind ?job.target ?post)
          (quote {?man /pres job ?post}))
        (case (substantial ?notable)
          (bind ?notable.label ?label)
          (bind ?notable.target ?value)
          (quote (o {@o /pres ?label ?value})))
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

; What @self tells ?asker of ?asked: the facts of him a description says, his name apart, that he
; volunteers in his voice, in the order such facts are told, as an account a fact a sentence; what
; of it he will say is the vet's (formulate-utterance). @unknown when he holds none it means, or
; nothing to tell.
(define-func tell-about (?asked ?asker)
  (bind (asked-man ?asked ?asker) ?man)
  (bind [] ?told)
  (if (and (is-object ?man) (is-object ?asker))
      (then
        (for-each ?fact (every {?man ? ? /pres})
          (if (and (describing-label ?fact.label) (neq ?fact.label name))
              (then (bind (concat ?told [?fact]) ?told))))))
  (bind (cond (case (empty ?told) []) (else (volunteered ?man (tell-ordered ?told) (speaker-voice)))) ?said)
  (cond (case (empty ?said) @unknown)
        (else (set-msg-rider (with-sentences (msg /utterable /reply) ?said) /(telling account)))))

; (known-bond-belief ?man ?asker) - the bond belief @self holds of one standing to ?man that ?asker knows
; the holder of: @self first, then ?asker, then a man ?asker is no stranger to. @nothing for none.
(define-func known-bond-belief (?man ?asker)
  (bind @nothing ?best)
  (bind k-no-fixed-point-rank ?best-rank)
  (for-each ?held (every {? ? ?man /pres})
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
  (for-each ?fact (every {?man ? ? /pres})
    (if (and (not (tie-label ?fact.label)) (neq ?fact.label job) (neq ?fact.label name) (has-flag ?fact news-worthy))
        (then (bind (concat ?candidates [?fact]) ?candidates))))
  (cond (case (empty ?candidates) @nothing)
        (else (nth 0 (tell-ordered ?candidates)))))

; (held-name-or-unknown ?man) - the name @self holds ?man by now, else @unknown.
(define-func held-name-or-unknown (?man)
  (bind (any {?man /pres name ?}) ?named)
  (cond (case (substantial ?named) ?named.target)
        (else @unknown)))
