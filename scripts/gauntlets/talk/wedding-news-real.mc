; The wedding-news gauntlet (wedding-news.mc) under the real clock: a morning, frame by frame at a
; locked dt, presented round the son who brings the news.

(include "wedding-news.mc")

(define-list gauntlet
  setup wedding-news
  seeds 4242
  start "1700-01-19-06"
  end "1700-01-19-12"
  clock real
  fps 10
  validate wedding-news-validate
  deadline 4)
