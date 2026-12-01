; Presented, a man who places himself in a talk - he hailed into it - does not stand still and speak from
; further than k-talk-spot-far-m of whom he speaks to while a place by him is there to walk to
; (talk-place-off), once he has had time to take it.


; (place-to-take ?talk) - a place by whom @self talks to in ?talk is there for him to walk to.
(define-func place-to-take (?talk)
  (bind (talk-place-off ?talk) ?place)
  (or (is-spot ?place) (is-object ?place)))

(audit audit-talk-from-afar
  (lod presented)
  (belief {@self SAY ? ?audience}:?SAY -{@self WALK ?}
    (bind (what-talk @self) ?talk)
    (bind (any {?talk participant @self}) ?part)
    (when (and (= (elapsed /seconds ?SAY) 0)
               (is-object ?audience)
               (is-a ?audience [k human])
               (in-same-talk @self ?audience)
               (unsubstantial (caused-by ?part {@self take-up ? /ever}))
               (> (elapsed /seconds ?part) k-talk-spot-grace-s)
               (> (distance @self ?audience) k-talk-spot-far-m)
               (place-to-take ?talk)))
    (effects
      (bind (distance @self ?audience) ?metres)
      (debug-print "talk spot: @self spoke to ?audience from ?metres m in ?talk")
      (expect @false "talk spot: a man spoke from beyond 3 m once he could have taken his place"))))

; How long a man who places himself in a talk may talk from where he joined it before he stands in his
; spot, and how many walks one placing in a talk takes at most (thinks/audit/audit-talk-*.mc).
(define-const k-talk-spot-grace-s 60)
