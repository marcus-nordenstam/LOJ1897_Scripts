; Every song the game plays, by the NAME the corpus and the host call it, and its .mp3 file under the
; content's Audio/Music folder. A task that declares (music <song>) has the host play it once as the task
; starts; the host plays a-new-case as a case opens, a-new-crime-scene as the player comes upon a crime scene
; and a-new-clue as a print is lifted into evidence.
(define-table music (fields name file)
  (record "a-new-case"        "A_New_Case.mp3")
  (record "a-new-clue"        "A_New_Clue.mp3")
  (record "a-new-crime-scene" "A_New_Crime_Scene.mp3")
  (record "the-crime-report"  "Crime_Report.mp3"))
