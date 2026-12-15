; ----------------------------------------------------------------------------
; busy-decline-offer (driver). An offer he would take for what it is to him
; (drivers/answer-offer-driver.mc) that task selection puts below something he is doing, he turns down
; at once: what outbid taking it is his reason, named in his refusal ("Not now, ..", under-way), as a
; hail is turned down (drivers/busy-decline-driver.mc). His giver holds him busy; he owes no hail back,
; the offer having said what the giver came for (errand-told, funcs/talk.mc). An offer he takes by a
; reason is declined the same way when something keener outbids even that, and one outbid by a word of
; his own waits for it.
; ----------------------------------------------------------------------------

(driver busy-decline-offer-driver
  (role ?exchange (bb-public-every ?exchange bbk-offer @self)
    (role ?giver (bb-public-read-rec ?exchange bbk-offer @self giver)
      (bind (outbids {@self receive ?giver}) ?away)
      (when (and (offered-by ?giver) (in-same-talk @self ?giver) (substantial ?away)
                 (not (in-exclusive-group ?away verbal-act))))
      (declare-utility unbeatable)
      (effects
        (bind (under-way ?away) ?reason)
        (maintain-proposal {@self turn-down ?giver (formulaic [k excused-offer-refusal] ?reason)} /quit-trying-on-fail)))))
