; The lamplighter, told of the town as it stands (funcs/casting.mc): a quarter of an hour ago a townsman
; came along a way to light a street lamp up another that meets it. Where the two meet he saw a man come out
; of the other way and go off, then went up it and came on a dead man lying by the lamp. The dead man is a
; stranger to him or an acquaintance. Seven of the town play in it, each at home but the two: the
; man who lit the lamp, the killer, his victim, the woman who broke off with the killer, the two who played cards
; with him and his victim, and the victim's friend. What they are, have and are called is the town's. The story
; adds only what the crime left: the body, the pickaxe, the letters, the ticket and the memories.

(define-const k-lamplighter-walk-began-min 15)

(define-const k-lamplighter-killed-min 14)

(define-const k-lamplighter-walk-ended-min 10)

(define-const k-lamplighter-entered-min 10.5)

(define-const k-lamplighter-lit-min 9)

(define-const k-lamplighter-sighting-min 13)

(define-const k-lamplighter-turned-min 12.5)

(define-const k-lamplighter-man-gone-min 12)

(define-const k-lamplighter-found-min 8)

; (lamplighter-minutes-ago ?minutes) - the instant ?minutes before now.
(define-func (lamplighter-minutes-ago ?minutes)
  (- (time seconds) (seconds ?minutes min)))

; How many of the killer's prints the pickaxe carries.
(define-const k-lamplighter-killer-prints 3)

; (lamplighter-days-ago ?days) - the instant ?days before now.
(define-func (lamplighter-days-ago ?days)
  (- (time seconds) (seconds ?days d)))

; How far from the lamp the body, the threat and the ticket may lie.
(define-const k-lamplighter-litter-off-m 1.5)

; How far up its way from where another meets it the lamp may stand: out of his sight from there, and near
; enough to have walked to since.
(define-const k-lamplighter-lamp-from-m 20.0)
(define-const k-lamplighter-lamp-to-m 150.0)

; What the killer demanded of his victim, in coins, and how long before the night he wrote it.
(define-const k-lamplighter-threat-coins 20)
(define-const k-lamplighter-threat-written-days 3)

; How long ago the killer wrote the letter to his former fiancee that he never sent.
(define-const k-lamplighter-unsent-written-days 12)

; How long ago the killer and his fiancee were engaged, and how long ago she broke it off.
(define-const k-lamplighter-engaged-days 500)
(define-const k-lamplighter-jilted-days 150)

; How long before the night the victim lost to the killer at cards in the pub, owing him since, and how long
; the game went on.
(define-const k-lamplighter-game-days 40)
(define-const k-lamplighter-game-min 90)

; How long before the night the victim told his friend what he owed.
(define-const k-lamplighter-told-friend-days 10)

; How long before the night the victim meant to leave the island rather than pay, and how long after it his
; steamer sails.
(define-const k-lamplighter-leaving-days 2)
(define-const k-lamplighter-sailing-days 1)

; (lamplighter-days-hence ?days) - the instant ?days after now.
(define-func (lamplighter-days-hence ?days)
  (+ (time seconds) (seconds ?days d)))

; (lamplighter-meeting ?way ?lamp) - a way that meets ?way, from where the street lamp ?lamp up it is near enough to
; have been walked to and too far to see by; @nothing when none is.
(define-func (lamplighter-meeting ?way ?lamp)
  (bind ?found @nothing)
  (for-each ?lm-other (ways-joined-to ?way)
    (distance ?lamp ?lm-other): ?lm-off
    (if (and (> ?lm-off k-lamplighter-lamp-from-m) (< ?lm-off k-lamplighter-lamp-to-m))
        (then (bind ?found ?lm-other) (break))))
  ?found)

; (lamplighter-lamps) - the street lamps the dead man could lie by.
(define-func (lamplighter-lamps)
  (bind ?found [])
  (for-each ?ll-way (ways-met-by 1)
    (for-each ?ll-lamp (lamps-along ?ll-way)
      (if (substantial (lamplighter-meeting ?ll-way ?ll-lamp))
          (then (bind ?found (concat ?found ?ll-lamp))))))
  ?found)

; How much a man must feel for others to go and tell of a dead man he came on.
(define-const k-lamplighter-compassion 0.5)

