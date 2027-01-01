; ----------------------------------------------------------------------------
; outfits - what people wear until they choose it for themselves (funcs/choose-outfit.mc). An outfit is one
; define-table: each article's kind, the garment it is drawn as, and its colour; @nothing, as the garment is.
;
; class-outfits is what a person of a sex and class wears, work-outfits what a trade is dressed for; of the
; outfits listed one is picked. A trade with no row, or none for a sex, is done in one's own clothes.
; ----------------------------------------------------------------------------

(define-table class-outfits
  (fields gender class outfits)
  (record male lower [rolled-sleeves-outfit suspenders-outfit worker-jacket-outfit scarf-outfit])
  (record male middle [suede-waistcoat-outfit necktie-waistcoat-outfit high-collar-outfit cardigan-outfit
                       suit-jacket-outfit frock-coat-outfit])
  (record male upper [fancy-frock-outfit tweed-frock-outfit frock-coat-outfit long-frock-outfit
                      plain-frock-outfit high-boots-outfit])
  (record female lower [plain-skirt-outfit sweater-skirt-outfit high-collar-skirt-outfit])
  (record female middle [cardigan-skirt-outfit bowtie-waistcoat-skirt-outfit pale-waistcoat-skirt-outfit
                         dark-waistcoat-skirt-outfit jacket-skirt-outfit])
  (record female upper [tea-dress-outfit trench-coat-skirt-outfit jacket-skirt-outfit]))

(define-table work-outfits
  (fields job male female)
  (defaults none @nothing @nothing)
  (record (job lamplighter) (male [lamplighter-outfit]))
  (record (job waiter) (male [necktie-waistcoat-outfit]) (female [bowtie-waistcoat-skirt-outfit]))
  (record (job bartender) (male [suede-waistcoat-outfit]) (female [high-collar-skirt-outfit]))
  (record (job barber) (male [necktie-waistcoat-outfit]))
  (record (job shop-clerk) (male [cardigan-outfit]) (female [cardigan-skirt-outfit]))
  (record (job factory-worker) (male [suspenders-outfit worker-jacket-outfit]) (female [plain-skirt-outfit]))
  (record (job farmer) (male [suspenders-outfit rolled-sleeves-outfit]) (female [plain-skirt-outfit]))
  (record (job gardener) (male [suspenders-outfit rolled-sleeves-outfit]) (female [plain-skirt-outfit]))
  (record (job cook) (male [rolled-sleeves-outfit]) (female [plain-skirt-outfit]))
  (record (job maid) (female [high-collar-skirt-outfit]))
  (record (job nurse) (female [high-collar-skirt-outfit]))
  (record (job clerk) (male [suit-jacket-outfit necktie-waistcoat-outfit])
          (female [pale-waistcoat-skirt-outfit dark-waistcoat-skirt-outfit]))
  (record (job typist) (male [suit-jacket-outfit])
          (female [pale-waistcoat-skirt-outfit dark-waistcoat-skirt-outfit]))
  (record (job teacher) (male [suit-jacket-outfit cardigan-outfit]) (female [dark-waistcoat-skirt-outfit]))
  (record (job banker) (male [frock-coat-outfit tweed-frock-outfit]) (female [jacket-skirt-outfit]))
  (record (job solicitor) (male [frock-coat-outfit high-collar-outfit]) (female [jacket-skirt-outfit]))
  (record (job physician) (male [frock-coat-outfit tweed-frock-outfit]) (female [jacket-skirt-outfit]))
  (record (job surgeon) (male [frock-coat-outfit high-collar-outfit]) (female [jacket-skirt-outfit])))

; --- men ---

(define-table rolled-sleeves-outfit
  (fields kind variant color)
  (record shoes "G_Male_Shoes_A_MAF" @nothing)
  (record shirt "G_Male_Shirt_RolledSleeves_OpenCollar_Peaky_CGT" @nothing)
  (record trousers "G_Male_Pants_Peaky_CGT" @nothing))

(define-table suspenders-outfit
  (fields kind variant color)
  (record shoes "G_Male_Shoes_A_MAF" @nothing)
  (record shirt "G_Male_Shirt_RolledSleeves_ClosedCollar_A_MAF_var3" @nothing)
  (record trousers "G_Male_Pants_A_MAF_Worker_CE" @nothing)
  (record suspenders "G_Male_Suspenders_A_Peaky_CGT" @nothing))

(define-table worker-jacket-outfit
  (fields kind variant color)
  (record shoes "G_Male_Shoes_A_MAF" @nothing)
  (record shirt "G_Male_Shirt_ClosedCollar_LongSleeve_CE" @nothing)
  (record trousers "G_Male_Pants_A_MAF_Worker_CE" @nothing)
  (record necktie "G_Male_Collar_Tie_Short_A_Dickens" @nothing)
  (record jacket "G_Male_Jacket_Suit_Worker_A_CE" @nothing))

