; ----------------------------------------------------------------------------
; introduce ?a ?b - @self makes ?a known to ?b, whom she knows where to find: she
; goes to him until she sees him beside her (a wall between them is not beside), brings ?a to her
; there (CONVEY), and says one introduction to ?b, ?a beside her -
; "Ann, this is your sister Mary, and Mary, this is your brother .." - the bonds told inside it, each
; pointed out as it is heard ((this ..)), so each holds the one he sees. A child and its parent, or
; brothers and sisters, the bond each stands in to the other named as @self knows them
; (what-kin-bond). It succeeds when the line is said.
; ----------------------------------------------------------------------------

(task {@self introduce ?a ?b}:?introduce
  (belief-timeout 1 h)
  (flags conversation)
  (tar [k human] @object)
  (aux [k human] @object)
  (preemptive-or
    (try
      (belief {@self SAY (formulaic introduction ?..) /succ /caused_by ?introduce}
        (effects (set-outcome ?introduce /succ))))
    (try
      (when (or (not (spatial ?b co-located @self /env)) (not (visible ?b))))
      (effects (maintain-proposal {@self go-to ?b [k talk-distance]})))
    (try
      (when (not (spatial ?a co-located @self /env)))
      (effects (maintain-proposal {@self CONVEY ?a})))
    (try
      (when (visible ?a) (visible ?b))
      (bind (what-kin-bond ?b ?a) ?bond-to-a)
      (bind (what-kin-bond ?a ?b) ?bond-to-b)
      (effects
        (maintain-intent {@self intent {@self SAY (formulaic introduction
                                          (msg /utterable {(this ?b) ?bond-to-a (this ?a)} {(this ?a) ?bond-to-b (this ?b)}))
                                        ?b}})))))

; The bond that names ?y as ?x's kin, as @self holds them: father or mother when he holds ?y ?x's
; parent, son or daughter when he holds ?x ?y's parent, else brother or sister.
(define-func what-kin-bond (?x ?y)
  (kin-label (cond (case (substantial (any {?x parent ?y})) parent)
                   (case (substantial (any {?x child ?y})) child)
                   (else sibling))
             ?y))