; (lamplighter-finders) - the men who would tell of it.
(define-func (lamplighter-finders)
  (bind ?found [])
  (for-each ?lf-man (townspeople male)
    (if (>= (attr ?lf-man compassion) k-lamplighter-compassion)
        (then (bind ?found (concat ?found ?lf-man)))))
  ?found)

; (lamplighter-supplied) - what the story needs of the town; whether the town has it all.
(define-func (lamplighter-supplied)
  (story-needs 6 (townspeople male) "men")
  (story-needs 1 (lamplighter-finders) "men who would tell of a dead man they came on")
  (story-needs 2 (townspeople female) "women")
  (story-needs 2 (ways-met-by 1) "ways that meet")
  (story-needs 1 (lamplighter-lamps) "street lamps up a way that another meets, 20 to 150 m from there")
  (story-needs 1 (env-entities pub-building) "pubs")
  (story-supplied))

; (lamplighter-places) - where it happened: the lamp, the way it stands along (`passage`), the way that meets it
; (`street`), the building nearest where they meet (`corner`), and the pub the card game was played in.
(define-func (lamplighter-places)
  (cast-from-town lamp (lamplighter-lamps)): ?lp-lamp
  (story-cast passage (nearest-of (ways-met-by 1) ?lp-lamp)): ?lp-passage
  (story-cast street (lamplighter-meeting ?lp-passage ?lp-lamp)): ?lp-street
  (story-cast corner (nearest-to-both (env-entities building) ?lp-street ?lp-passage))
  (story-cast pub (nearest-of (env-entities pub-building) ?lp-lamp)))

; (lamplighter-people) - the seven of the town it happened to.
(define-func (lamplighter-people)
  (cast-from-town lamplighter (lamplighter-finders)): ?lpe-lamplighter
  (dress-for-work ?lpe-lamplighter lamplighter)
  (cast-from-town killer (townspeople male)): ?lpe-killer
  (cast-from-town victim (townspeople male))
  (cast-from-town gambler (townspeople male))
  (cast-from-town fellow-gambler (townspeople male))
  (cast-from-town victim-friend (townspeople male))
  (cast-from-town former-fiancee (those-of-another-home (townspeople female) ?lpe-killer)))

; (lamplighter-engagement ?who ?other) - in ?who's mind, ?who and ?other became engaged, and ?who knows ?other
; by name; the bond.
(define-func (lamplighter-engagement ?who ?other)
  (observe /omniscient ?other): ?le-other
  (begin-belief {?le-other name (attr ?other name)})
  (story-as-of (lamplighter-days-ago k-lamplighter-engaged-days)
    (seat-bond fiancee ?le-other)))

; (lamplighter-jilted) - the killer and the woman were engaged until she broke it off: her bond to him ended with
; it, while his to her holds on, as a jilted man's does (drivers/jilt-driver.mc). Each knows the other by name, and
; she knows where he lives.
(define-func (lamplighter-jilted)
  (story-cast killer): ?lj-killer
  (story-cast former-fiancee): ?lj-her
  (home-of ?lj-killer): ?lj-world-home
  (enter-mind ?lj-killer)
  (lamplighter-engagement ?lj-killer ?lj-her)
  (exit-mind)
  (enter-mind ?lj-her)
  (lamplighter-engagement ?lj-her ?lj-killer): ?lj-bond
  (observe /omniscient ?lj-killer): ?lj-him
  (begin-belief {?lj-him home (observe ?lj-world-home)})
  (story-as-of (lamplighter-days-ago k-lamplighter-jilted-days)
    (story-implant-act {@self break-off ?lj-him} (lamplighter-days-ago k-lamplighter-jilted-days) /succ)
    (end-belief ?lj-bond))
  (exit-mind))

; (lamplighter-wrote ?writer ?letter ?written) - ?writer remembers writing ?letter at ?written.
(define-func (lamplighter-wrote ?writer ?letter ?written)
  (enter-mind ?writer)
  (observe /omniscient ?letter): ?lw-letter
  (story-as-of ?written
    (story-implant-act {@self WRITE ?lw-letter} ?written /succ))
  (exit-mind))

