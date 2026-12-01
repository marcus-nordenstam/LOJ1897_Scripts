; How @self describes each place a line names, chosen as the line is voiced (formulate-utterance), carried
; across to the listener in the line's descriptions rider: a place by its own name, which rides in its
; address; else by a relation from a fixed point - "my house", "your work", "Bob's house"; a room, or any
; part within a place, by its kind within its premises described so - "the bedroom in my house"; else by
; its address.

; How far up the spatial memory a part's premises are sought.
(define-const k-premises-climb 4)

; (with-descriptions ?draft ?listener) - ?draft carrying how @self describes each place it names to
; ?listener, in its descriptions rider: the place, then its description.
(define-func with-descriptions (?draft ?listener)
  (bind [] ?descriptions)
  (for-each ?place (said-places ?draft)
    (bind (concat ?descriptions [[?place (place-description ?place ?draft ?listener)]]) ?descriptions))
  (cond (case (empty ?descriptions) ?draft)
        (else (set-msg-rider ?draft descriptions ?descriptions))))

; (place-description ?place ?line ?listener) - the place ?place as @self says it in the line ?line to
; ?listener: by its address when that carries its name, else by the relation one fixed point holds it in,
; else as a room within premises said so, else by its address.
(define-func place-description (?place ?line ?listener)
  (bind (cond (case (named-place ?place) @nothing) (else (identifying-belief ?place ?line ?listener))) ?held)
  (bind (cond (case (or (named-place ?place) (substantial ?held)) @nothing)
              (else (part-description ?place (spatial ?place parent) ?line ?listener k-premises-climb)))
        ?part)
  (bind (cond (case (substantial ?held) ?held.subject) (else @nothing)) ?holder)
  (bind (cond (case (substantial ?held) ?held.label) (else @nothing)) ?label)
  (cond (case (substantial ?held) (quote (o {?holder /pres ?label @o})))
        (case (substantial ?part) ?part)
        (else (address ?place))))

; (named-place ?place) - @self holds the address of ?place, and it gives the place a name.
(define-func named-place (?place)
  (bind (any {?place address ?}) ?address)
  (and (substantial ?address) (substantial (address-place-name ?address.target))))

; (part-description ?part ?premises ?line ?listener ?climb) - ?part said by its kind within the first of its
; premises, ?premises and up, that a fixed point's relation says: (o <what-room <what-held ?holder ?label>
; [k <kind>]>); @nothing when a named premises comes first, when none within ?climb steps is said so, or
; when ?part is none of its rooms.
(define-func part-description (?part ?premises ?line ?listener ?climb)
  (bind (and (is-object ?premises) (> ?climb 0)) ?within)
  (bind (cond (case (and ?within (not (named-place ?premises))) (identifying-belief ?premises ?line ?listener))
              (else @nothing))
        ?held)
  (bind (kind ?part) ?kind)
  (cond
    (case (not ?within) @nothing)
    (case (named-place ?premises) @nothing)
    (case (and (substantial ?held) (spatial ?premises room ?part))
      (bind ?held.subject ?holder)
      (bind ?held.label ?label)
      (quote (o <what-room <what-held ?holder ?label [/pres]> ?kind>)))
    (case (substantial ?held) @nothing)
    (else (part-description ?part (spatial ?premises parent) ?line ?listener (- ?climb 1)))))

; (identifying-belief ?thing ?line ?listener) - the belief @self holds of a fixed point standing to ?thing in
; an identifying relation he can say it by in the line ?line to ?listener: @self first, then ?listener, then
; a man he names; never a relation the line already says of it, nor one the holder stands in to more than
; one thing of its kind. @nothing when none qualifies.
(define-func identifying-belief (?thing ?line ?listener)
  (bind @nothing ?best)
  (bind k-no-fixed-point-rank ?best-rank)
  (for-each ?label (identifying-labels)
    (for-each ?held (held-under ?label ?thing)
      (bind ?held.subject ?holder)
      (bind (fixed-point-rank ?holder ?listener) ?rank)
      (if (and (< ?rank ?best-rank)
               (not (line-restates ?line ?thing ?holder ?label))
               (= (held-of-kind ?holder ?label (kind ?thing)) 1))
          (then (bind ?held ?best) (bind ?rank ?best-rank)))))
  ?best)

(define-const k-no-fixed-point-rank 3)

; (held-under ?label ?thing) - every belief @self holds now of one standing to ?thing in ?label.
(define-func held-under (?label ?thing)
  (every {? ?label ?thing /pres}))

; (fixed-point-rank ?holder ?listener) - how near a fixed point ?holder is to say a thing by: @self 0,
; the listener 1, a man @self names 2, else k-no-fixed-point-rank.
(define-func fixed-point-rank (?holder ?listener)
  (cond (case (eq ?holder @self) 0)
        (case (and (is-object ?listener) (eq ?holder ?listener)) 1)
        (case (and (is-a ?holder [k human]) (substantial (any {?holder /pres name ?}))) 2)
        (else k-no-fixed-point-rank)))

; (held-of-kind ?holder ?label ?kind) - how many things of ?kind ?holder stands to in ?label now.
(define-func held-of-kind (?holder ?label ?kind)
  (bind 0 ?count)
  (for-each ?held (every {?holder ?label ? /pres})
    (if (and (is-object ?held.target) (is-a ?held.target ?kind))
        (then (bind (+ ?count 1) ?count))))
  ?count)