(define-table scarf-outfit
  (fields kind variant color)
  (record shoes "G_Male_Shoes_A_MAF" @nothing)
  (record shirt "G_Male_Shirt_ClosedCollar_LongSleeve_B_CE_var2" @nothing)
  (record trousers "G_Male_Pants_Peaky_CGT" @nothing)
  (record neckwear "G_Male_Scarf_A" @nothing))

(define-table suede-waistcoat-outfit
  (fields kind variant color)
  (record shoes "G_Male_Shoes_Oxfords_01_Vermeer" @nothing)
  (record shirt "G_Male_ShirtCombo_OpenCollar_A_Verm" @nothing)
  (record trousers "G_Male_Pants_A_Dickens" @nothing)
  (record neckwear "G_Male_NeckScarf_SkinTight_A_Dickens" @nothing)
  (record waistcoat "G_Male_Vest_Suede_A_Verm" @nothing))

(define-table necktie-waistcoat-outfit
  (fields kind variant color)
  (record shoes "G_Male_Shoes_Oxfords_01_Vermeer" @nothing)
  (record shirt "G_Male_ShirtCombo_ClosedCollar_A_Verm" @nothing)
  (record trousers "G_Male_Pants_Slacks_01_Vermeer" @nothing)
  (record neckwear "G_Male_Necktie_A_Verm" @nothing)
  (record waistcoat "G_Male_Vest_A_MAF" @nothing))

(define-table high-collar-outfit
  (fields kind variant color)
  (record shoes "G_Male_Shoes_Oxfords_01_Vermeer" @nothing)
  (record shirt "G_Male_ShirtCombo_HighCollar_Dickens" @nothing)
  (record trousers "G_Male_Pants_B_Dickens" @nothing)
  (record neckwear "G_Male_NeckTie_B_Dickens" @nothing)
  (record waistcoat "G_Male_Vest_A_Dickens_var2" @nothing))

(define-table cardigan-outfit
  (fields kind variant color)
  (record shoes "G_Male_Shoes_Oxfords_01_Vermeer" @nothing)
  (record shirt "G_Male_Shirt_ClosedCollar_LongSleeve_CE" @nothing)
  (record trousers "G_Male_Pants_A_MAF" @nothing)
  (record bowtie "G_Male_Bowtie_A_Verm" @nothing)
  (record cardigan "G_Male_Vest_Cardigan_CE" @nothing))

(define-table suit-jacket-outfit
  (fields kind variant color)
  (record shoes "G_Male_Shoes_Oxfords_01_Vermeer" @nothing)
  (record shirt "G_Male_Shirt_ClosedCollar_LongSleeve_B_CE" @nothing)
  (record trousers "G_Male_Pants_A_MAF" @nothing)
  (record bowtie "G_Male_Bowtie_A_Verm" @nothing)
  (record jacket "G_Male_Jacket_Suit_A_Verm" @nothing))

(define-table frock-coat-outfit
  (fields kind variant color)
  (record shoes "G_Male_Shoes_A_MAF" @nothing)
  (record shirt "G_Male_ShirtCombo_B_Dickens" @nothing)
  (record trousers "G_Male_Pants_A_Dickens" @nothing)
  (record neckwear "G_Male_NeckTie_B_Dickens" @nothing)
  (record frock-coat "G_Male_Frock_B_Dickens" @nothing))

(define-table tweed-frock-outfit
  (fields kind variant color)
  (record shoes "G_Male_Shoes_Oxfords_01_Vermeer" @nothing)
  (record shirt "G_Male_ShirtCombo_ClosedCollar_A_Verm" @nothing)
  (record trousers "G_Male_Pants_Slacks_01_Vermeer" @nothing)
  (record neckwear "G_Male_Necktie_A_Verm" @nothing)
  (record frock-coat "G_Male_Frock_A_Vermeer" @nothing))

(define-table fancy-frock-outfit
  (fields kind variant color)
  (record shoes "G_Male_Shoes_Oxfords_01_Vermeer" @nothing)
  (record shirt "G_Male_ShirtCombo_Fancy_Dickens" @nothing)
  (record trousers "G_Male_Pants_Fancy_Dickens" @nothing)
  (record neckwear "G_Male_NeckScarf_SkinTight_A_Dickens" @nothing)
  (record frock-coat "G_Male_Frock_Fancy_Dickens" @nothing))

(define-table long-frock-outfit
  (fields kind variant color)
  (record shoes "G_Male_Shoes_Oxfords_01_Vermeer" @nothing)
  (record trousers "G_Male_Pants_A_MAF" @nothing)
  (record coat "G_Male_FrockMix_VP_01_PN" @nothing))

