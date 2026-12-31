; ----------------------------------------------------------------------------
; giving - a thing handed from one man to another is an exchange, offered in a talk and always
; answered (Merlin docs/plans/talk_and_top_task_design.md section 3). Each scenario seeds men into the states the
; corpus's own drivers key on; nothing here proposes (mlint gauntlet-purity). The funcs are written once
; here; giving-jump.mc runs them under the jump clock, giving-real.mc under the real clock, presented
; round the man who is thanked.
;
;   thanked     - a man who holds he owes another money calls on him at home; the other has no claim
;                 on him that he knows of and nothing else going: the money is a gift to him. He takes
;                 the hail it opens and the coins.
;   not-now     - the same, the man paid a man of means called by his shift as it begins: taking a gift
;                 is worth less to him than his work, and he turns the hail that offers it down naming
;                 his work.
; ----------------------------------------------------------------------------

(include "handling.mc")

; ?guest, who has seen ?host, stands by him in a room of ?host's home ?home.
(define-func giving-call-on (?host ?guest ?home)
  (movement-teach ?host ?guest)
  (movement-teach ?guest ?host)
  (handling-home-room ?home): ?room
  (handling-stand-in ?host ?room)
  (handling-stand-by ?guest ?host ?room))

(define-func giving-startup ()
  (seed-property)
  (nth 0 (env-entities pub-building)): ?pub-a
  (spatial ?pub-a space /env): ?town-a

  (movement-nth-home ?town-a 0): ?thanker-home
  (make-human ?thanker-home lower male): ?thanker
  (setup-cast thanker ?thanker)
  (movement-nth-home ?town-a 1): ?giver-home
  (make-human ?giver-home lower male): ?giver
  (setup-cast giver ?giver)

  (movement-nth-home ?town-a 2): ?busy-home
  (make-human ?busy-home middle male): ?busy
  (setup-cast busy ?busy)
  (handling-employ ?busy ?pub-a)
  (movement-nth-home ?town-a 3): ?caller-home
  (make-human ?caller-home lower male): ?caller
  (setup-cast caller ?caller)

  (initialize-minds)
  (handling-owe-held ?giver ?thanker)
  (handling-owe-held ?caller ?busy)
  (giving-call-on ?thanker ?giver ?thanker-home)
  (giving-call-on ?busy ?caller ?busy-home))

(define-func giving-validate ()
  (setup-cast thanker): ?thanker
  (setup-cast giver): ?giver
  (expect (> (acts ?giver give succ) 0) "thanked: the gift never changed hands")
  (expect (> (acts ?thanker receive succ) 0) "thanked: he never took the gift")
  (expect (= (acts ?thanker turn-down started) 0) "thanked: he turned the gift down")

  (setup-cast busy): ?busy
  (setup-cast caller): ?caller
  (expect (> (acts ?busy turn-down succ) 0) "not-now: he never turned the money down for his work")
  (expect (= (acts ?busy receive started) 0) "not-now: he took the money though his shift called him")
  (expect (> (acts ?caller pay fail) 0) "not-now: the payment did not fail on his refusal")

  (if (real-clock)
      (then (expect (presented-lod ?thanker) "thanked: not presented under the real clock"))))

(define-setup giving
  level "Theatres/demo_tech_level_v2.gr-scene"
  start "1700-01-01"
  presented thanker
  inhibit errands idle-go-home-driver get-acquainted-driver want-work
  make giving-startup)