; (lamplighter-letter ?kind ?spot ?writer ?said ?written) - a letter of ?kind lying at ?spot, ?said written on it in
; ?writer's hand at ?written and addressed as ?said's riders give; he remembers writing it. The letter.
(define-func (lamplighter-letter ?kind ?spot ?writer ?said ?written)
  (create-entity ?kind ?spot): ?ll-letter
  (set-writing ?ll-letter (pen-by ?writer ?said (date ?written)))
  (tolerate (msg-rider ?said /addressee)): ?ll-to
  (if (substantial ?ll-to) (then (set-attr ?ll-letter addressee ?ll-to)))
  (lamplighter-wrote ?writer ?ll-letter ?written)
  ?ll-letter)

; (lamplighter-desk-spot ?kind ?home) - where a thing of ?kind is left lying in ?home: on a table of it, else on
; the floor of the room he stands in at home.
(define-func (lamplighter-desk-spot ?kind ?home)
  (bind ?lds-table @nothing)
  (for-each ?lds-room (spatial ?home rooms /env)
    (for-each ?lds-each (spatial ?lds-room contents table /env)
      (if (unsubstantial ?lds-table) (then (bind ?lds-table ?lds-each)))))
  (cond (case (substantial ?lds-table) (find-spot ?kind /(on-top-of ?lds-table)))
        (else (find-spot ?kind /(on-floor-of (stand-room ?home @nothing))))))

; (lamplighter-unsent-letter) - the letter the killer wrote his former fiancee and never sent, lying in his home:
; "Dear <her>, I still miss you.", signed with his name.
(define-func (lamplighter-unsent-letter)
  (story-cast killer): ?lu-killer
  (attr (story-cast former-fiancee) name): ?lu-to
  (attr ?lu-killer name): ?lu-from
  (msg /written {@i /pres emotion pining @you} /(addressee ?lu-to) /(author ?lu-from)): ?lu-said
  (lamplighter-letter letter (lamplighter-desk-spot letter (home-of (story-cast killer))) ?lu-killer ?lu-said
                      (lamplighter-days-ago k-lamplighter-unsent-written-days)))

; (lamplighter-threat-written) - when the killer wrote his threat.
(define-func (lamplighter-threat-written)
  (lamplighter-days-ago k-lamplighter-threat-written-days))

; (lamplighter-threat-due) - when the threat falls due: the day of the night the victim dies.
(define-func (lamplighter-threat-due)
  (day-interval (time seconds)))

; (lamplighter-threat-window) - the time the threat gave the victim to pay in.
(define-func (lamplighter-threat-window)
  (between (lamplighter-threat-written) (lamplighter-threat-due)))

; (lamplighter-beside ?kind) - where a thing of ?kind lies beside the dead man, on the way, by its lamp.
(define-func (lamplighter-beside ?kind)
  (find-spot ?kind /(on-floor-of (spatial (story-cast lamp) space /env)) /(near (story-cast victim))
             /(around (story-cast passage)) /(min-m 0.0) /(max-m k-lamplighter-litter-off-m)))

; (lamplighter-threat) - the unsigned, unaddressed letter the killer wrote his victim, lying beside the dead man: he
; will kill him unless he pays him by the night he dies.
(define-func (lamplighter-threat)
  (lamplighter-threat-written): ?lth-written
  (lamplighter-threat-due): ?lth-due
  (lamplighter-threat-window): ?lth-window
  (msg /written {@i terms @you (consequence -{@you pay @i <a-coin-pile k-lamplighter-threat-coins> /succ
                                                      /(during ?lth-window)}
                                            {@i kill @you} ?lth-due)}): ?lth-said
  (lamplighter-letter threat-letter (lamplighter-beside threat-letter) (story-cast killer) ?lth-said ?lth-written))

; (lamplighter-printed) - the police have the prints of every man in the scene under his own name.
(define-func (lamplighter-printed)
  (set-attr (story-cast lamplighter) printed-at (time seconds))
  (set-attr (story-cast killer) printed-at (time seconds))
  (set-attr (story-cast victim) printed-at (time seconds)))

; (lamplighter-pickaxe ?dead) - the murder weapon, a world thing the player can examine: a pickaxe stuck in
; the back of the dead man ?dead, gripped by his back, with the killer's prints on it.
(define-func (lamplighter-pickaxe ?dead)
  (create-entity pickaxe (spatial ?dead bounds /env)): ?lp-pickaxe
  (spatial-write ?lp-pickaxe gripped-by (spatial ?dead back /env) /env)
  (repeat k-lamplighter-killer-prints
    (add-attr-item ?lp-pickaxe fingerprints (story-cast killer)))
  ?lp-pickaxe)