(define-table plain-frock-outfit
  (fields kind variant color)
  (record shoes "G_Male_Shoes_Oxfords_01_Vermeer" @nothing)
  (record trousers "G_Male_Pants_Slacks_01_Vermeer" @nothing)
  (record coat "G_Male_FrockMix_VP_02_PN" @nothing))

(define-table high-boots-outfit
  (fields kind variant color)
  (record trousers "G_Male_PantBoots_VP_03_PN" @nothing)
  (record coat "G_Male_FrockMix_VP_03_PN" @nothing))

(define-table lamplighter-outfit
  (fields kind variant color)
  (record shoes "G_Male_Shoes_A_MAF" @nothing)
  (record shirt "G_Male_Shirt_ClosedCollar_LongSleeve_B_CE_var2" @nothing)
  (record trousers "G_Male_Pants_Peaky_CGT" @nothing)
  (record neckwear "G_Male_Scarf_A" @nothing)
  (record coat "G_Male_Coat_Police_01_Vermeer_lamplighter" @nothing))

; --- women ---

(define-table plain-skirt-outfit
  (fields kind variant color)
  (record shoes "G_Female_Shoes_Low_A" @nothing)
  (record shirt "G_Female_Shirt_LowCollar_A" @nothing)
  (record skirt "G_Female_Skirt_C" @nothing))

(define-table sweater-skirt-outfit
  (fields kind variant color)
  (record shoes "G_Female_Shoes_Low_A" @nothing)
  (record shirt "G_Female_Shirt_LowCollar_A" @nothing)
  (record skirt "G_Female_Skirt_C" @nothing)
  (record sweater "G_Female_Layered_Sweater_A" @nothing))

(define-table high-collar-skirt-outfit
  (fields kind variant color)
  (record boots "G_Female_Boots_C" @nothing)
  (record shirt "G_Female_Shirt_HighCollar_A" @nothing)
  (record skirt "G_Female_Skirt_HighWaist_A" @nothing))

(define-table cardigan-skirt-outfit
  (fields kind variant color)
  (record boots "G_Female_Boots_C" @nothing)
  (record shirt "G_Female_Shirt_HighCollar_A" @nothing)
  (record skirt "G_Female_Skirt_HighWaist_A" @nothing)
  (record cardigan "G_Female_Cardigan_A" @nothing))

(define-table bowtie-waistcoat-skirt-outfit
  (fields kind variant color)
  (record shoes "G_Female_Shoes_Low_A" @nothing)
  (record shirt "G_Female_Shirt_HighCollar_B" @nothing)
  (record skirt "G_Female_Skirt_C" @nothing)
  (record bowtie "G_Female_BowTie_01" @nothing)
  (record waistcoat "G_Female_Vest_A" @nothing))

(define-table pale-waistcoat-skirt-outfit
  (fields kind variant color)
  (record boots "G_Female_Boots_C" @nothing)
  (record shirt "G_Female_Shirt_HighCollar_A_var2" @nothing)
  (record skirt "G_Female_Skirt_HighWaist_A" @nothing)
  (record bowtie "G_Female_BowTie_02" @nothing)
  (record waistcoat "G_Female_Vest_A_var2" @nothing))

(define-table dark-waistcoat-skirt-outfit
  (fields kind variant color)
  (record boots "G_Female_Boots_C" @nothing)
  (record shirt "G_Female_Shirt_HighCollar_A_var3" @nothing)
  (record skirt "G_Female_Skirt_HighWaist_B" @nothing)
  (record bowtie "G_Female_BowTie_14" @nothing)
  (record waistcoat "G_Female_Vest_A_var3" @nothing))

(define-table jacket-skirt-outfit
  (fields kind variant color)
  (record shoes "G_Female_Shoes_Low_A" @nothing)
  (record shirt "G_Female_Shirt_LowCollar_A" @nothing)
  (record skirt "G_Female_Skirt_C" @nothing)
  (record jacket "G_Female_Jacket_A" @nothing))

(define-table trench-coat-skirt-outfit
  (fields kind variant color)
  (record boots "G_Female_Boots_C" @nothing)
  (record shirt "G_Female_Shirt_HighCollar_A" @nothing)
  (record skirt "G_Female_Skirt_HighWaist_B" @nothing)
  (record trench-coat "G_Female_Trenchcoat_A" @nothing))

(define-table tea-dress-outfit
  (fields kind variant color)
  (record shoes "G_Female_Shoes_Low_A" @nothing)
  (record shirt "G_Female_Dress_Tea_Top" @nothing)
  (record skirt "G_Female_Dress_Tea_Bottom" @nothing))
