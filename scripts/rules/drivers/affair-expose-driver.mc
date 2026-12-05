
(driver affair-expose-driver
  (cooldown 1 m try-once)
  (rng-stream incidents)

  (belief {@self infidelity-disposition ?infidelity-disposition}
              {@self age-band [k young-adult|middle-aged|mature|elderly]} {@self lover ?}
                   ; @self signs the denunciation - bind his OWN name for "Signed, ..".
              {@self name ?author_name}
    (role ?cheater {?cheater isa [k human], condition [k alive]}
      {@self lover ?cheater}
      ; @self names the cheater in the letter body (a name value, not the object).
      {?cheater name ?}
      (select (policy first-match))

      (declare-utility want)

      (role ?my-home {@self home ?my-home}

        ; Make the paper, pen it, post it - three deeds, each reading the world for what is done.
        (stable-or
          (try
            (role ?ltr [k denunciation-letter] (spatial @self can-reach ?ltr /env)
                                               {@self WRITE ?ltr ? /succ}
                                               -{@self send-mail ?ltr ? /succ}
              (role ?out [k outgoing-mail-stack] (within-place ?out ?my-home)
                (effects
                  (check (substantial (attr ?ltr writing)))
                  (check (substantial (attr ?ltr destination)))
                  (maintain-proposal {@self send-mail ?ltr ?out})))))

          ; The denunciation exposes the affair to the cheater's WRONGED SPOUSE - the one party it
          ; is meant to reach (they cohabit, so it lands in their shared pile and only the spouse
          ; reads it). No spouse, no betrayal to expose, and the gate simply never opens.
          (try
            (role ?ltr [k denunciation-letter] (spatial @self can-reach ?ltr /env)
                                               (unsubstantial (attr ?ltr writing))
              (role ?betrayed {?cheater spouse ?betrayed} {?betrayed name ?betrayed-name}
                              (select (policy first-match))
                (role ?cheater-home {?cheater home ?cheater-home} {?cheater-home address ?cheater-address}
                                    (select (policy first-match))
                  (when -{?betrayed condition [k dead]})
                  (effects
                    (maintain-proposal
                      {@self write-doc ?ltr
                             (msg /written
                                          {?cheater lover @self}
                                          [/addressee ?betrayed-name /address ?cheater-address /author ?author_name])}))))))

          (try
            (when (latch-eval (chance (* 0.3 ?infidelity-disposition))))
            (effects (maintain-proposal {@self CREATE-ENTITY [k denunciation-letter]}))))))))
