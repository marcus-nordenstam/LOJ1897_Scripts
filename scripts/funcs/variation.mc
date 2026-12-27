; How a man's lines vary - who he is rides each line he says (/(voice ..)), and the choices its
; words are drawn by (/(turn ..), /(spent ..)); realize weighs every way of saying each meaning by
; the phrasebook's tendency rows for that voice (Merlin docs/nlg/dialogue_nlg.md section 3).

; (with-variation ?line ?listener) - ?line as @self says it to ?listener: carrying his voice and what he
; calls him, and drawn by his turn.
(define-func with-variation (?line ?listener)
  (with-turn (set-msg-rider ?line /(voice [(concat (speaker-voice) (voice-pair address (line-address ?line ?listener)))]))
             (phrase-recharge)))

; (line-address ?line ?listener) - what @self calls ?listener on ?line, a man he says it to alone
; (vocative, funcs/address.mc); @nothing when the line calls him in its own words, a hail calling out or
; a report said to him by his title.
(define-func line-address (?line ?listener)
  (cond (case (or (not (is-object ?listener)) (is-a ?listener talk)) @nothing)
        (case (or (matches ?line (formulaic urgent-opening ?..)) (matches ?line (formulaic addressed ?..)))
              @nothing)
        (else (vocative ?listener))))

; (speaker-voice) - who @self is, as the phrasebook's voice keys read him: key-value pairs, a key he
; gives no value left out.
(define-func speaker-voice ()
  (concat (voice-pair schooling (schooling-band))
          (voice-pair sex (pick (any /most-substantial {@self gender ?gender}) /(substantial-pick ?gender)))
          (voice-pair class (pick (any /most-substantial {@self class-situation ?class-situation}) /(substantial-pick ?class-situation)))
          (voice-pair nationality (pick (any /most-substantial {@self nationality ?nationality}) /(substantial-pick ?nationality)))
          (voice-pair cog (pick (any /most-substantial {@self cognitive-style ?cognitive-style}) /(substantial-pick ?cognitive-style)))
          (voice-pair role (pick (any /most-substantial {@self talk-role ?talk-role}) /(substantial-pick ?talk-role)))
          (voice-pair job (job-kind))
          (voice-pair intoxication (intoxication-band))
          (voice-pair politeness (trait-band (pick (any /most-substantial {@self politeness ?politeness}) /(substantial-pick ?politeness))))
          (voice-pair openness (trait-band (pick (any /most-substantial {@self openness ?openness}) /(substantial-pick ?openness))))
          (voice-pair volatility (trait-band (pick (any /most-substantial {@self volatility ?volatility}) /(substantial-pick ?volatility))))
          (voice-pair assertiveness (trait-band (pick (any /most-substantial {@self assertiveness ?assertiveness}) /(substantial-pick ?assertiveness))))))

; (voice-pair ?key ?value) - [?key ?value], or [] when ?value is none.
(define-func voice-pair (?key ?value)
  (cond (case (unsubstantial ?value) [])
        (else [?key ?value])))

; (schooling-band) - none, low or high: how far @self was schooled.
(define-func schooling-band ()
  (bind (schooling-rank (pick (any /most-substantial {@self schooling ?schooling}) /(substantial-pick ?schooling))) ?rank)
  (cond (case (= ?rank 0) none)
        (case (= ?rank 1) low)
        (else high)))

; (schooling-rank ?tier) - how far the school tier ?tier goes, 0 for none.
(define-func schooling-rank (?tier)
  (cond (case (= ?tier academic-field) 3)
        (case (= ?tier secondary-school-curriculum) 2)
        (case (= ?tier primary-school-curriculum) 1)
        (else 0)))

; (job-kind) - the kind of the post @self holds; @fail for none. A line carries the kind, never his own
; job object, which the world does not hold.
(define-func job-kind ()
  (bind (pick (any /most-substantial {@self job ?job-2}) /(substantial-pick ?job-2)) ?job)
  (cond (case (unsubstantial ?job) @fail)
        (else (kind ?job))))

; (intoxication-band) - sober, tipsy or drunk.
(define-func intoxication-band ()
  (bind (pick (any /most-substantial {@self intoxication ?intoxication-2}) /(substantial-pick ?intoxication-2)) ?intoxication)
  (cond (case (unsubstantial ?intoxication) sober)
        (case (>= ?intoxication k-staggering-intoxication) drunk)
        (case (>= ?intoxication k-tipsy-intoxication) tipsy)
        (else sober)))

; (trait-band ?value) - low, mid or high: a trait's band; @fail for none.
(define-func trait-band (?value)
  (cond (case (unsubstantial ?value) @fail)
        (case (<= ?value k-trait-band-low-max) low)
        (case (>= ?value k-trait-band-high-min) high)
        (else mid)))

; (trait-deviation ?value) - how far a trait lies from the mean.
(define-func trait-deviation (?value)
  (- ?value k-trait-mean))

; (phrase-recharge) - how much of a phrase's energy @self gets back for every line of talk.
(define-func phrase-recharge ()
  (bind (pick (any /most-substantial {@self openness ?openness-2}) /(substantial-pick ?openness-2)) ?openness)
  (bind (cond (case (unsubstantial ?openness) k-trait-mean) (else ?openness)) ?open)
  (* k-phrase-recharge-base (- 1.0 (* k-phrase-recharge-openness-span (trait-deviation ?open)))))
