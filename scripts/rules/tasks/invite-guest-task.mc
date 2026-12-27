; ----------------------------------------------------------------------------
; invite-guest ?guest ?occ - carry ONE invitation to ONE friend: pen it, address it,
; post it from the home out-box. The same pen / envelope / post chain draft-verdict
; runs for a verdict letter, because it is the same physical job. Its precondition is that he
; knows the home out-box (knows-thing-in), which find-thing achieves.
;
; The letter is a DOC-TABLE, like an application or a job notice: a two-column table the
; reader looks up by field. READ's invitation branch reasons the occasion back out of
; those cells.
;
; The letter this task pens is the one it CREATED: the CREATE postlude stashes it
; under the running task's own `letter` key, so a restart re-reads that key rather
; than picking up whatever letter happens to be in hand, and never pens a second.
;
; Its concluded memory, {@self invite-guest ?guest ?occ /succ}, is the record: what takes this
; friend off the parent round's queue, and what the guest learns reading the letter.
; ----------------------------------------------------------------------------


(task {@self invite-guest ?guest ?occ}:?invite-guest
  (belief-timeout 15 min)
  (preconditions (knows-thing-in outgoing-mail-stack (any /most-substantial <what-home @self>)))
  (flags preparatory)
  ; Ending at home with the letter it penned still in hand, once he is no longer writing it: a written
  ; one he posts into his out stack, and that posting is the invitation done; a blank one he sets down
  ; on a writing desk. On his way to the post he keeps it.
  (closing-transition
    (give-up 30 min)
    (sequence
      (stage
        (effects
          (if (and (bb-any ?invite-guest bbk-letter) (within-place @self (any /most-substantial <what-home @self>)))
              (then (bind ?ltr (bb-read ?invite-guest bbk-letter))
                    (if (and (= (spatial ?ltr held-by) @self) (none {@self WRITE ?ltr ?}))
                        (then (if (substantial (attr ?ltr writing))
                                  (then (out-stack-in (any /most-substantial <what-home @self>)): ?out
                                        (if (is-object ?out)
                                            (then (maintain-proposal {@self send-mail ?ltr ?out}))))
                                  (else (claim (desk-spot ?ltr (any /most-substantial <what-home @self>)) ?ltr): ?desk-spot
                                        (if (is-spot ?desk-spot)
                                            (then (maintain-proposal {@self put ?ltr ?desk-spot})))))))))))
      (stage
        (effects
          (if (substantial (any {@self send-mail ? ? /succ /(caused-by ?invite-guest)}))
              (then (set-outcome ?invite-guest /succ)))
          (done-closing-transition ?invite-guest)))))
  (sequence
    (role ?my-home {@self home ?my-home}
      (role ?guest-home {?guest home ?guest-home}

        (stage
          (effects
            (if (bb-any ?invite-guest bbk-letter)
                (then (bind ?ltr (bb-read ?invite-guest bbk-letter)))
                (else (maintain-proposal {@self CREATE-ENTITY invitation-letter}:?CREATE-ENTITY
                        /(postlude (bind ?ltr (bb-read ?CREATE-ENTITY bbk-created))
                                   (bb-write ?invite-guest bbk-letter ?ltr)))))))

        ; The DOC-TABLE. An occasion is a nameless abstract object and cannot be named in a msg as
        ; itself, so the letter carries the facts that CONSTITUTE it - whose it is, when,
        ; where, between which hours - and the reader rebuilds his own occasion from them.
        ; Host by NAME and venue by ADDRESS: the two things a stranger can resolve.
        (stage
          (belief {@self name ?my-name}
                  {?guest name ?guest-name}
                  {?guest-home address ?guest-address}
                  {?occ held-on ?occ-held-on}
                  {?occ venue ?occ-venue}
                  {?occ-venue address ?venue-address})
          (effects
            (kind ?occ): ?occ-kind
            (if (unsubstantial (attr ?ltr writing))
                (then (maintain-proposal
                        {@self write-doc ?ltr (table-msg
                                                     invitation-letter-doc-table
                                                     [[occasion-kind ?occ-kind]
                                                      [host ?my-name]
                                                      [venue ?venue-address]
                                                      [held-on ?occ-held-on]]
                                                     /(addressee ?guest-name) /(address ?guest-address))})))))

        (stage
          (role ?out ^outgoing-mail-stack (within-place ?out ?my-home))
          (effects (maintain-proposal {@self send-mail ?ltr ?out})))

        (stage
          (effects
            (bb-clear ?invite-guest bbk-letter)
            (set-outcome ?invite-guest /succ)))))))

; The free spot nearest @self on a writing desk he knows in ?place, a building or a unit.
(define-func desk-spot (?item ?place)
  (bind ?best @fail)
  (for-each ?room (spatial ?place rooms)
    (for-each ?desk (spatial ?room contents writing-desk)
      (bind ?best (nearer-top-spot ?item ?desk ?best))))
  ?best)

; The outgoing mail stack @self knows in ?place, a building or a unit; @nothing when he knows none.
(define-func out-stack-in (?place)
  (bind ?found @nothing)
  (for-each ?room (spatial ?place rooms)
    (for-each ?stack (spatial ?room contents outgoing-mail-stack)
      (bind ?found ?stack)))
  ?found)