; (lamplighter-dead) - the victim lies dead on the way by its lamp, stabbed before the man was seen coming out of it.
; A way has no box or floor of its own, so the search is on the ground of its lamp, banded to the way.
(define-func (lamplighter-dead)
  (story-cast victim): ?ld-victim
  (relocate ?ld-victim (find-spot ?ld-victim /(on-floor-of (spatial (story-cast lamp) space /env))
                                  /(near (story-cast lamp)) /(around (story-cast passage)) /(min-m 0.0)
                                  /(max-m k-lamplighter-litter-off-m)))
  (set-attr ?ld-victim death-cause stabbing)
  (story-as-of (lamplighter-minutes-ago k-lamplighter-killed-min) (die ?ld-victim))
  ?ld-victim)

; How far off ?street a building on it stands at most.
(define-const k-lamplighter-on-street-at-most-m 20.0)

; (lamplighter-went-by) - the building the man went off toward: of those on the street, the nearest to the corner
; but the corner's own; @nothing when there is none.
(define-func (lamplighter-went-by)
  (story-cast corner): ?lwb-corner
  (bind ?others [])
  (for-each ?lwb-each (env-entities building)
    (if (and (neq ?lwb-each ?lwb-corner)
             (< (distance ?lwb-each (story-cast street)) k-lamplighter-on-street-at-most-m))
        (then (bind ?others (concat ?others ?lwb-each)))))
  (nearest-of ?others ?lwb-corner))

; (lamplighter-night ?named) - the finder's quarter of an hour, in his own mind: his walk along the street to the
; way, the man he saw come out of it in the dim light, as tall as the killer is and with his gait, and go off
; along the street until he lost sight of him, the lamp he lit, and the dead man he came on by it - an
; acquaintance he likes when ?named holds, else a man he does not know. The pickaxe he saw in the dead man's
; back is the one stuck there (lamplighter-pickaxe).
(define-func (lamplighter-night ?named)
  (lamplighter-dead): ?ln-victim
  (lamplighter-pickaxe ?ln-victim): ?ln-weapon
  (lamplighter-threat): ?ln-threat
  (for-each ?ln-piece [?ln-weapon ?ln-threat] (add-attr-item ?ln-victim crime-evidence ?ln-piece))
  (attr (story-cast victim-friend) name): ?ln-friend-name
  (attr (story-cast killer) height): ?ln-height
  (attr (story-cast killer) gait): ?ln-gait
  (job-of ?ln-victim): ?ln-job
  (lamplighter-went-by): ?ln-world-toward
  (nearest-of (env-entities building) (story-cast lamp)): ?ln-world-near
  (enter-mind (story-cast lamplighter))
  (observe (story-cast street)): ?ln-street
  (observe (story-cast passage)): ?ln-passage
  (observe (story-cast corner)): ?ln-corner
  (observe (story-cast lamp)): ?ln-lamp
  (observe ?ln-weapon): ?ln-pickaxe
  (observe ?ln-world-near): ?ln-near
  (observe /omniscient ?ln-victim): ?ln-dead
  (if ?named
      (then (begin-belief {?ln-dead name (attr ?ln-victim name)})
            (knows-job ?ln-dead ?ln-job)
            (seed-stance ?ln-dead like)
            (begin-belief {?ln-dead friend (lamplighter-named-only ?ln-friend-name)})))
  (bind ?ln-man (o /invent human))
  (story-as-of (lamplighter-minutes-ago k-lamplighter-sighting-min)
    (story-seen {?ln-passage light-level dim})
    (story-seen {?ln-man gender male})
    (story-seen {?ln-man height ?ln-height})
    (if (neq ?ln-gait steady) (then (story-seen {?ln-man gait ?ln-gait /likely}))))
  (story-as-of (lamplighter-minutes-ago k-lamplighter-lit-min)
    (story-implant-act {@self LIGHT ?ln-lamp /(at ?ln-passage)}
                       (lamplighter-minutes-ago k-lamplighter-lit-min) /succ)): ?ln-lit
  (story-as-of (lamplighter-minutes-ago k-lamplighter-walk-ended-min)
    (story-implant-act {@self go-to ?ln-passage @nothing /(at ?ln-street)}
                       (lamplighter-minutes-ago k-lamplighter-walk-began-min) /succ)): ?ln-going
  (add-causes ?ln-going ?ln-lit)
  (story-as-of (lamplighter-minutes-ago k-lamplighter-walk-ended-min)
    (story-implant-act {@self WALK ?ln-passage /(at ?ln-street)}
                       (lamplighter-minutes-ago k-lamplighter-entered-min) /succ)): ?ln-entering
  (add-causes ?ln-entering ?ln-going)
  (story-as-of (lamplighter-minutes-ago k-lamplighter-sighting-min)
    (story-seen {?ln-man WALK ?ln-street /(at ?ln-passage)} ?ln-corner)): ?ln-out
  (story-as-of (lamplighter-minutes-ago k-lamplighter-turned-min)
    (end-belief ?ln-out))
  (if (substantial ?ln-world-toward)
      (then
        (observe ?ln-world-toward): ?ln-toward
        (story-as-of (lamplighter-minutes-ago k-lamplighter-turned-min)
          (story-seen {?ln-man WALK ?ln-toward /(at ?ln-street)} ?ln-corner)): ?ln-off
        (story-as-of (lamplighter-minutes-ago k-lamplighter-man-gone-min)
          (end-belief ?ln-off))))
  (story-as-of (lamplighter-minutes-ago k-lamplighter-found-min)
    (story-seen {?ln-dead condition dead})
    (story-seen {?ln-dead lie-in (o /invent blood)})
    (story-seen {?ln-pickaxe stuck-in ?ln-dead back})
    (story-seen {?ln-dead near ?ln-near})
    (story-implant-act {@self DISCOVER ?ln-dead /(at ?ln-passage)}
                       (lamplighter-minutes-ago k-lamplighter-found-min) /succ))
  (exit-mind))

