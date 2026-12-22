; ----------------------------------------------------------------------------
; apply-for ?job - the WORKER's job application for ONE seat, the one the notice named
; (its org and line make it that seat): go home, write + address the application
; (prepare-application), hand the paper to the mail chain from the HOME out-box, done - an
; hour's errand, not a lifecycle. Its /succ is the "applied" record the driver reads
; (pursue-get-job applies once per seat). The verdict arrives weeks later as a TYPED
; letter in the home post: reading an offer-letter drives accept-job-offer
; (job-search-think), a rejection-letter drives nothing.
;
; One sequence: home, doc-table, post, done; each stage reads the world for what is already
; done. Its precondition is that he knows the home out-box (knows-thing-in), which find-thing
; achieves.
; ----------------------------------------------------------------------------

(task {@self apply-for ?job}:?apply-for
  (belief-timeout 1 h)
  (preconditions (knows-thing-in outgoing-mail-stack (any /most-substantial <what-home @self>)))
  (aspect labour)
  (flags preparatory)
  (tar ^job)
  (sequence
    (role ?home {@self home ?home}

      (stage
        (effects
          (if (not (spatial @self unit ?home))
              (then (maintain-proposal {@self enter-building ?home})))))

      (stage
        (effects
          (if (empty (spatial @self hold application))
              (then (maintain-proposal {@self prepare-application ?job})))))

      ; THE DOC-TABLE I WROTE and have not posted - the memory of the WRITE, never a doc-table merely
      ; near: a housemate's doc-table seen at home months ago still stands co-located in a
      ; stale belief with its env attrs reading true (measured: it was pushed out of the
      ; officer's hand into this man's out-box). The doc-table is never in hand (measured).
      (stage
        (role ?app ^application (spatial @self can-reach ?app /env)
                                   <wrote @self ?app ?>
                                   -{@self send-mail ?app ? /succ}
                                   (substantial (attr ?app writing))
                                   (substantial (attr ?app destination)))
        (role ?out ^outgoing-mail-stack (within-place ?out ?home))
        (effects (maintain-proposal {@self send-mail ?app ?out})))

      (stage
        (effects (set-outcome ?apply-for /succ))))))
