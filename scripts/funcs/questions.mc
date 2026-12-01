; THE QUESTIONS - every question a pack asks, each a function defined once and named as-is by every
; pack line that asks it, its holes the args (description plan, Forms: FORMS DESCRIBE, QUESTIONS ARE
; FUNCTIONS). A relation's label names its question; a value within one meaning is an arg - a tense as
; a rider list ([/pres], [/past], [/ever]), an emotion, a token, a kind. The pack unwinds each to the
; search it makes; in the corpus each runs as a function. The witness questions are in witness.mc.

(define-func what-name (?who ?tense)
  (any {?who /riders ?tense name}).target)

(define-func what-full-name (?name)
  (any {?name name >?name}).target)

; What ?who meant by the then, there, he, she or it ?token.
(define-func what-meant (?who ?token)
  (any {?who means ?token ?}))

; Who ?who holds ?relation to: a bond the REL word class names, kin or not (mother, spouse, fiancee).
(define-func who-related (?who ?relation ?tense)
  (o /known {?who /riders ?tense ?relation @o}))

(define-func who-all-related (?who ?relation ?tense)
  (every {?who /riders ?tense ?relation ?}).target)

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
  (prob {?who /riders ?tense spouse ?}))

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

(define-func who-employs (?who ?tense)
  (any {?who /riders ?tense job.org}).target)

(define-func was-employed (?who ?tense)
  (prob {?who /riders ?tense job ?}))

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
  (prob {?who /pres honesty [k good]}))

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

; How ?who knew ?whom: the bond he held to him, kin or other (he was my cousin, an acquaintance).
(define-func how-known (?who ?whom)
  (flip (substantial (any {?who /ever (group-labels [k kin-group]) ?whom}))
        (any {?who /ever (group-labels [k kin-group]) ?whom})
        (any {?who /ever (closeness-labels acquaintance-closeness) ?whom})))

; What ?who thought of ?whom: the stance he holds toward him, as its band says it.
(define-func thought-of (?who ?whom)
  (any {?who /ever like|adore|dislike|detest|admire|revere|disdain|despise|cherish|love|begrudge|hate ?whom}))

(define-func fancies (?who ?whom)
  (prob {?who /pres fancy ?whom}))

(define-func who-fancied (?who)
  (o /known {?who /pres fancy @o}))

(define-func is-betrothed (?who ?tense)
  (prob {?who /riders ?tense fiancee ?}))

(define-func who-betrothed (?who)
  (o /known {?who /pres fiancee @o}))

(define-func has-lover (?who)
  (prob {?who /pres lover ?}))

(define-func loves (?who ?whom ?tense)
  (prob {?who /riders ?tense love ?whom}))

; Whether ?who feels ?emotion about ?about (?, anything).
(define-func feels (?who ?emotion ?about ?tense)
  (prob <feeling ?who ?emotion ?about ?tense>))

(define-func what-repute (?who)
  (any {?who /pres repute}).target)

(define-func is-respectable (?who)
  (prob {?who /pres repute [k exemplary|respectable]}))

(define-func stole (?who ?whom)
  (prob {?who /ever steal ?whom}))

(define-func killed (?who ?whom)
  (prob {?who /ever kill ?whom}))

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
  (every {?who wear ? ? /during ?when}).target)

(define-func what-worn-now (?who)
  (every {?who /pres wear ?}).target)

(define-func what-worn-on (?who ?part ?when)
  (every {?who wear ? ?part /during ?when}).target)

(define-func was-wearing (?who ?article ?when)
  (prob {?who wear ?article ? /during ?when}))

; More about ?kind: what the asker probes.
(define-func probe-about (?kind)
  (formulaic [] probe ?kind))
