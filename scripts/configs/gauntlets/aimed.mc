; The aimed gauntlet: an act done to a man, seen by him. An observable act whose target is a man who
; can see its actor as it begins is put on his own board (bbk-aimed-at), so he looks at its actor then
; and as it ends - whatever else he is doing, presented or not, on either clock. Its laws:
;   - the man it is aimed at sees it begin, whatever the timing of his own looks;
;   - what he believes of it ends as it ends, with its outcome - nothing he saw outlives the act;
;   - an onlooker it is not aimed at is told nothing: what he sees of it is his own looking, and
;     whatever he does see ends as it ends too.
; The act is the flirt, the one the corpus's own drivers aim at a man from seeded state alone: in each
; of two homes far apart a suitor fancies the woman under his roof, and a lodger lives with them.
; Seeds state only; the validate func reads.

(include "talk/talk.mc")

; (aimed-court ?suitor ?beloved) - ?suitor counts ?beloved a friend and fancies her.
(define-func aimed-court (?suitor ?beloved)
  (enter-mind ?suitor)
  (observe ?beloved): ?ac-beloved
  (begin-belief {@self friend ?ac-beloved})
  (feel-stance ?ac-beloved attraction 2.5)
  (exit-mind))

(define-func aimed-startup ()
  (seed_property)
  (talk-first-home): ?home
  (talk-far-home ?home): ?far-home
  (make-human ?home [k lower] [k male]): ?suitor
  (cast suitor ?suitor)
  (make-human ?home [k lower] [k female]): ?beloved
  (cast beloved ?beloved)
  (make-human ?home [k lower] [k male]): ?lodger
  (cast lodger ?lodger)
  (make-human ?far-home [k lower] [k male]): ?suitor-u
  (cast suitor-u ?suitor-u)
  (make-human ?far-home [k lower] [k female]): ?beloved-u
  (cast beloved-u ?beloved-u)
  (make-human ?far-home [k lower] [k male]): ?lodger-u
  (cast lodger-u ?lodger-u)
  (initialize-minds)
  (talk-household ?home)
  (talk-household ?far-home)
  (aimed-court ?suitor ?beloved)
  (aimed-court ?suitor-u ?beloved-u))

; (aimed-laws ?suitor ?beloved ?lodger) - the laws of one home.
(define-func aimed-laws (?suitor ?beloved ?lodger)
  (bind (in-mind ?suitor (substantial (any {@self flirt ? ? /pres}))) ?flirting)
  (bind (> (acts ?suitor flirt started) 0) ?flirted)
  (bind (> (acts ?suitor flirt succ) 0) ?flirt-done)
  (expect ?flirted "aimed: he never flirted")
  ; The man it is aimed at sees it begin.
  (expect (in-mind ?beloved (substantial (any {?suitor flirt ?beloved /ever}))) "aimed: she never saw his flirt")
  (expect (in-mind ?beloved (substantial (any {?suitor fancy ?beloved /likely}))) "aimed: she does not take him to fancy her")
  ; Nothing she saw outlives it: running in her mind only while it runs, ended with its outcome.
  (expect (or ?flirting (in-mind ?beloved (none {?suitor flirt ?beloved /pres}))) "aimed: she still sees a flirt he ended")
  (expect (or (not ?flirt-done) (in-mind ?beloved (substantial (any {?suitor flirt ?beloved /succ /ever}))))
          "aimed: she did not see his flirt succeed")
  ; An onlooker is told nothing; what he saw of it, he saw end.
  (expect (or ?flirting (in-mind ?lodger (none {?suitor flirt ?beloved /pres}))) "aimed: the lodger still sees a flirt he ended"))

(define-func aimed-validate ()
  (aimed-laws (cast suitor) (cast beloved) (cast lodger))
  (aimed-laws (cast suitor-u) (cast beloved-u) (cast lodger-u)))
