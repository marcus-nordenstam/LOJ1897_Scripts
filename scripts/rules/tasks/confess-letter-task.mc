; ----------------------------------------------------------------------------
; confess-letter ?focus - reveal @self's OWN non-spousal liaison to the nearest living
; kin by letter: scandal without murder, and the leak kills any standing blackmail
; leverage once the secret is out. NOT a crime - no ledger. The kin is the first close
; relation on the father > mother > fiancee > spouse > sibling ladder (one option
; read); the confessed partner must be a real third party. Handing the confession-letter
; to the mail chain IS the deed - the magic mail service delivers it and the kin learns the
; lover fact at their next home read - so the compose try concludes the task whether or not
; a living, non-partner, locatable kin was there to receive it (the impulse is spent either
; way, mirroring the old terminal). Nothing confessable / no kin at all -> abandon.
; ----------------------------------------------------------------------------

(task {@self confess-letter ?focus}:?confess-letter
  (belief-timeout 1 h)
  (tar [k human] @object)
  (construed-act honour-act)
  (and
    ; Make the paper, pen it, post it - three deeds, each reading the world for what is done.
    (try
      (belief -{@self send-mail ? ? /succ /caused_by ?confess-letter}
        (role ?my-home {@self home ?my-home}
          (role ?ltr [k confession-letter] (spatial @self can-reach ?ltr /env)
                                           {@self WRITE ?ltr ? /succ}
                                           -{@self send-mail ?ltr ? /succ}
            (role ?out [k outgoing-mail-stack] (within-place ?out ?my-home)
              (effects
                (check (substantial (attr ?ltr writing)))
                (check (substantial (attr ?ltr destination)))
                (maintain-proposal {@self send-mail ?ltr ?out})))))))

    (try
      (belief -{@self send-mail ? ? /succ /caused_by ?confess-letter}
        (role ?ltr [k confession-letter] (spatial @self can-reach ?ltr /env)
                                         (unsubstantial (attr ?ltr writing))
          (role ?partner {@self lover|HAVE-SEX-WITH ?partner /ever}
                         -{@self spouse ?partner /ever}
                         {?partner name ?}
                         (select (policy first-match))
            (role ?kin {@self father|mother|fiancee|spouse|sibling ?kin}
                       {?kin name ?kin-name}
                       (select (policy first-match))
              (role ?kinhome {?kin home ?kinhome}
                             {?kinhome address ?kin-address}
                             (select (policy first-match))
                (when (and -{?kin condition [k dead]} (!= ?kin ?partner)))
                (effects
                  (maintain-proposal
                    {@self write-doc ?ltr
                           (msg /written
                                        {@self lover ?partner}
                                        [/addressee ?kin-name /address ?kin-address])}))))))))

    (try
      (belief -{@self send-mail ? ? /succ /caused_by ?confess-letter}
        (role ?partner {@self lover|HAVE-SEX-WITH ?partner /ever}
                       -{@self spouse ?partner /ever}
                       (select (policy first-match))
          (role ?kin {@self father|mother|fiancee|spouse|sibling ?kin}
                     {?kin home ?}
                     (select (policy first-match))
            (when (and -{?kin condition [k dead]} (!= ?kin ?partner)))
            (effects (maintain-proposal {@self CREATE-ENTITY [k confession-letter]}))))))

    ; A kin who is dead, who IS the partner, or whose home he cannot name, receives nothing -
    ; the impulse is spent either way, exactly as the single compose try used to spend it.
    (try
      (role ?partner {@self lover|HAVE-SEX-WITH ?partner /ever}
                     -{@self spouse ?partner /ever}
                     (select (policy first-match))
        (role ?kin {@self father|mother|fiancee|spouse|sibling ?kin}
                   (select (policy first-match))
          (when (or {?kin condition [k dead]}
                    (= ?kin ?partner)
                    -{?kin home ?}))
          (effects (set-outcome ?confess-letter /fail)))))
    ; The letter is in the post: the confession is made.
    (try
      (belief {@self send-mail ? ? /succ /caused_by ?confess-letter}
        (effects
          (spend-grievance ?confess-letter)
          (set-outcome ?confess-letter /succ))))
    (try
      (when (or (not (and {@self lover|HAVE-SEX-WITH ?partner /ever}
                          -{@self spouse ?partner /ever}))
                -{@self father|mother|fiancee|spouse|sibling ?}))
      (effects (set-outcome ?confess-letter /fail)))))