; THE MOTIVE (GrymEngine docs/case_accusation_plan.md, section 3), as the designed crime sim would have left it:
; forty days ago the victim lost to the killer at cards in the pub, before two men who played with them, and has
; owed him since; three days ago the killer wrote him that he would kill him unless he paid by tonight; two days
; ago the victim, rather than pay, meant to leave the island, and holds a ticket on tomorrow's steamer; tonight
; the killer carried out his terms. The two card players hold the debt they saw made; the victim's friend holds it
; as the victim told it him.

; (lamplighter-knows-by-name ?other) - @self knows the world one ?other by face and by name; his own of him.
(define-func (lamplighter-knows-by-name ?other)
  (observe /omniscient ?other): ?lkn-other
  (begin-belief {?lkn-other name (attr ?other name)})
  ?lkn-other)

; (lamplighter-game-began) - when the card game began.
(define-func (lamplighter-game-began)
  (lamplighter-days-ago k-lamplighter-game-days))

; (lamplighter-game-ended) - when the card game ended.
(define-func (lamplighter-game-ended)
  (+ (lamplighter-game-began) (seconds k-lamplighter-game-min min)))

; (lamplighter-card-game ?pub) - @self played cards in ?pub, his own of the pub, for the game's length; his memory
; of the game.
(define-func (lamplighter-card-game ?pub)
  (lamplighter-game-began): ?lcg-began
  (story-as-of (lamplighter-game-ended)
    (story-implant-act {@self PLAY-GAME /(at ?pub)} ?lcg-began /succ)))

; (lamplighter-saw-play ?man ?pub) - @self saw ?man, his own of him, play cards beside him in ?pub for the game's
; length; the sight.
(define-func (lamplighter-saw-play ?man ?pub)
  (lamplighter-game-ended): ?lsp-ended
  (story-as-of (lamplighter-game-began)
    (story-seen {?man PLAY-GAME /(at ?pub)} ?pub)): ?lsp-seen
  (story-as-of ?lsp-ended (end-belief ?lsp-seen))
  ?lsp-seen)

