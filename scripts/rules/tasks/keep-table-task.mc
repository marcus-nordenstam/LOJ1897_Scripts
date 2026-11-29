; ----------------------------------------------------------------------------
; keep-table ?home - be at ?home's table, its kitchen, until the table rises (table-rise-hour).
; Proposed by household-table-driver (drivers/household-table-driver.mc); the meal itself is
; the eat task's, served and eaten in the same kitchen.
; ----------------------------------------------------------------------------

(task {@self keep-table ?home}:?keep-table
  (belief-timeout 2 h)
  (tar [k unit] @object)
  (sequence
    (stage
      (bind (spatial ?home room [k kitchen]) ?table)
      (effects
        (if (not (spatial @self space ?table))
            (then (maintain-proposal {@self enter-room ?table})))))
    (stage
      (effects (maintain-proposal {@self DWELL ?table (table-rise-hour ?home)})))
    (stage
      (effects (set-outcome ?keep-table /succ)))))
