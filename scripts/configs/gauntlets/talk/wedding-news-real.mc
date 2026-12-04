; The wedding-news gauntlet (wedding-news.mc) under the real clock: a morning, frame by frame at a
; locked dt, presented round the son who brings the news.

(include "wedding-news.mc")

(define-list config
  seeds 4242
  start 1700-01-19-06
  end 1700-01-19-12
  clock real
  fps 10
  presented finder
  level "Theatres/demo_tech_level_v2.grs"
  startup wedding-news-startup)

(define-list gauntlet validate wedding-news-validate deadline 4
  inhibit feel-charitable-driver want-worship-driver want-eat-out-pub-driver
          want-eat-out-restaurant-driver want-provisions-driver gamble-urge-driver
          bored-gamble-driver plan-occasion-driver plan-impromptu-supper-driver
          want-read-mail-driver want-putter-driver idle-go-home-driver
          get-acquainted-driver want-drink-driver want-work catch-up-driver)
