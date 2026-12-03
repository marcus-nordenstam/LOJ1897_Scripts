; ----------------------------------------------------------------------------
; send-mail ?doc ?out - post a composed document into ?out, an outgoing-mail-stack the
; proposing task CHOSE and knows: an applicant's home out-box, a recruiting officer's office
; out-box. The task presumes no mailbox and searches for none: if @self does not know an
; out-box, the caller locates one first. Walk to the stack's room if not there, deposit
; ?doc (STACK-PUT); the magic mail service then carries the posted doc to the address
; written on it.
; ----------------------------------------------------------------------------

(task {@self send-mail ?doc ?out}:?send-mail
  (exclusive-group pursuit)
  (belief-timeout 30 min)
  (tar [k document] @object)
  (aux [k stack] @object)
  (sequence
    ; The doc goes into the pile from his hand: fetch it first if it lies elsewhere.
    (stage
      (effects
        (if (not (or (spatial ?doc held-by @self) (stands [k reach] ?doc)))
            (then (maintain-proposal {@self go-to ?doc [k reach]})))))
    ; Both hands full, he sets one thing down to take it.
    (stage
      (effects
        (if (and (not (spatial ?doc held-by @self)) (not (is-object (free-hand))))
            (then (held-to-set-down): ?held
                  (claim (set-down-spot ?held (spatial @self space)) ?held): ?spot
                  (if (is-spot ?spot)
                      (then (maintain-proposal {@self put ?held ?spot})))))))
    (stage
      (effects
        (if (not (spatial ?doc held-by @self))
            (then (maintain-proposal {@self take ?doc})))))

    ; go-to, NEVER the raw WALK: reaching a thing, and the doors between, is go-to's whole job.
    (stage
      (effects
        (if (not (stands [k reach] ?out))
            (then (maintain-proposal {@self go-to ?out [k reach]})))))

    ; The put is proposed only AT the pile: the walk is the stage before, but a man can be
    ; pulled away between stages, and STACK-PUT asserts the reach it is given. The stage
    ; HOLDS until he is back at it.
    (stage
      (belief (spatial @self can-reach ?out))
      (effects (maintain-proposal {@self STACK-PUT ?doc ?out})))

    (stage
      (effects (set-outcome ?send-mail /succ)))))

; (held-to-set-down) - what @self sets down to free a hand: what his left hand holds, else his right's.
(define-func held-to-set-down ()
  (bind (tolerate (spatial (spatial @self left-hand) grip)) ?left)
  (flip (empty ?left) (nth 0 (spatial (spatial @self right-hand) grip)) (nth 0 ?left)))
