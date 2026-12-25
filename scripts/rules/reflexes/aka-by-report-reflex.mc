; A man @self comes to know from a line, or whose name he comes to hold more of, is weighed at once
; against the men in the teller's circle (link-by-report, funcs/aka.mc); what only becomes clear later
; is the night's (review-identities).
(reflex {?man name ?name}
  (lint-waive reflex-duplicate-pattern)
  (when (or (dirty-born) (dirty-edited)))
  (when (reported ?man))
  (effects (link-by-report ?man)))
