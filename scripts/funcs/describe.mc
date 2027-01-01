; How @self describes each man and each place a line names, chosen as the line is voiced
; (formulate-utterance), carried across to the listener in the line's descriptions rider:
; - a man by his name - with what tells him from the others of it @self holds, "Tom, Bob's son" - else
;   the name he was known by, "the late Tom", but plain in the line that tells he is dead, else a relation
;   from a fixed point, "my son", else his kind;
; - a place by its own name, which rides in its address; else a relation from a fixed point, "my house",
;   "Bob's work"; a room, or any part within a place, by its kind within its premises described so, "the
;   bedroom in my house"; else its address;
; - a thing by whose it is, the speaker's or the listener's, "my knife", else as the codec says it.
; @self and the one the line is said to are the codec's, @i and @you.

; How far up the spatial memory a part's premises are sought.
(define-const k-premises-climb 4)

; How many times the men a description names are described in turn: a fixed point is said by his name.
(define-const k-description-passes 3)

; (with-descriptions ?draft ?listener) - ?draft carrying how @self describes each man and place it names to
; ?listener, and each man those descriptions name, in its descriptions rider: the one, then his
; description. One the draft's composer already gave words for keeps them (given-descriptions).
(define-func (with-descriptions ?draft ?listener)
  (bind ?descriptions (given-descriptions ?draft))
  (for-each ?place (said-places ?draft)
    (if (not (described-in ?descriptions ?place))
        (then (bind ?descriptions (concat ?descriptions [[?place (place-description ?place ?draft ?listener)]])))))
  (for-each ?thing (said-things ?draft)
    (bind ?described (thing-description ?thing ?draft ?listener))
    (if (and (substantial ?described) (not (described-in ?descriptions ?thing)))
        (then (bind ?descriptions (concat ?descriptions [[?thing ?described]])))))
  (bind ?pending (said-persons ?draft))
  (repeat k-description-passes
    (bind ?named [])
    (for-each ?man ?pending
      (if (and (neq ?man @self) (neq ?man ?listener) (not (described-in ?descriptions ?man)))
          (then
            (bind ?description (man-description ?man ?draft ?listener))
            (bind ?descriptions (concat ?descriptions [[?man ?description]]))
            (bind ?named (concat ?named (said-persons ?description))))))
    (bind ?pending ?named))
  (cond (case (empty ?descriptions) ?draft)
        (else (set-msg-rider ?draft /(descriptions ?descriptions)))))

; (given-descriptions ?draft) - the pairs ?draft's descriptions rider holds, each a one and his words, as
; its composer gave them: [] for none.
(define-func (given-descriptions ?draft)
  (bind ?given (msg-rider ?draft /descriptions))
  (cond (case (unsubstantial ?given) [])
        (case (is-list (nth 0 ?given)) ?given)
        (else [?given])))

; (described-in ?descriptions ?one) - ?one already has a description among the pairs ?descriptions.
(define-func (described-in ?descriptions ?one)
  (bind ?found @false)
  (for-each ?pair ?descriptions
    (if (eq (nth 0 ?pair) ?one) (then (bind ?found @true) (break))))
  ?found)

; (in-list ?list ?one) - ?one is an item of ?list.
(define-func (in-list ?list ?one)
  (bind ?found @false)
  (for-each ?item ?list
    (if (eq ?item ?one) (then (bind ?found @true) (break))))
  ?found)