; (lamplighter-debtor) - the victim lost to the killer at cards in the pub and owes him since; he holds the
; killer's terms as he read them, and, rather than pay, means to leave the island.
(define-func (lamplighter-debtor)
  (lamplighter-threat-due): ?ldr-due
  (lamplighter-threat-window): ?ldr-window
  (enter-mind (story-cast victim))
  (lamplighter-knows-by-name (story-cast killer)): ?ldr-creditor
  (observe (story-cast pub)): ?ldr-pub
  (lamplighter-card-game ?ldr-pub): ?ldr-lost
  (story-as-of (lamplighter-game-ended)
    (begin-belief {@self owe ?ldr-creditor})): ?ldr-debt
  (add-causes ?ldr-debt ?ldr-lost)
  (story-as-of (lamplighter-threat-written)
    (begin-belief {?ldr-creditor terms @self
                   (consequence -{@self pay ?ldr-creditor <a-coin-pile k-lamplighter-threat-coins> /succ
                                        /(during ?ldr-window)}
                                {?ldr-creditor kill @self} ?ldr-due)})): ?ldr-terms
  (story-as-of (lamplighter-days-ago k-lamplighter-leaving-days)
    (begin-belief {@self intent {@self emigrate}})): ?ldr-leaving
  (add-causes ?ldr-leaving ?ldr-terms)
  (exit-mind))

; (lamplighter-card-player ?player ?other) - ?player played cards in the pub with the victim, the killer and the
; other card player ?other, knows them all by face and name, the victim and the killer acquaintances from the table,
; and holds that the victim owes the killer, as he saw him lose to him.
(define-func (lamplighter-card-player ?player ?other)
  (enter-mind ?player)
  (lamplighter-knows-by-name (story-cast victim)): ?lcp-debtor
  (lamplighter-knows-by-name (story-cast killer)): ?lcp-creditor
  (seat-bond acquaintance ?lcp-debtor)
  (seat-bond acquaintance ?lcp-creditor)
  (observe (story-cast pub)): ?lcp-pub
  (lamplighter-card-game ?lcp-pub)
  (lamplighter-saw-play ?lcp-debtor ?lcp-pub): ?lcp-lost
  (lamplighter-saw-play ?lcp-creditor ?lcp-pub)
  (lamplighter-saw-play (lamplighter-knows-by-name ?other) ?lcp-pub)
  (story-as-of (lamplighter-game-ended)
    (begin-belief {?lcp-debtor owe ?lcp-creditor})): ?lcp-debt
  (add-causes ?lcp-debt ?lcp-lost)
  (lamplighter-regular ?lcp-debtor ?lcp-pub)
  (lamplighter-regular ?lcp-creditor ?lcp-pub)
  (exit-mind))

; (lamplighter-regular ?man ?pub) - in @self's mind, ?man, whom he has seen at the tables of ?pub night after night,
; is keen on cards, goes there of an evening, and is reckless with his money: what the habit tally and the prudence
; classifier would have made of the games he saw him play.
(define-func (lamplighter-regular ?man ?pub)
  (begin-belief {?man interest gaming})
  (begin-belief {?man frequent ?pub evening})
  (begin-belief {?man prudence lax}))

; (lamplighter-named-only ?name) - one @self knows of only by his name ?name, read off the world man before @self's
; mind is entered.
(define-func (lamplighter-named-only ?name)
  (o /invent human ?name))

; (lamplighter-friend) - the victim's friend, whom the victim told what he did and what he meant to do:
; forty days back he played cards in the pub with the killer and the two card players, men the friend knows only by
; name, and lost to the killer, whom he owes since; two days back, rather than pay, he meant to leave the island, and
; had bought his passage.
(define-func (lamplighter-friend)
  (attr (story-cast killer) name): ?lf-creditor-name
  (attr (story-cast gambler) name): ?lf-gambler-name
  (attr (story-cast fellow-gambler) name): ?lf-fellow-name
  (job-of (story-cast victim)): ?lf-job
  (enter-mind (story-cast victim-friend))
  (lamplighter-knows-by-name (story-cast victim)): ?lf-debtor
  (seat-bond friend ?lf-debtor)
  (knows-job ?lf-debtor ?lf-job)
  (lamplighter-named-only ?lf-creditor-name): ?lf-creditor
  (observe (story-cast pub)): ?lf-pub
  (story-as-of (lamplighter-game-began)
    (begin-belief {?lf-debtor PLAY-GAME /(at ?lf-pub)}): ?lf-lost
    (for-each ?lf-player [?lf-creditor (lamplighter-named-only ?lf-gambler-name)
                          (lamplighter-named-only ?lf-fellow-name)]
      (begin-belief {?lf-player PLAY-GAME /(at ?lf-pub)})))
  (story-as-of (lamplighter-game-ended)
    (for-each ?lf-game (every {? PLAY-GAME /(at ?lf-pub)}) (end-belief ?lf-game)))
  (story-as-of (lamplighter-days-ago k-lamplighter-told-friend-days)
    (begin-belief {?lf-debtor owe ?lf-creditor})): ?lf-debt
  (add-causes ?lf-debt ?lf-lost)
  (lamplighter-regular ?lf-debtor ?lf-pub)
  (story-as-of (lamplighter-days-ago k-lamplighter-leaving-days)
    (begin-belief {?lf-debtor intent {?lf-debtor emigrate}})): ?lf-leaving
  (add-causes ?lf-leaving ?lf-debt)
  (story-as-of (lamplighter-days-ago k-lamplighter-leaving-days)
    (begin-belief {?lf-debtor own (o /invent ferry-ticket)}))
  (exit-mind))

