; The wedding-news gauntlet (wedding-news.mc) under the jump clock: unpresented, every walk a
; relocation.

(include "wedding-news.mc")

(define-list gauntlet
  setup wedding-news
  seeds 4242 4243 4244 4245
  end "1700-02-28"
  clock jump
  validate wedding-news-validate
  deadline 4)
