; ----------------------------------------------------------------------------
; confide-driver (driver). A grown NPC with a calling and a friend comes out with his
; calling: at most once a month, on a roll weighted by his enthusiasm (a (when) gate, a
; roll never being a role filter), he forms the intent to SAY "I am called to <calling>",
; which drivers/say-driver.mc pursues. The line is addressed to nobody (`_`, a broadcast),
; so it is said where he stands and everyone within its earshot hears it - his friend only
; if he is there. Each hearer holds the fact sourced to {@self SAY ..} (adopt-heard-msg,
; funcs/speech.mc), so he knows who told him. The rarest of the talk rules, so the lowest
; chance.
;
; `calling` is kind-valued ({@self calling [k medicine]}); the belief section binds that
; kind into ?domain, and nl-utterable-msg puts it in the line.
; ----------------------------------------------------------------------------


(driver confide-driver
  (cooldown 1 m try-once)
  (rng-stream behaviour)

  ; @self the discloser: old enough to hold a calling (grown >= 16), actually
  ; has one (the filter fire-binds the calling KIND into ?domain for the line),
  ; and has a friend to confide in.
  (belief {@self enthusiasm ?enthusiasm}
              {@self age-band [k youth|young-adult|middle-aged|mature|elderly]}
              {@self calling ?domain}
              {@self friend ?}

    ; Roll the disclosure - once per discloser per month, weighted by extraversion.
    (when (latch-eval (chance (* 0.08 (+ 0.5 ?enthusiasm)))))

    (declare-utility want)

    (effects
      (nl-utterable-msg "I am called to ?domain"): ?msg
      (maintain-intent {@self intent {@self SAY ?msg _}}))))
