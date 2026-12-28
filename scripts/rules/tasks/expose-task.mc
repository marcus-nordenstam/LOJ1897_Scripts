; ----------------------------------------------------------------------------
; expose ?victim - @self tells ?victim's liaison to someone ?victim keeps it from, the wronged spouse
; first (exposure-hearer, funcs/exposure.mc): the line's pursuit finds her and hails her
; (drivers/say-driver.mc). Done when it is said; the crime row records it. ?victim learns of it only
; when it comes back to him (intenders/confront-betrayal-intender.mc, thinks/deduce-exposed-think.mc).
; ----------------------------------------------------------------------------

(task {@self expose ?victim}:?expose
  (belief-timeout 30 min)
  (flags news-worthy gossip-worthy) (tell-rank 6)
  (tar @pattern)
  (construed-act expose-act betray-act wrong-act) (contradicts privacy)
  (preemptive-or
    (try
      (belief {@self SAY (msg {?victim lover ?}) ? /succ /(caused-by ?expose)}
        (effects
          (record-crime @self ?victim expose expose @u @u)
          (set-outcome ?expose /succ))))
    (try
      (belief (substantial (exposable-affair ?victim)))
      (bind ?affair (exposable-affair ?victim))
      (bind ?partner ?affair.target)
      (bind ?hearer (exposure-hearer ?affair))
      (declare-utility always-pick)
      (effects (maintain-intent {@self intent {@self SAY (msg /utterable {?victim lover ?partner}) ?hearer}})))
    (try
      (effects (set-outcome ?expose /fail)))))
