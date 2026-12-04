; ----------------------------------------------------------------------------
; disinherit (task) - the benefactor cuts an heir out. A real DO the benefactor
; PERFORMS, never a fabricated omniscient record (Marcus 2026-08-19).
;
; Disinheriting is changing a will. Once he means to cut ?victim out his duty to leave his estate
; passes to his next heir (will-duty, thinks/inheritance-think.mc); when the last will he wrote names
; ?victim he writes it again for that heir (write-will, tasks/write-will-task.mc). The victim (or a
; third party) learns of it only through a real channel: the benefactor TELLS him - a co-present
; listener adopts {benefactor disinherit victim} - or, once the will is read, finds it names another.
;
; Proposed by bonded-incident-disinherit (a grudge-holding benefactor + a detested heir-child) and by
; disinherit-driver (terms carried out).
; ----------------------------------------------------------------------------

; (will-heir) - whom the last will @self wrote names, @nothing when he wrote none.
(define-func will-heir ()
  (bind @nothing ?last)
  (for-each ?write-will (every {@self write-will ? /succ /ever})
    (if (or (unsubstantial ?last) (> (start-time ?write-will) (start-time ?last)))
        (then (bind ?write-will ?last))))
  (flip (substantial ?last) ?last.target @nothing))

(task {@self disinherit ?victim}:?disinherit
  (belief-timeout 1 h)
  (flags news-worthy) (facets gossip-worthy) (tell-rank 1)
  (tar [k human] @object)
  (construed-act abandonment-act wrong-act) (contradicts kin-loyalty)
  (and
    ; REWRITE the will that names him, for the heir the estate now falls to.
    (try
      (role ?heir {@self duty-to ?heir write-will}
        (when (and (eq (will-heir) ?victim) (neq ?heir ?victim)))
        (effects (maintain-proposal {@self write-will ?heir}))))

    ; TELL him it is done, once no will of his names him - "I disinherited you" - the line's pursuit
    ; finding him (drivers/say-driver.mc). He ADOPTS {benefactor disinherit victim} from the utterance -
    ; real told-knowledge, no fiat cross-mind write.
    (try
      (when (neq (will-heir) ?victim))
      (declare-utility always-pick)
      (effects
        (maintain-intent {@self intent {@self SAY (msg /utterable {@self /past disinherit ?victim}) ?victim}})))

    ; OUTCOME: the disinheritance was announced, and no will of his names him.
    (try
      (belief {@self SAY (msg {@self /past disinherit ?victim}) ?victim /succ /caused_by ?disinherit}
        (when (neq (will-heir) ?victim))
        (effects (set-outcome ?disinherit /succ))))

    ; ABANDON: the victim died before it could be announced.
    (try
      (role ?victim {?victim condition [k dead]}
        (effects (set-outcome ?disinherit /fail))))))
