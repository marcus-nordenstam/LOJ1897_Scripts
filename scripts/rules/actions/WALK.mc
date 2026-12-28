; ----------------------------------------------------------------------------
; WALK - the one travel act, at both LODs. The tasks reason about the destination - go-to walks
; him inside his domain or into the next one, cross takes him through one passage - and WALK
; gets there. ?dest is a SPOT and nothing else - a point on a floor one man can stand on and
; hold, so arrival is his centre standing on that point across the floor, and there is no box
; centre to mistake for a floor. A spot he cannot close in on is refused and the walk fails, so
; his proposer finds him another. Every proposer is go-to or cross (mlint walk-proposer).
;
; HOW FAST: his body's own pace (body-pace, looks.mc: his stride at the pace his gait allows) times
; how hard he pushes (walk-push), which the walk reads off how pressing it is (hurried, funcs/pace.mc),
; times the (movement-speed ..) the act declares; the act sets it at its start
; (set-movement-pace), and a walk nobody watches takes as long as that speed would.
;
; WHEN HE IS THERE is this act's to say and no other's: ?proximity is what the walk is for - on-spot,
; in-space, the space ?dest is in, or the nearness to what its go-to goes to - and (stands ..), funcs/proximity.mc, is the measure.
; Whoever sent him takes this act's outcome for its own.
;
; The WORLD decides where a walk stops, never what he believes: a way that crosses a passage the
; world holds shut or locked stops before it, he sees it there, and the walk fails with the
; passage seen - his proposer crosses it on the next look.
;
; ONE body, and the branch sits at the movement write and nowhere else, on the CLOCK first and
; the LOD second. Under the jump clock nothing happens between instants: the act's one cap tick
; relocates him - onto the spot, or before the first passage the world bars on every way there -
; and the cap commits /succ. Under the real clock a PRESENTED man on a navmesh navigates: the
; walk is planned as he sees the world now, the body steers the character at the next unpassed
; waypoint every frame, re-plans when he sees a door it crosses shut, and on arrival relocates him
; onto the spot and sets its own /succ; when the only way lies through a barrier he sees shut,
; the walk ends /fail with the barrier seen. A presented man is never relocated: a
; walk the planner cannot plan fails. An unpresented man under the
; real clock relocates at the cap tick as under the jump clock. So the duration is clock- and
; LOD-aware: the scheduled path needs a cap, since that
; tick IS the act, and the steered path must not have one, or it would commit /succ at the
; estimate with the man still in the street.
;
; The PLAYER walks this act too, injected with no spot: his keys put a heading on the act
; every frame and (steer-heading ..) walks it, so key release is what ends him.
; ----------------------------------------------------------------------------


(define-func walk-navigates ()
  (and (real-clock) (presented-lod)))

; When the movement task this walk serves began, or the walk itself when nothing proposed it (an
; injected walk): a barrier he has seen shut since then bars its route.
(define-func walk-since (?WALK)
  (caused-by ?WALK {@self go-to|cross ?}): ?ws-mover
  (start-time (flip (substantial ?ws-mover) ?ws-mover ?WALK)))

; The go-to that sent him on this walk is told, once, when he comes within k-go-walk-within-m of
; ?dest, so a man it has running or hurrying walks the last of the way.
(define-func /inline walk-closing (?WALK ?dest ?offset)
  (caused-by ?WALK {@self go-to ?}): ?go-to
  (if (and (substantial ?go-to)
           (<= ?offset k-go-walk-within-m)
           (bb-none ?go-to bbk-closing ?dest))
      (then (bb-write ?go-to bbk-closing ?dest)
            (set-movement-pace @self (body-pace @self)))))

; What the walk told the go-to that sent it goes with the walk.
(define-func walk-closed (?WALK)
  (caused-by ?WALK {@self go-to ?}): ?go-to
  (if (substantial ?go-to)
      (then (bb-clear ?go-to bbk-closing))))

; He is there: on ?dest, in its space, or already as near what his go-to goes to as ?proximity asks.
(define-func walk-arrived (?WALK ?dest ?proximity)
  (cond (case (stands on-spot ?dest) @true)
        (case (eq ?proximity on-spot) @false)
        (case (eq ?proximity in-space) (eq (spatial @self space /env) (spatial ?dest space /env)))
        (else (stands ?proximity (caused-by ?WALK {@self go-to ?}).target))))

; Ends the walk when he is there, on the spot itself when he stands at it; @true when it did.
(define-func walk-arrive (?WALK ?dest ?proximity)
  (bind ?there (walk-arrived ?WALK ?dest ?proximity))
  (if ?there
      (then (if (stands on-spot ?dest) (then (relocate @self ?dest)))
            (set-outcome ?WALK /succ)))
  ?there)

; How hard he pushes: a pressing walk he hurries, a run at a jog, and he walks the last of a go-to's
; way at his own pace.
(define-func walk-push (?WALK ?dest)
  (cond (case (not (is-npc)) 1.0)
        (case (eq ?WALK.label RUN) k-hurried-run-push)
        (case (not (hurried ?WALK)) 1.0)
        (case (and (substantial (caused-by ?WALK {@self go-to ?}))
                   (<= (stand-offset @self ?dest) k-go-walk-within-m)) 1.0)
        (else k-hurried-walk-push)))

; Where the world stops a walk nobody watches: before the first passage it bars on every way to
; ?dest, which he sees there, failing the walk - else on ?dest itself.
(define-func walk-relocate (?WALK ?dest)
  (way-barrier-spot @self ?dest (walk-since ?WALK)): ?stop
  (if (is-spot ?stop)
      (then (way-barrier @self ?dest (walk-since ?WALK))
            (relocate @self ?stop)
            (set-outcome ?WALK /fail))
      (else (relocate @self ?dest))))

