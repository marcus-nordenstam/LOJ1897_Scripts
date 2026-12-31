; ----------------------------------------------------------------------------
; shopkeeping - whoever runs a shop, proprietor or clerk, takes stock once a month
; (tasks/take-stock-task.mc) and keeps a till in it (tasks/open-till-task.mc). Taking stock
; is how the keeper's beliefs about his shelves stay honest; the shop's stock is the only
; source of goods, so it cannot wait on the labour market hiring clerks. What he does behind his counter
; is his shift's (tasks/work-task.mc).
; ----------------------------------------------------------------------------

(driver plan-stocktake-driver
  (cooldown 1 m try-until-succ)
  (rng-stream behaviour)
  (belief {@self age-band youth|young-adult|middle-aged|mature|elderly}
    (role ?job {@self job ?job}
      (role ?org {?job org ?org}
        (role ?wp {?org workplace ?wp}
          (belief (is-a ?wp shop) (is-a ?org business))
          (bind ?last-stocktake (last-of <{@self STOCKTAKE /succ /ever}>:@o))
          (when (>= (days-since ?last-stocktake) 1))
          (declare-utility duty)
          (effects (maintain-proposal {@self take-stock ?wp})))))))

; A shop its keeper stands in with no till he knows of gets one: buyers pay into it.
(driver plan-open-till-driver
  (belief {@self age-band youth|young-adult|middle-aged|mature|elderly}
    (role ?job {@self job ?job}
      (role ?org {?job org ?org}
        (role ?wp {?org workplace ?wp} (within-space @self ?wp)
          (role -?coins ^pile <of-coin ?coins>
                            (within-space ?coins ?wp)
                            (unknown (spatial ?coins gripped-by)))
          (belief (is-a ?wp shop) (is-a ?org business))
          (declare-utility duty)
          (effects (maintain-proposal {@self open-till ?wp})))))))
