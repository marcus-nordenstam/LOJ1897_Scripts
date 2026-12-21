; ----------------------------------------------------------------------------
; daily-review.mc - what his night makes of the day he lived: the (define-func /sleep ..)s that read
; a whole day of his memories, run once a night in every mind (mind_sleep), never in a think.
; ----------------------------------------------------------------------------


; review-daily-copresence (define-func /sleep) - the company he kept that day deepens what he already
; feels: a familiar man he SAW that day, who shares a place with him - his home, the workplace of the
; org he works for, a club he belongs to (shared-places, funcs/friendship.mc) - where he spent
; k-copresence-hours or more of the day, he feels warmer toward when he leans warm, colder when he
; leans cold, by k-copresence-warmth, once however many places they share. One he feels nothing for
; stays so, since company alone starts no liking. The hours are read off his own memories.
(define-func /sleep review-daily-copresence ()
  (bind (concat) ?dr-felt)
  (for-each ?dr-shared (shared-places)
    (if (spent-hours-at (nth 0 ?dr-shared) k-copresence-hours)
        (then
          (for-each ?dr-other (nth 1 ?dr-shared)
            (if (and (neq ?dr-other @self) (not (in-list ?dr-felt ?dr-other))
                     (> (familiarity ?dr-other k-copresence-seen-days) 0.0) (familiar ?dr-other))
                (then
                  (bind (stance ?dr-other warmth) ?dr-lean)
                  (if (neq ?dr-lean 0.0)
                      (then
                        (feel-stance ?dr-other warmth
                                     (flip (> ?dr-lean 0.0) k-copresence-warmth (- 0.0 k-copresence-warmth)))
                        (bind (concat ?dr-felt [?dr-other]) ?dr-felt))))))))))

; (spent-hours-at ?place ?hours) - in ?hours or more of the k-hours-per-day hours before now an act
; of @self's he remembers was placed in ?place, a building or a unit. It looks back hour by hour and
; stops as soon as the answer is known either way.
(define-func spent-hours-at (?place ?hours)
  (bind (+ /float 0.0 ?hours) ?sh-need)
  (bind 0.0 ?sh-found)
  (bind 0.0 ?sh-back)
  (bind @false ?sh-spent)
  (repeat k-hours-per-day
    (bind (interval (- (time seconds) (seconds (+ ?sh-back 1.0) h)) (- (time seconds) (seconds ?sh-back h)))
          ?sh-slot)
    (if (substantial (any {@self ? ? /(at ?) /(during ?sh-slot)} (where (within-place (place-of @o) ?place))))
        (then (bind (+ ?sh-found 1.0) ?sh-found)))
    (bind (+ ?sh-back 1.0) ?sh-back)
    (if (>= ?sh-found ?sh-need)
        (then (bind @true ?sh-spent) (break)))
    (if (< (+ ?sh-found (- k-hours-per-day ?sh-back)) ?sh-need)
        (then (break))))
  ?sh-spent)

; The days back a man must have last seen another for the day's review to count him as met that day.
(define-const k-copresence-seen-days 1)
