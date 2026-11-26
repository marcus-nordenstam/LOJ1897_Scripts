; talk-invariant I10 - a man hails one who has just taken leave of him only when it is worth more to
; him than the awkwardness of it (act-awkwardness, funcs/act-utility.mc): at want band or below, a hail
; begun within the hour after the other left, whose value before that cost did not exceed what the
; cost was at the hail's start. Judged at the hail itself, whatever proposed it.

; (rehail-cost-at-start ?hail ?partner) - what hailing ?partner cost @self when ?hail began, for
; ?partner's having taken leave of him before it (left-me); 0.0 when he had not, or when ?partner's
; hail of @self stands - the hails cross, which act-awkwardness exempts (hailed-by).
(define-func rehail-cost-at-start (?hail ?partner)
  (bind (left-me ?partner) ?left)
  (cond (case (not (is-belief ?left)) 0.0)
        (case (substantial (hail-state ?partner @self)) 0.0)
        (case (> (elapsed /seconds ?hail) (elapsed /seconds ?left)) 0.0)
        (else (rehail-awkwardness (+ /float (- (elapsed /seconds ?left) (elapsed /seconds ?hail)) 0)))))

(audit audit-no-rehail-after-leave
  (lint-waive utility-analysis)
  (belief {@self hail ?partner}:?hail
    (bind (rehail-cost-at-start ?hail ?partner) ?cost)
    (bind (bid ?hail) ?bid)
    (bind (+ (utility-value ?bid) (act-cost ?hail)) ?value)
    (when (and (> ?cost 0.0) (<= (utility-band ?bid) (utility-band want)) (>= ?cost ?value)))
    (effects
      (debug-print "talk-invariant I10 NO-REHAIL-AFTER-LEAVE: @self hailed ?partner at want band or below within the hour after his leaving, while the awkwardness cost ?cost exceeded its value ?value")
      (expect @false "talk-invariant I10 NO-REHAIL-AFTER-LEAVE: a man hailed one who had just left him"))))
