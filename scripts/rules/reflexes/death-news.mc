; ----------------------------------------------------------------------------
; death-news - who carries word of a death to those close to the dead. Each of his close ties who
; learns of it, however he learns it, owes it to the dead man's other close ties (kin tell kin); the
; priest the burial falls to owes it to them by his office (reflexes/obligation-burial.mc). Nobody
; else owes it, the man who found the body included. Each owes it only to the ties of the dead he
; knows of, as he holds them: a man he has seen, so he can seek him out, holds alive, and does not take
; to know it already (owe-death-news). The say driver carries it (drivers/say-obligation-driver.mc),
; the news the very opening of his hail.
; ----------------------------------------------------------------------------

(reflex {?dead condition [k dead]}:?death
  (lint-waive reflex-duplicate-pattern)
  (when (close-tie @self ?dead))
  (effects (owe-death-news ?dead ?death ?death)))

; (close-tie ?a ?b) - @self holds ?a and ?b close: a bond under close-ties either way between them, or
; both of one family (funcs/family.mc), a couple and their children. A tie decides a duty, never a
; feeling.
(define-func close-tie (?a ?b)
  (or (substantial (any {?a (labels-named-under [k close-ties]) ?b /ever}))
      (substantial (any {?b (labels-named-under [k close-ties]) ?a /ever}))
      (share-family ?a ?b)))

; (share-family ?a ?b) - @self holds ?a and ?b members of one family, now or before a death ended it.
(define-func share-family (?a ?b)
  (bind @false ?shared)
  (for-each ?membership (every {? member ?a /ever})
    (if (substantial (any {?membership.subject member ?b /ever}))
        (then (bind @true ?shared) (break))))
  ?shared)

; (owe-death-news ?dead ?death ?cause) - @self owes word of ?death, the belief that ?dead is dead, to
; each close tie of ?dead he holds (close-tie) whom he has seen, holds alive and does not take to know
; it, unless he owes it him already; ?cause is what obliges him.
(define-func owe-death-news (?dead ?death ?cause)
  (bind (clausify ?death) ?fact)
  (for-each ?tie-bond (every {?dead (labels-named-under [k close-ties]) ? /ever})
    (owe-death-news-to ?tie-bond.target ?dead ?fact ?cause))
  (for-each ?tie-bond (every {? (labels-named-under [k close-ties]) ?dead /ever})
    (owe-death-news-to ?tie-bond.subject ?dead ?fact ?cause))
  (for-each ?membership (every {? member ?dead /ever})
    (bind ?membership.subject ?family)
    (for-each ?member (every {?family member ?})
      (owe-death-news-to ?member.target ?dead ?fact ?cause))))

; (owe-death-news-to ?tie ?dead ?fact ?cause) - owe-death-news's test and obligation for one tie.
(define-func owe-death-news-to (?tie ?dead ?fact ?cause)
  (if (and (is-object ?tie)
           (neq ?tie @self)
           (neq ?tie ?dead)
           (perceived ?tie)
           (unsubstantial (any {?tie condition [k dead]}))
           (not (knows ?tie ?fact))
           (none {@self obligation {@self SAY ? ?tie} ?tie}))
      (then (begin-belief {@self obligation {@self SAY (msg /utterable {?dead condition [k dead]}) ?tie} ?tie
                           /caused_by ?cause}))))
