; ----------------------------------------------------------------------------
; The law's cases (open-case, rules/tasks/report-crime-task.mc): each kept with its evidence box in
; the evidence room.
; ----------------------------------------------------------------------------

; (evidence-room) - where the law keeps its evidence boxes: until a level has an evidence room, the
; plain room of its first pub.
(define-func evidence-room ()
  (bind @nothing ?evr-room)
  (for-each ?evr-part (spatial (head (env-entities [k pub-building])) rooms /env)
    (if (eq (kind ?evr-part) [k room]) (then (bind ?evr-part ?evr-room))))
  ?evr-room)

; (open-report-case ?focus) - a report of the crime ?focus names is made, and with a player in the
; world the law opens its case.
(define-func /inline open-report-case (?focus)
  (if (substantial (the-player))
      (then (open-case ?focus [k evidence-box] (evidence-room)))))