; (lamplighter-debts) - the debt, as the victim, the two card players and his friend hold it, before the night.
(define-func (lamplighter-debts)
  (lamplighter-debtor)
  (lamplighter-card-player (story-cast gambler) (story-cast fellow-gambler))
  (lamplighter-card-player (story-cast fellow-gambler) (story-cast gambler))
  (lamplighter-friend))

; The port the steamer the victim meant to take sails for, off the island.
(define-const k-lamplighter-sailing-for [n Southampton])

; (lamplighter-ticket) - the victim's ticket on tomorrow's steamer off the island, fallen from his coat beside him;
; the ticket.
(define-func (lamplighter-ticket)
  (attr (story-cast victim) name): ?ltk-passenger
  (date (lamplighter-days-hence k-lamplighter-sailing-days)): ?ltk-sailing
  (create-entity ferry-ticket (lamplighter-beside ferry-ticket)): ?ltk-ticket
  (set-writing ?ltk-ticket (table-msg ferry-ticket-doc-table [[passenger ?ltk-passenger]
                                                              [destination k-lamplighter-sailing-for]
                                                              [sailing ?ltk-sailing]]))
  ?ltk-ticket)

; (lamplighter-killed) - in the killer's mind, the victim owes him since the card game; three days ago, as he wrote
; him, he set him his terms; tonight he carried them out, and they are spent.
(define-func (lamplighter-killed)
  (story-cast victim): ?lkd-victim
  (lamplighter-threat-due): ?lkd-due
  (lamplighter-threat-window): ?lkd-window
  (lamplighter-minutes-ago k-lamplighter-killed-min): ?lkd-killed
  (enter-mind (story-cast killer))
  (lamplighter-knows-by-name ?lkd-victim): ?lkd-debtor
  (observe (story-cast pub)): ?lkd-pub
  (observe (story-cast passage)): ?lkd-passage
  (lamplighter-card-game ?lkd-pub): ?lkd-won
  (lamplighter-saw-play ?lkd-debtor ?lkd-pub)
  (story-as-of (lamplighter-game-ended)
    (begin-belief {?lkd-debtor owe @self})): ?lkd-debt
  (add-causes ?lkd-debt ?lkd-won)
  (story-as-of (lamplighter-threat-written)
    (begin-belief {@self terms ?lkd-debtor
                   (consequence -{?lkd-debtor pay @self <a-coin-pile k-lamplighter-threat-coins> /succ
                                              /(during ?lkd-window)}
                                {@self kill ?lkd-debtor} ?lkd-due)})): ?lkd-terms
  (add-causes ?lkd-terms ?lkd-debt)
  (story-as-of ?lkd-killed
    (story-implant-act {@self kill ?lkd-debtor /(at ?lkd-passage)} ?lkd-killed /succ)): ?lkd-kill
  (add-causes ?lkd-kill ?lkd-terms)
  (story-as-of ?lkd-killed (end-belief ?lkd-terms))
  (exit-mind))

; How hard it rains on the town that night.
(define-const k-lamplighter-rain medium-strength)

; (lamplighter-rain) - it rains on the region the lamp stands in.
(define-func (lamplighter-rain)
  (spatial (story-cast lamp) region /env): ?lr-region
  (check (substantial ?lr-region))
  (set-attr ?lr-region rain k-lamplighter-rain))

; (lamplighter-on-street ?man ?near) - ?man stands on the street's carriageway, as near ?near as it has room.
(define-func (lamplighter-on-street ?man ?near)
  (relocate ?man (find-spot ?man /(on-floor-of (spatial (story-cast lamp) space /env)) /(near ?near)
                            /(around (story-cast street)) /(min-m 0.0) /(max-m 0.0))))

