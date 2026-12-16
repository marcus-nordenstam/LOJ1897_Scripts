; Every clip an act plays and every hand pose it holds, by the NAME the corpus calls it, and the file of the
; animation library it is: a clip's .gra, a hand pose's .grap in the Hand folder ((hand-pose "<name>")). A file
; renamed on disk changes its record and nothing else. POSTURE is the posture kind a clip holds the body in, _
; for standing and for every hand pose: while a body plays one, its box is fitted to the pose once the clip has
; settled, and its ground contact rests that box on the ground.
(define-table animation_clips (fields name clip posture)
  (record "male-idle"             "Motion_Male_Idle_02.gra"            _)
  (record "female-idle"           "Motion_Female_Idle_01.gra"          _)
  (record "sitting-talking"       "Motion_Uni_Sitting_Talking_01.gra"  _)
  (record "hang-head"             "hang_head.gra"                      _)
  (record "right-drink"           "right_drink.gra"                    _)
  (record "right-hand-grip"       "right_hand_grip.gra"                _)
  (record "left-hand-bury-face"   "left_hand_bury_face.gra"            _)
  (record "right-hand-bury-face"  "right_hand_bury_face.gra"           _)
  (record "left-arm-out"          "left_arm_out.gra"                   _)
  (record "right-arm-out"         "right_arm_out.gra"                  _)
  (record "left-lantern-hold"     "Left_Lantern_Hold.gra"              _)
  (record "right-lantern-hold"    "Right_Lantern_Hold.gra"             _)
  (record "male-death"            "Male_Death_Pose.gra"                [k lying])
  (record "female-death"          "Female_Death_Pose.gra"              [k lying])
  (record "stabbed-in-back-death" "MM_Pose_Death_StabbedInBack_01.gra" [k lying]))
