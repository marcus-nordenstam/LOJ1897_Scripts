; ----------------------------------------------------------------------------
; movement_blocks.mc - the movement blocks mlint holds the corpus to (walk-proposer,
; passage-crosser, movement-dest-plane): the one walk act and the tasks that may propose it, the
; one open act and the task that crosses a passage, and the movement tasks whose destination is
; what the man believes.
; ----------------------------------------------------------------------------

(define-list movement_blocks
  walk-act          WALK
  walk-proposer     go-to
  walk-proposer     enter-room
  walk-proposer     cross
  open-act          OPEN
  passage-crosser   cross
  mental-dest-mover go-to
  mental-dest-mover enter-room
  mental-dest-mover enter-building)
