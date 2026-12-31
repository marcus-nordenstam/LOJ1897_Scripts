; ----------------------------------------------------------------------------
; look-words - what each hair, beard, hair colour and eye the renderer has is called in the world. A person
; who is given one is seen as its words say, and one who is described in words is shown the look they
; fit best (funcs/person-looks.mc). Where two words say the same thing of him, the last is what he is
; called. The looks and whom each suits are in tables/person-odds.mc.
; ----------------------------------------------------------------------------

(define-table hair-color-words
  (fields look says)
  (record "GNM_Hair_Brown" [brown-haired])
  (record "GNM_Hair_Black" [black-haired])
  (record "GNM_Hair_Dark"  [black-haired brown-haired])
  (record "GNM_Hair_Red"   [auburn-haired red-haired])
  (record "GNM_Hair_Blond" [blonde])
  (record "GNM_Hair_Light" [blonde])
  (record "GNM_Hair_Grey"  [grey-haired])
  (record "GNM_Hair_White" [white-haired]))

(define-table eye-words
  (fields look says)
  (record "GNM_Eye_Blue"  [blue-eyed])
  (record "GNM_Eye_Grey"  [grey-eyed])
  (record "GNM_Eye_Green" [green-eyed])
  (record "GNM_Eye_Hazel" [hazel-eyed])
  (record "GNM_Eye_Brown" [brown-eyed])
  (record "GNM_Eye_Dark"  [brown-eyed]))

(define-table hair-words
  (fields look says)
  (record "none"                              [bald cropped])
  (record "G_Male_Hair_3D_A_01.mesh.0.gr-obj"     [full-head cropped slicked-back])
  (record "G_Male_Hair_3D_A_02.mesh.0.gr-obj"     [full-head cropped parted])
  (record "G_Male_Hair_3D_A_03.mesh.0.gr-obj"     [full-head collar-length tousled])
  (record "G_Male_Hair_Undercut_A.mesh.0.gr-obj"  [balding cropped slicked-back])
  (record "G_Female_Hair_01.mesh.0.gr-obj"          [full-head shoulder-length curled])
  (record "G_Female_Hair_02.mesh.0.gr-obj"          [full-head waist-length parted])
  (record "G_Female_Hair_03.mesh.0.gr-obj"          [full-head waist-length braided])
  (record "G_Female_Hair_06.mesh.0.gr-obj"          [full-head shoulder-length parted])
  (record "G_Female_Hair_07.mesh.0.gr-obj"          [full-head waist-length pinned-up]))

(define-table beard-words
  (fields look says)
  (record "none"                                 [clean-shaven])
  (record "G_Male_Beard_3D_A_02.mesh.0.gr-obj"       [full-beard bushy])
  (record "G_Male_Beard_3D_B_01.mesh.0.gr-obj"       [full-beard trimmed])
  (record "G_Male_Beard_3D_C_01.mesh.0.gr-obj"       [moustache waxed])
  (record "G_Male_Beard_3D_Chin_01.mesh.0.gr-obj"    [side-whiskers trimmed])
  (record "G_Male_Beard_3D_Goatee_01.mesh.0.gr-obj"  [full-beard trimmed])
  (record "G_Male_Beard_3D_MoeAndGoat_A.mesh.0.gr-obj" [moustache trimmed]))