; (lamplighter-player-by ?man) - the player beside ?man, a detective as he has already told him; the player.
(define-func (lamplighter-player-by ?man)
  (make-player ?man player-detective): ?lpby-player
  (introduced-as ?man ?lpby-player detective)
  ?lpby-player)

; (lamplighter-player-beside) - the finder stands on the street at the corner, the player beside him with umbrella,
; lantern and pistol stowed about him; the player.
(define-func (lamplighter-player-beside)
  (lamplighter-on-street (story-cast lamplighter) (story-cast corner))
  (lamplighter-player-by (story-cast lamplighter)): ?lpb-player
  (stow-new ?lpb-player umbrella)
  (stow-new ?lpb-player lantern)
  (stow-new ?lpb-player pistol)
  ?lpb-player)

; (lamplighter-told ?named) - the town, and the night in it: the dead man an acquaintance of his finder's when
; ?named holds, with the motive all there, else a stranger to him. Whether the town could supply it.
(define-func (lamplighter-told ?named)
  (town-startup)
  (lamplighter-supplied): ?lt-supplied
  (if ?lt-supplied
      (then
        (lamplighter-places)
        (lamplighter-people)
        (lamplighter-printed)
        (lamplighter-rain)
        (lamplighter-jilted)
        (lamplighter-unsent-letter)
        (if ?named (then (lamplighter-debts)))
        (lamplighter-night ?named)
        (lamplighter-ticket)
        (if ?named (then (lamplighter-killed)))))
  ?lt-supplied)

; The story as the game tells it: the finder stands by the lamp, the player at the corner looking up the way at
; him, so he must come and report it.
(define-func (make-lamplighter)
  (if (lamplighter-told @true)
      (then
        (lamplighter-player-beside): ?ml-player
        (relocate (story-cast lamplighter)
                  (find-spot (story-cast lamplighter) /(on-floor-of (spatial (story-cast lamp) space /env))
                             /(near (story-cast lamp))))
        (face-toward ?ml-player (story-cast lamplighter)))))

; The dead man a stranger to his finder; nobody plays.
(define-func (make-lamplighter-stranger)
  (lamplighter-told @false))

; The same, the player beside the finder.
(define-func (make-lamplighter-stranger-player)
  (if (lamplighter-told @false) (then (lamplighter-player-beside))))

; The dead man an acquaintance; nobody plays.
(define-func (make-lamplighter-acquaintance)
  (lamplighter-told @true))

; The same, the player beside the finder.
(define-func (make-lamplighter-acquaintance-player)
  (if (lamplighter-told @true) (then (lamplighter-player-beside))))

; The same, and the finder takes the player to know the dead man.
(define-func (make-lamplighter-known-player)
  (if (lamplighter-told @true)
      (then
        (lamplighter-player-beside): ?mlk-player
        (enter-mind (story-cast lamplighter))
        (observe ?mlk-player): ?mlk-seen
        (observe /omniscient (story-cast victim)): ?mlk-dead
        (begin-belief {?mlk-seen acquaintance ?mlk-dead})
        (exit-mind))))

; The player beside one who played cards with the dead man and his killer.
(define-func (make-lamplighter-gambler-player)
  (if (lamplighter-told @true) (then (lamplighter-player-by (story-cast gambler)))))

; The player beside the dead man's friend.
(define-func (make-lamplighter-friend-player)
  (if (lamplighter-told @true) (then (lamplighter-player-by (story-cast victim-friend)))))

; The player beside the finder, the dead man's friend holding the killer humiliated by him: the man he supposes
; meant him harm (docs/merlin/knowledge_and_terms.md 4.12).
(define-func (make-lamplighter-friend-knows-grievance)
  (if (lamplighter-told @true)
      (then
        (lamplighter-player-beside)
        (attr (story-cast killer) name): ?mlg-killer-name
        (enter-mind (story-cast victim-friend))
        (observe /omniscient (story-cast victim)): ?mlg-dead
        (bind ?mlg-killer (any /most-substantial {? name ?mlg-killer-name}).subject)
        (begin-belief {?mlg-killer emotion humiliation ?mlg-dead})
        (exit-mind))))