; (walk-pace ?push) - the pace @self's walk goes at, as a share of the speed it declares: his body's,
; pushed ?push times.
(define-func walk-pace (?push)
  (* (body-pace @self) ?push))

; (walk-minutes ?WALK ?dest ?push) - the minutes a walk nobody watches takes to ?dest: the town's walk
; there, at the speed this one goes.
(define-func walk-minutes (?WALK ?dest)
  (/ (* (travel-minutes @self ?dest k-default-errand-min) k-walk-speed-mps)
     (* (declared-speed ?WALK) (walk-pace (walk-push ?WALK ?dest)))))

(action {@self WALK ?dest ?proximity}:?WALK
  (flags happening movement walking procedural-locomotion-proc)
  (construed-act exertion-act)
  (motor legs-motor)
  (tar @excl)
  (belief-timeout 600)
  (presentation
    (movement-speed k-walk-speed-mps)
    (delib-turn-speed k-walk-delib-turn-rate)
    (acceleration k-walk-accel-mps2)
    (preroll 0.0) (in 0.2) (player-in 0.0) (out 0.4))
  (duration
    (cond (case (and (real-clock) (presented-lod)) procedural)
          (else (seconds (max k-go-travel-floor-min (walk-minutes ?WALK ?dest)) min))))

  ; A presented walk starts its search now, so the first effects tick already has a plan to
  ; poll. The player walks where his keys point, to no spot at all.
  (init
    (derive-gait @self)
    (set-movement-pace @self (walk-pace (walk-push ?WALK ?dest)))
    (if (is-npc)
        (then (check (is-spot ?dest))
              (check (is-a ?proximity proximity))
              (walk-arrive ?WALK ?dest ?proximity)
              (if (walk-navigates)
                  (then (nav-ensure-path @self ?dest (walk-since ?WALK)))))))

  (effects
    (cond
      (case (not (is-spot ?dest))
        (steer-heading @self))
      (case (jump-clock)
        (walk-relocate ?WALK ?dest))
      (case (not (presented-lod))
        (walk-relocate ?WALK ?dest))
      (else
        ; Re-planned when the goal drifts or he sees a door it crosses shut; otherwise a
        ; report. While the search is pending or working he does NOTHING this tick - no
        ; fallback steering through unknown space, which is the point of the async search.
        (switch (nav-ensure-path @self ?dest (walk-since ?WALK))
          (on failed (set-outcome ?WALK /fail))
          (on blocked
            (nav-barrier @self)
            (set-outcome ?WALK /fail))
          (on ready
            (nav-steer-target @self ?dest):?steer
            (stand-offset @self ?dest): ?offset
            (stand-offset @self ?steer): ?to-steer
            (if (not (walk-arrive ?WALK ?dest ?proximity))
                (then
                  (walk-closing ?WALK ?dest ?offset)
                  ; The closest he has come to the point he steers at, and how long since he last
                  ; came closer: a road winds away from the spot it leads to, and a new steer point
                  ; starts the count again.
                  (if (or (bb-none ?WALK bbk-steer)
                          (not (eq (bb-read ?WALK bbk-steer) ?steer))
                          (< ?to-steer (- (bb-read ?WALK bbk-closest) k-walk-lock-progress-m)))
                      (then (bb-write ?WALK bbk-steer ?steer)
                            (bb-write ?WALK bbk-closest ?to-steer)
                            (bb-write ?WALK bbk-stalled 0.0))
                      (else (bb-write ?WALK bbk-stalled (+ (bb-read ?WALK bbk-stalled) (act-dt)))))
                  (if (> (bb-read ?WALK bbk-stalled) k-walk-lock-seconds)
                      (then (mark-unreachable-spot ?dest)
                            (set-outcome ?WALK /fail))
                      (else (move @self ?steer)
                            (steer-to @self ?steer ?dest)
                            (walk-arrive ?WALK ?dest ?proximity))))))))))

  ; Runs on every end, and cancels only while this act still owns the plan: a cease
  ; that fires after the OUT fade must not clobber a successor's route. The scratch the body
  ; kept on the act goes with it, so the emptied blackboard is reclaimed instead of living on
  ; with the memory of the walk.
  (cease (nav-cancel @self ?WALK)
         (bb-clear ?WALK bbk-steer)
         (bb-clear ?WALK bbk-closest)
         (bb-clear ?WALK bbk-stalled)
         (walk-closed ?WALK)))

; Minimum minutes a `go` act occupies, even for a ~0-distance hop (a venue right next
; door, or a re-go to where you already stand). Floors the completion cadence so an NPC
; cannot re-deliberate every simulated minute - defense-in-depth against destination
; thrash. Small enough not to distort real travel; the real fix for "why re-go at all"
; is the arriving chain firing its purpose act (see at-place-kind).
(define-const k-go-travel-floor-min 1.0)

; THE STEERED WALK. The pace a man holds on foot (m/s), the same at both hosts: Merlin's
; (move ..) steps at it, and Grym's character integrator settles at it. And the NAV-STEERED
; turn rates (rad/s) - the player's input responsiveness is his own and never read from here.
(define-const k-walk-speed-mps 1.4)

(define-const k-walk-delib-turn-rate 4.0)

; How fast a steered man gets up to pace (m/s^2): a run's is a sprinter's start, at its pace in
; about 0.7 s, and the walk and the debug sprint take as long to reach theirs.
(define-const k-walk-accel-mps2 2.0)

; A walker who has not drawn this much closer to his spot in walk_lock_seconds cannot get
; onto it: something stands in the way, so the spot is refused and the walk fails, and
; whoever wanted him there finds him another.
(define-const k-walk-lock-progress-m 0.05)

(define-const k-walk-lock-seconds 3.0)
