; belonging - how well the people he is bound to meet the sociability need. Each counts once, at his
; strongest bond: his spouse x2, a close friend x2, any other friend x1, his children (capped 5), his
; parents (capped 2) and his siblings (capped 4) x1 - so a wife who is also his friend counts as his
; wife, and a brother who is his friend as his brother.
; Need = 1 + Extraversion x 5 (Extraversion = the mean of enthusiasm + assertiveness);
; belonging falls 0.18 per unit of unmet need.
(think classify-belonging
  (cooldown 1 m try-once)
  (belief {@self enthusiasm ?enthusiasm}
              {@self assertiveness ?assertiveness}
    (effects
      (begin-belief {@self belonging
                     (clamp (- 1.0 (* (max (- (+ 1.0 (* (* (+ ?enthusiasm ?assertiveness) 0.5) 5.0))
                                              (bound-company))
                                          0.0) 0.18)) 0.0 1.0)}))))

; (bound-company) - the people @self is bound to, each once at his strongest bond, as belonging weighs
; them.
(define-func bound-company ()
  (bind ?company (* 2.0 (prob {@self spouse ?})))
  (for-each ?close (every {@self close-friend ?})
    (if (unsubstantial (any {@self spouse ?close.target}))
        (then (bind ?company (+ ?company 2.0)))))
  (bind ?siblings 0.0)
  (for-each ?sibling (every {@self sibling ?})
    (if (unsubstantial (any {@self close-friend ?sibling.target}))
        (then (bind ?siblings (+ ?siblings 1.0)))))
  (+ (+ ?company (count-friends-apart))
     (+ (min (count (every {@self child ?}) /float) 5.0)
        (+ (min (count (every {@self parent ?}) /float) 2.0) (min ?siblings 4.0)))))

; (count-friends-apart) - how many friends @self has besides his spouse, his close friends and his
; parents, children and siblings.
(define-func count-friends-apart ()
  (bind ?friends 0.0)
  (for-each ?friend (every {@self friend ?})
    (if (unsubstantial (any {@self spouse|close-friend|parent|child|sibling ?friend.target}))
        (then (bind ?friends (+ ?friends 1.0)))))
  ?friends)

; (count-close-friends-apart) - how many close friends @self has besides his spouse and his siblings.
(define-func count-close-friends-apart ()
  (bind ?close 0.0)
  (for-each ?close-friend (every {@self close-friend ?})
    (if (unsubstantial (any {@self spouse|sibling ?close-friend.target}))
        (then (bind ?close (+ ?close 1.0)))))
  ?close)