; (man-description ?man ?line ?listener) - the man ?man as @self says him in the line ?line to ?listener.
(define-func (man-description ?man ?line ?listener)
  (any /most-substantial {?man /pres name ?named})
  (bind ?was-named (cond (case (substantial ?named) @nothing) (else (any /most-substantial {?man /past name ?}))))
  (bind ?held (cond (case (or (substantial ?named) (substantial ?was-named)) @nothing)
                    (else (identifying-belief ?man ?line ?listener @nothing))))
  (bind ?mentioned (mentioned-to ?man ?listener))
  (cond (case (and ?mentioned (substantial ?named)) ?named)
        (case (and ?mentioned (substantial ?was-named)) ?was-named.target)
        (case ?mentioned (nameless-description ?man @true))
        (case (substantial ?named) (named-description ?man ?named ?line ?listener))
        (case (and (substantial ?was-named) (tells-death ?line ?man))
          (named-description ?man ?was-named.target ?line ?listener))
        (case (substantial ?was-named)
          (bind ?past ?was-named.target)
          '(o human {@o /past name ?past}))
        (case (substantial ?held) (relation-description ?held))
        (else (nameless-description ?man @false))))

; (mentioned-to ?man ?listener) - the talk @self has with ?listener has named ?man already: he is said again
; as one ?listener knows from it.
(define-func (mentioned-to ?man ?listener)
  (bind ?talk (shared-talk ?listener))
  (and (is-object ?talk) (in-list (bb-read-keys ?talk bbk-mention) ?man)))

; (nameless-description ?man ?known) - a man @self holds no name or relation of, by what a look takes in of
; him: his sex, "a man", "a woman"; else his kind, "someone". ?known, he is the one the talk named so
; before: "the man".
(define-func (nameless-description ?man ?known)
  (bind ?sexed (any /most-substantial {?man gender ?}))
  (cond (case (and (is-belief ?sexed) ?known)
          (bind ?sex ?sexed.target)
          '(o /known human {@o /pres gender ?sex}))
        (case (is-belief ?sexed)
          (bind ?sex ?sexed.target)
          '(o human {@o /pres gender ?sex}))
        (else (kind ?man))))

; (tells-death ?line ?man) - the line ?line tells that ?man is dead, or tells of coming upon him dead (a
; DISCOVER of him, he himself its target, never a description of one): he is said by the name he had,
; never as "the late" in the very line that tells it - a man is never described by the fact the line tells.
(define-func (tells-death ?line ?man)
  (bind ?tells @false)
  (for-each ?fact (said-content-relations ?line)
    (if (or (and (eq ?fact.subject ?man) (eq ?fact.label condition) (eq ?fact.target dead))
            (and (is-object ?fact.target) (eq ?fact.target ?man) (eq ?fact.label DISCOVER)))
        (then (bind ?tells @true) (break))))
  ?tells)

; (named-description ?man ?name ?line ?listener) - ?man said by his name ?name: alone when no other @self
; holds by it could be meant, or he knows ?man only from lines that named him; else with the relation he
; alone of them stands in to a fixed point, (o [n Tom] {<holder> /pres <label> @o}).
(define-func (named-description ?man ?name ?line ?listener)
  (bind ?others (unsettled-namesakes ?man))
  (bind ?held (cond (case (or (reported ?man) (empty ?others)) @nothing)
                    (else (identifying-belief ?man ?line ?listener (concat [?man] ?others)))))
  (cond (case (substantial ?held)
          (bind ?holder ?held.subject)
          (bind ?label ?held.label)
          '(o ?name {?holder /pres ?label @o}))
        (else ?name)))

; (unsettled-namesakes ?man) - the others @self holds by ?man's name, a man he knows only from lines
; apart: one still unsettled is no other man.
(define-func (unsettled-namesakes ?man)
  (bind ?others [])
  (for-each ?other (namesakes ?man)
    (if (not (reported ?other)) (then (bind ?others (concat ?others [?other])))))
  ?others)

; (thing-description ?thing ?line ?listener) - the thing ?thing as @self says it in the line ?line to
; ?listener: by its owner, @self or ?listener, when it is the one thing of its kind he owns and no content relation
; of the line says whose it is ("it is mine" is never "my knife is mine"), (o <kind> {<owner> /pres own
; @o}); @nothing when no owner says it, or when the line is a formulaic, which says a heard fact back as
; it was heard.
(define-func (thing-description ?thing ?line ?listener)
  (bind ?kind (kind ?thing))
  (bind ?owner-said (matches ?line (formulaic ?..)))
  (for-each ?content-relation (said-content-relations ?line)
    (if (and (eq ?content-relation.label own) (eq ?content-relation.target ?thing)) (then (bind ?owner-said @true))))
  (bind ?described @nothing)
  (if (not ?owner-said)
      (then (for-each ?owned (every <owns ? ?thing>:@o)
              (bind ?owner ?owned.subject)
              (if (and (< (fixed-point-rank ?owner ?listener) k-named-fixed-point-rank)
                       (= (held-among ?owner own ?kind @nothing) 1))
                  (then (bind ?described '(o ?kind {?owner /pres own @o})) (break))))))
  ?described)

; (relation-description ?held) - the one the belief ?held targets, said by it from its holder:
; (o {<holder> /pres <label> @o}).
(define-func (relation-description ?held)
  (bind ?holder ?held.subject)
  (bind ?label ?held.label)
  '(o {?holder /pres ?label @o}))

; (place-description ?place ?line ?listener) - the place ?place as @self says it in the line ?line to
; ?listener: by its address when that carries its name, else by the relation one fixed point holds it in,
; else as a room within premises said so, else by its address.
(define-func (place-description ?place ?line ?listener)
  (bind ?held (cond (case (named-place ?place) @nothing) (else (identifying-belief ?place ?line ?listener @nothing))))
  (bind ?part (cond (case (or (named-place ?place) (substantial ?held)) @nothing)
                    (else (part-description ?place (spatial ?place parent) ?line ?listener k-premises-climb))))
  (cond (case (substantial ?held) (relation-description ?held))
        (case (substantial ?part) ?part)
        (else (address ?place))))

; (named-place ?place) - @self holds the address of ?place, and it gives the place a name: a premises'
; place-name, or the town or the land the address stops at.
(define-func (named-place ?place)
  (any /most-substantial {?place address ?address})
  (and (substantial ?address)
       (or (substantial (address-place-name ?address)) (address-names-region ?address))))

; (part-description ?part ?premises ?line ?listener ?climb) - ?part said by its kind within the first of its
; premises, ?premises and up, that a fixed point's relation says: (o <what-room <what-held ?holder ?label>
; <kind>>); @nothing when a named premises comes first, when none within ?climb steps is said so, or
; when ?part is none of its rooms.
(define-func (part-description ?part ?premises ?line ?listener ?climb)
  (bind ?within (and (is-object ?premises) (> ?climb 0)))
  (bind ?held (cond (case (and ?within (not (named-place ?premises))) (identifying-belief ?premises ?line ?listener @nothing))
                    (else @nothing)))
  (bind ?kind (kind ?part))
  (cond
    (case (not ?within) @nothing)
    (case (named-place ?premises) @nothing)
    (case (and (substantial ?held) (spatial ?premises room ?part))
      (bind ?holder ?held.subject)
      (bind ?label ?held.label)
      '(o <what-room <what-held ?holder ?label /pres> ?kind>))
    (case (substantial ?held) @nothing)
    (else (part-description ?part (spatial ?premises parent) ?line ?listener (- ?climb 1)))))

; (identifying-belief ?thing ?line ?listener ?among) - the belief @self holds of a fixed point standing to
; ?thing in an identifying relation he can say it by in the line ?line to ?listener: @self first, then
; ?listener, then a man he names; never a relation the line already says of it, nor one the holder stands
; in to more than one thing of its kind - of more than one of the things ?among, when it is a list. @nothing
; when none qualifies.
(define-func (identifying-belief ?thing ?line ?listener ?among)
  (bind ?best @nothing)
  (bind ?best-rank k-no-fixed-point-rank)
  (for-each ?held (every <holds-now ? ? ?thing>:@o)
    (bind ?holder ?held.subject)
    (bind ?label ?held.label)
    (bind ?rank (fixed-point-rank ?holder ?listener))
    (if (and (< ?rank ?best-rank)
             (identifying ?label)
             (not (line-restates ?line ?thing ?holder ?label))
             (= (held-among ?holder ?label (kind ?thing) ?among) 1))
        (then (bind ?best ?held) (bind ?best-rank ?rank))))
  ?best)

(define-const k-no-fixed-point-rank 3)
(define-const k-named-fixed-point-rank 2)

; (fixed-point-rank ?holder ?listener) - how near a fixed point ?holder is to say a thing by: @self 0,
; the listener 1, a man @self names k-named-fixed-point-rank, else k-no-fixed-point-rank.
(define-func (fixed-point-rank ?holder ?listener)
  (cond (case (eq ?holder @self) 0)
        (case (and (is-object ?listener) (eq ?holder ?listener)) 1)
        (case (and (is-a ?holder human) (substantial (any <named-now ?holder ?>))) k-named-fixed-point-rank)
        (else k-no-fixed-point-rank)))

; (held-among ?holder ?label ?kind ?among) - how many things of ?kind ?holder stands to in ?label now,
; counting only those of the list ?among when it is one.
(define-func (held-among ?holder ?label ?kind ?among)
  (bind ?count 0)
  (for-each ?held (every <holds-now ?holder ?label ?>:@o)
    (bind ?thing ?held.target)
    (bind ?counted (cond (case (not (is-object ?thing)) @false)
                         (case (not (is-a ?thing ?kind)) @false)
                         (case (is-list ?among) (in-list ?among ?thing))
                         (else @true)))
    (if ?counted (then (bind ?count (+ ?count 1)))))
  ?count)
