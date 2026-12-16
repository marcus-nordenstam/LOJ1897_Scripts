; ----------------------------------------------------------------------------
; read-at ?home - an hour with a book in the study of his home, for a bored or a crowded man
; (drivers/household-driver.mc): a book off the shelf, the one he likes best the likeliest, read,
; then the rest of the hour sat there.
; ----------------------------------------------------------------------------

(task {@self read-at ?home}:?read-at
  (belief-timeout 30 min)
  (construed-act play-act)
  (tar ^structure|^space)
  (running-requirements (stands-in-room-of study ?home))
  (sequence
    (stage
      (role ?book ^book (= (spatial ?book space) (spatial ?home room study))
                           (select (score (book-appeal (kind ?book))) (policy roulette)))
      (effects (maintain-proposal {@self read-doc ?book})))
    (stage
      (effects (maintain-proposal {@self DWELL (spatial @self space) (+ (time hour) 1)})))
    (stage
      (effects (set-outcome ?read-at /succ)))))

; How strongly @self is drawn to a book of ?genre on his shelf.
(define-func book-appeal (?genre)
  (+ k-drink-appeal-floor (+ 1.0 (stance ?genre warmth))))
