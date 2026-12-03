; ----------------------------------------------------------------------------
; put-away - a wife who heard her husband say he is no longer her husband (tasks/divorce-task.mc)
; has been put away: her own spouse bond ends and she knows herself a fallen woman.
; ----------------------------------------------------------------------------

(think put-away
  (lint-waive say-search)
  (belief {@self gender [k female]}
    (role ?husband {@self spouse ?husband}
                   {?husband SAY (msg ? {@i /not spouse @you}) @self /past}
      (effects
        (end-belief {@self spouse ?husband})
        (begin-belief {@self prototype [k fallen-woman]})))))
