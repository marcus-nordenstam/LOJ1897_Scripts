; DORMANT - this lane never ran; revived on the doc-table deeds / articles with its own gauntlet.
;; ----------------------------------------------------------------------------
;; join-roll ?roll - THE one dumb membership-write: file @self's row onto the club roll
;; ?roll the proposing task resolved (perceived at the club's premises). Pen changes
;; paper; WHICH roll is the task's decision, handed in on the pattern. A club has MEMBERS,
;; so a row is all there is - no vacant line to fill, no post, no rank.
;; ----------------------------------------------------------------------------

;(action {@self JOIN-ROLL ?roll}:?JOIN-ROLL
;  (motor body-motor)
;  (duration (seconds 15 min))
;  (effects
;    (check (spatial ?roll co-located @self))
;    (if (not (table-match (attr ?roll writing) member (name @self)))
;        (then (table-add ?roll member (name @self) joined-date (time date))))
;    (set-outcome ?JOIN-ROLL /succ)))
