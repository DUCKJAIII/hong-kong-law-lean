import HKLaw.AddressData
import HKLaw.EditionData
import HKLaw.Provisions

/-!
# Four hundred `.noExactKey` same-file reference groups (`results/missing-review.tsv`) · 四百組查無對應條文的同檔提述與結構分類

Verifies the 1-to-1 order-preserving bijection between all `400` reviewed rows
(`415` matched bilingual occurrences across `86` chapters) of
`results/missing-review.tsv` and the five `.noExactKey` blocks (`batch002`
through `batch006`) of `HKLaw.AddressData`, chunked into five matching batches
for rapid kernel reduction, together with targeted screens for the remaining
structural categories:

* `layout` (`11` groups, `13` occurrences): `Cap. 541B s. 2A(4) → s. 26(4A)`
  sibling-flattened inclement-weather electoral deadlines (`8` groups, `10`
  occurrences) and `Cap. 155L s. 382(5)–(7) → ss. 281I(2)(e), 281J(2)(e),
  281K(2)(b)` formula-interrupted Group 2a cryptoasset SBM rules (`3` groups).
* `schedule` (`6` groups, `6` occurrences): `Cap. 112 s. 80(2Z) → Schedule 16E
  ss. 28(3)–(6), 29(7)–(8)` family-owned investment holding vehicle compliance
  provisions (including `s80_2Z_50` where paragraph `(l)` is encoded as `_50`),
  distinguishing `sch16E` targets from main-body `Cap. 112 ss. 28–29`.
* `printedPath` anomalies inside the `197` recovered groups: the `3` bilingual
  XML key splits in `Cap. 514 s. 113(1A)(b)(i)–(iii)` (`s113_1A_b_1..3` vs.
  `s113_1_b_i..iii`) and the `4` `Cap. 159 s. 7AC(1)` citations colliding on
  duplicated `temporalId = "s2_3"`.

找不到完全相符的目標或層級時，核查結果仍須區分不同 XML 識別碼、排版結構、附表範圍及舊條文沿革。
Official bilingual texts (HKeL / 電子版香港法例, no verbatim quotations reproduced
here because these chapters are outside `contribute/sample/`):
* Cap. 112: https://www.elegislation.gov.hk/hk/cap112!en · https://www.elegislation.gov.hk/hk/cap112!zh-Hant-HK
* Cap. 155L: https://www.elegislation.gov.hk/hk/cap155L!en · https://www.elegislation.gov.hk/hk/cap155L!zh-Hant-HK
* Cap. 159: https://www.elegislation.gov.hk/hk/cap159!en · https://www.elegislation.gov.hk/hk/cap159!zh-Hant-HK
* Cap. 514: https://www.elegislation.gov.hk/hk/cap514!en · https://www.elegislation.gov.hk/hk/cap514!zh-Hant-HK
* Cap. 541B: https://www.elegislation.gov.hk/hk/cap541B!en · https://www.elegislation.gov.hk/hk/cap541B!zh-Hant-HK
-/

namespace HKLaw.MissingReview

open HKLaw.Addresses
open HKLaw.Addresses.Snapshot
open HKLaw.Provisions
open HKLaw.Current

set_option maxRecDepth 8192
set_option maxHeartbeats 12000000

inductive Route where
  | printedPath
  | amendment
  | otherInstrument
  | history
  | layout
  | schedule
  | review
  deriving Repr, DecidableEq, BEq

def allRoutes : List Route :=
  [.printedPath, .amendment, .otherInstrument, .history, .layout, .schedule, .review]

structure Item where
  hit : Hit
  printedEn : String
  printedTc : String
  route : Route
  deriving Repr, DecidableEq, BEq

def reviewed002 : List Item := [
  ⟨⟨"109", "s46AA_6_a_iv", "s111", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"112", "s14L_1", "s14J_2_b_iii", 1⟩, "s14J_2_b_3", "s14J_2_b_3", .printedPath⟩,
  ⟨⟨"112", "s14V_1", "s14T_2_b_iii", 1⟩, "s14T_2_b_3", "s14T_2_b_3", .printedPath⟩,
  ⟨⟨"112", "s14W_1", "s14P_4_a_ii", 1⟩, "s14P_4_a_2", "s14P_4_a_2", .printedPath⟩,
  ⟨⟨"112", "s14W_2", "s14T_5_a_ii", 1⟩, "s14T_5_a_2", "s14T_5_a_2", .printedPath⟩,
  ⟨⟨"112", "s14ZG_1", "s14ZD_7_a_ii", 1⟩, "s14ZD_7_a_2", "s14ZD_7_a_2", .printedPath⟩,
  ⟨⟨"112", "s14ZP_1", "s14ZM_7_a_ii", 1⟩, "s14ZM_7_a_2", "s14ZM_7_a_2", .printedPath⟩,
  ⟨⟨"112", "s14ZY_1", "s14ZV_7_a_ii", 1⟩, "s14ZV_7_a_2", "s14ZV_7_a_2", .printedPath⟩,
  ⟨⟨"112", "s50G_2", "s50F_2_f_iv", 1⟩, "s50F_2_f_4", "s50F_2_f_4", .printedPath⟩,
  ⟨⟨"112", "s80D_2_b", "s50B_1_a_iii", 1⟩, "s50B_1_a_3", "s50B_1_a_3", .printedPath⟩,
  ⟨⟨"112", "s80_2Z_50", "s29_8", 1⟩, "", "", .schedule⟩,
  ⟨⟨"112", "s80_2Z_b", "s28_3", 1⟩, "", "", .schedule⟩,
  ⟨⟨"112", "s80_2Z_c", "s28_4", 1⟩, "", "", .schedule⟩,
  ⟨⟨"112", "s80_2Z_d", "s28_5", 1⟩, "", "", .schedule⟩,
  ⟨⟨"112", "s80_2Z_e", "s28_6", 1⟩, "", "", .schedule⟩,
  ⟨⟨"112", "s80_2Z_k", "s29_7", 1⟩, "", "", .schedule⟩,
  ⟨⟨"117", "s29CA_9_a", "s29C_5_c_i", 1⟩, "s29C_5_c_1", "s29C_5_c_1", .printedPath⟩,
  ⟨⟨"117", "s29CA_9_b", "s29C_5_c_ii", 1⟩, "s29C_5_c_2", "s29C_5_c_2", .printedPath⟩,
  ⟨⟨"117", "s29DK_1", "s29DJ_1_b_i", 1⟩, "s29DJ_1_b_1", "s29DJ_1_b_1", .printedPath⟩,
  ⟨⟨"117", "s29DK_2", "s29DJ_2_b_i", 1⟩, "s29DJ_2_b_1", "s29DJ_2_b_1", .printedPath⟩,
  ⟨⟨"117", "s29DK_4", "s29DJ_1_b_ii", 1⟩, "s29DJ_1_b_2", "s29DJ_1_b_2", .printedPath⟩,
  ⟨⟨"117", "s29DK_5", "s29DJ_3_b_i", 1⟩, "s29DJ_3_b_1", "s29DJ_3_b_1", .printedPath⟩,
  ⟨⟨"117", "s29DL_a_2_A", "s29DJ_1_b_i", 1⟩, "s29DJ_1_b_1", "s29DJ_1_b_1", .printedPath⟩,
  ⟨⟨"117", "s29DL_a_2_B", "s29DJ_1_b_ii", 1⟩, "s29DJ_1_b_2", "s29DJ_1_b_2", .printedPath⟩,
  ⟨⟨"117", "s29DL_b_4_A", "s29DJ_1_b_i", 1⟩, "s29DJ_1_b_1", "s29DJ_1_b_1", .printedPath⟩,
  ⟨⟨"117", "s29DL_b_4_B", "s29DJ_1_b_ii", 1⟩, "s29DJ_1_b_2", "s29DJ_1_b_2", .printedPath⟩,
  ⟨⟨"117", "s29DT_2_a_2", "s29DU_1_a_i", 1⟩, "s29DU_1_a_1", "s29DU_1_a_1", .printedPath⟩,
  ⟨⟨"117", "s29DT_2_b_2", "s29DU_1_a_ii", 1⟩, "s29DU_1_a_2", "s29DU_1_a_2", .printedPath⟩,
  ⟨⟨"123", "s53I_6_a", "s3_6A_b_ii", 1⟩, "s3_6A_b_2", "s3_6A_b_2", .printedPath⟩,
  ⟨⟨"123A", "s42", "s3_7AA", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"123O", "s16_1_a", "s24_1", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"13", "s20A_3_b", "s50", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"131", "s29_13_b", "s8_1A", 1⟩, "", "", .history⟩,
  ⟨⟨"132AK", "s4_2A", "s4_1_ab_iii", 1⟩, "s4_1_ab_3", "s4_1_ab_3", .printedPath⟩,
  ⟨⟨"138", "s31_1_b", "s3_2_g", 1⟩, "s3_d_g", "s3_d_g", .printedPath⟩,
  ⟨⟨"138A", "s15_2", "s27_ca", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"148A", "s2", "s22_1_a_i", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"148A", "s2", "s22_1_a_ii", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"148A", "s2", "s22_1_a_iii", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"148A", "s2", "s22_1_a_iv", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"148A", "s2", "s22_1_b", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"155L", "s213_3", "s99_1_l_iii", 1⟩, "s99_1_50_3", "s99_1_50_3", .printedPath⟩,
  ⟨⟨"155L", "s259_1", "s255_1_a_i", 1⟩, "s255_1_a_1", "s255_1_a_1", .printedPath⟩,
  ⟨⟨"155L", "s322E_1", "s322D_2_a_ii_A", 1⟩, "s322D_2_a_2_A", "s322D_2_a_2_A", .printedPath⟩,
  ⟨⟨"155L", "s326_1", "s325_3_a_i", 1⟩, "s325_3_a_1", "s325_3_a_1", .printedPath⟩,
  ⟨⟨"155L", "s326_2", "s325_3_a_ii", 1⟩, "s325_3_a_2", "s325_3_a_2", .printedPath⟩,
  ⟨⟨"155L", "s327_2_a", "s325_3_a_i", 1⟩, "s325_3_a_1", "s325_3_a_1", .printedPath⟩,
  ⟨⟨"155L", "s327_2_b", "s325_3_a_ii", 1⟩, "s325_3_a_2", "s325_3_a_2", .printedPath⟩,
  ⟨⟨"155L", "s327_3_a", "s325_3_a_i", 1⟩, "s325_3_a_1", "s325_3_a_1", .printedPath⟩,
  ⟨⟨"155L", "s327_3_b", "s325_3_a_ii", 1⟩, "s325_3_a_2", "s325_3_a_2", .printedPath⟩,
  ⟨⟨"155L", "s327_4_a", "s325_3_a_i", 1⟩, "s325_3_a_1", "s325_3_a_1", .printedPath⟩,
  ⟨⟨"155L", "s327_4_b", "s325_3_a_ii", 1⟩, "s325_3_a_2", "s325_3_a_2", .printedPath⟩,
  ⟨⟨"155L", "s357_a_2", "s356_2_a_iii", 1⟩, "s356_2_a_3", "s356_2_a_3", .printedPath⟩,
  ⟨⟨"155L", "s357_b_1", "s356_2_b_i", 1⟩, "s356_2_b_1", "s356_2_b_1", .printedPath⟩,
  ⟨⟨"155L", "s382_5", "s281I_2_e", 1⟩, "", "", .layout⟩,
  ⟨⟨"155L", "s382_6", "s281J_2_e", 1⟩, "", "", .layout⟩,
  ⟨⟨"155L", "s382_7", "s281K_2_b", 1⟩, "", "", .layout⟩,
  ⟨⟨"155L", "s99B_3", "s99_1_l_iii", 1⟩, "s99_1_50_3", "s99_1_50_3", .printedPath⟩,
  ⟨⟨"155S", "s102_1", "s79A", 2⟩, "", "", .history⟩,
  ⟨⟨"155S", "s103_1", "s87A_2_a", 1⟩, "", "", .history⟩,
  ⟨⟨"155S", "s103_2", "s87A_2_a", 1⟩, "", "", .history⟩,
  ⟨⟨"155S", "s104_2_a", "s23_3_a_ii", 1⟩, "s23_3_a_2", "s23_3_a_2", .printedPath⟩,
  ⟨⟨"155S", "s109_1", "s79A", 2⟩, "", "", .history⟩,
  ⟨⟨"155S", "s111", "s38_b_i_B", 1⟩, "s38_b_1_B", "s38_b_1_B", .printedPath⟩,
  ⟨⟨"155S", "s114_1", "s79A", 2⟩, "", "", .history⟩,
  ⟨⟨"155S", "s116_1_a", "s57_1_d_i", 1⟩, "s57_1_d_1", "s57_1_d_1", .printedPath⟩,
  ⟨⟨"155S", "s116_1_b", "s57_1_d_i", 1⟩, "s57_1_d_1", "s57_1_d_1", .printedPath⟩,
  ⟨⟨"155S", "s116_2", "s57_1_d_i", 1⟩, "s57_1_d_1", "s57_1_d_1", .printedPath⟩,
  ⟨⟨"155S", "s116_3", "s57_1_d_i", 1⟩, "s57_1_d_1", "s57_1_d_1", .printedPath⟩,
  ⟨⟨"155S", "s116_4", "s57_1_d_i", 3⟩, "s57_1_d_1", "s57_1_d_1", .printedPath⟩,
  ⟨⟨"155S", "s120_1", "s79A", 2⟩, "", "", .history⟩,
  ⟨⟨"155S", "s122_1", "s83_4A", 1⟩, "", "", .history⟩,
  ⟨⟨"155S", "s122_1_a", "s83_4A", 1⟩, "", "", .history⟩,
  ⟨⟨"155S", "s122_1_b", "s83_4A", 1⟩, "", "", .history⟩,
  ⟨⟨"155S", "s7_2_1", "s38_b_ii", 1⟩, "s38_b_2", "s38_b_2", .printedPath⟩,
  ⟨⟨"155S", "s7_2_b_1", "s14_1_b_ii", 1⟩, "s14_1_b_2", "s14_1_b_2", .printedPath⟩,
  ⟨⟨"155S", "s7_2_b_2", "s14_1_c_ii", 1⟩, "s14_1_c_2", "s14_1_c_2", .printedPath⟩,
  ⟨⟨"155S", "s7_2_k_3", "s57_1_d_ii", 1⟩, "s57_1_d_2", "s57_1_d_2", .printedPath⟩,
  ⟨⟨"155S", "s81_c", "s99B_3_a", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"155S", "s99_2", "s14_1_b_i_B", 1⟩, "s14_1_b_1_B", "s14_1_b_1_B", .printedPath⟩,
  ⟨⟨"155S", "s99_4_a", "s14_1_c_i_B", 1⟩, "s14_1_c_1_B", "s14_1_c_1_B", .printedPath⟩,
  ⟨⟨"156", "s9E_1", "s9D_2_a_ii", 1⟩, "s9D_2_a_2", "s9D_2_a_2", .printedPath⟩,
  ⟨⟨"159", "s73_1_df_i", "s7AI_1_e", 1⟩, "s7AI_1_b", "s7AI_1_b", .printedPath⟩,
  ⟨⟨"159", "s7AF_1", "s7AC_1", 1⟩, "s2_3", "s2_3", .printedPath⟩,
  ⟨⟨"159", "s7AF_2", "s7AC_1", 1⟩, "s2_3", "s2_3", .printedPath⟩,
  ⟨⟨"159", "s7AF_3", "s7AC_1", 1⟩, "s2_3", "s2_3", .printedPath⟩,
  ⟨⟨"159", "s7AH", "s7AC_1", 1⟩, "s2_3", "s2_3", .printedPath⟩,
  ⟨⟨"16", "s9B_3_b", "s50", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"161", "s14C_10_b_1", "s7A_1_b_ii", 1⟩, "s7A_1_b_2", "s7A_1_b_2", .printedPath⟩,
  ⟨⟨"161", "s20X_1_b", "s26_1A_b_ii", 1⟩, "s26_1A_b_2", "s26_1A_b_2", .printedPath⟩,
  ⟨⟨"161E", "s3_3_50_2", "s8_1_ba", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"161F", "s4_1_a", "s3_3_b_i", 1⟩, "s3_3_b_1", "s3_3_b_1", .printedPath⟩,
  ⟨⟨"161F", "s5_2", "s3_3_b_i", 1⟩, "s3_3_b_1", "s3_3_b_1", .printedPath⟩,
  ⟨⟨"174", "s12_3_b_i", "s3_1_d", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"174", "s12_3_b_ii", "s10_1", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"17A", "s58_1_b", "s6_3", 1⟩, "", "", .otherInstrument⟩
]

def reviewed003 : List Item := [
  ⟨⟨"192", "s28AA_3_b", "s50", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"200", "s159AAJ_3_a", "s159AAB_1_a_iii", 1⟩, "s159AAB_1_a_3", "s159AAB_1_a_3", .printedPath⟩,
  ⟨⟨"200", "s159AAJ_3_b", "s159AAB_1_a_iii", 1⟩, "s159AAB_1_a_3", "s159AAB_1_a_3", .printedPath⟩,
  ⟨⟨"221", "s9M_1_b", "s9D_3_b_viii", 1⟩, "s9D_3_b_8", "s9D_3_b_8", .printedPath⟩,
  ⟨⟨"227", "s122_4", "s119_a", 1⟩, "", "", .review⟩,
  ⟨⟨"227", "s122_6", "s119_a", 1⟩, "", "", .review⟩,
  ⟨⟨"227", "s8A_6", "s69_1", 1⟩, "", "", .review⟩,
  ⟨⟨"227", "s8A_6", "s69_2", 1⟩, "", "", .review⟩,
  ⟨⟨"234A", "s254_a_iii", "s239_k_i", 1⟩, "", "", .review⟩,
  ⟨⟨"261", "s9_b", "s7_2_l", 1⟩, "s7_2_50", "s7_2_50", .printedPath⟩,
  ⟨⟨"295", "s5AA_1_c", "s5_1_ba", 1⟩, "s5_1_b", "s5_1_b", .printedPath⟩,
  ⟨⟨"295G", "s10_1", "s7_b_i", 1⟩, "s7_b_1", "s7_b_1", .printedPath⟩,
  ⟨⟨"295G", "s11_1", "s7_b_i", 1⟩, "s7_b_1", "s7_b_1", .printedPath⟩,
  ⟨⟨"295G", "s12_3", "s7_b_ii", 1⟩, "s7_b_2", "s7_b_2", .printedPath⟩,
  ⟨⟨"295G", "s3", "s22_1_a_i", 1⟩, "s22_1_a_1", "s22_1_a_1", .printedPath⟩,
  ⟨⟨"295G", "s3", "s22_1_a_ii", 1⟩, "s22_1_a_2", "s22_1_a_2", .printedPath⟩,
  ⟨⟨"295G", "s44_1_b_1", "s24_i", 1⟩, "s24_1", "s24_1", .printedPath⟩,
  ⟨⟨"311", "s30F_1", "s30D_2_b_iv", 1⟩, "s30D_2_b_4", "s30D_2_b_4", .printedPath⟩,
  ⟨⟨"359H", "s6_2", "s8_1_b_i", 1⟩, "s8_1_b_1", "s8_1_b_1", .printedPath⟩,
  ⟨⟨"362P", "s2_1_a", "s15_1_a", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"362P", "s2_1_b", "s15_1_b", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"362P", "s2_1_c", "s15_1_c", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"362P", "s2_1_d", "s15_1_e", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"362P", "s2_1_e", "s15_1_f_i", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"362P", "s2_1_f", "s15_2", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"362P", "s2_1_g", "s16A", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"362P", "s2_1_h", "s16B", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"369AY", "s4A_1", "s4_4", 1⟩, "s4_5", "s4_5", .printedPath⟩,
  ⟨⟨"369AY", "s4A_4", "s4_4_b", 1⟩, "s4_5_b", "s4_5_b", .printedPath⟩,
  ⟨⟨"372", "s24", "s10_1_c", 1⟩, "", "", .history⟩,
  ⟨⟨"374", "s102C_1A_a_1_C", "s102B_2_a_iii", 1⟩, "s102B_2_a_3", "s102B_2_a_3", .printedPath⟩,
  ⟨⟨"374", "s102C_1_a_1_C", "s102B_2_a_iii", 1⟩, "s102B_2_a_3", "s102B_2_a_3", .printedPath⟩,
  ⟨⟨"374", "s102F_1_b_3", "s102B_2_a_iii", 1⟩, "s102B_2_a_3", "s102B_2_a_3", .printedPath⟩,
  ⟨⟨"374", "s63A_1", "s63_3_b_ii", 1⟩, "s63_3_b_2", "s63_3_b_2", .printedPath⟩,
  ⟨⟨"41", "s95L_3_b", "s9_1_a_iii_B", 1⟩, "s9_1_a_3_B", "s9_1_a_3_B", .printedPath⟩,
  ⟨⟨"413N", "s14_1_b", "s13_3_i", 1⟩, "s13_3_1", "s13_3_1", .printedPath⟩,
  ⟨⟨"41R", "s10_1_e", "s8_3_l", 1⟩, "s8_3_50", "s8_3_50", .printedPath⟩,
  ⟨⟨"426H", "s2_a", "s15_e", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"426H", "s2_b", "s31_2", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"426H", "s2_c", "s32_2_b", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"459A", "s3B_1", "s3A_2_a_i", 1⟩, "s3A_2_a_1", "s3A_2_a_1", .printedPath⟩,
  ⟨⟨"459A", "s3C", "s3A_2_a_iii", 1⟩, "s3A_2_a_3", "s3A_2_a_3", .printedPath⟩,
  ⟨⟨"459A", "s3N", "s3M_2_a_i", 1⟩, "s3M_2_a_1", "s3M_2_a_1", .printedPath⟩,
  ⟨⟨"459A", "s3O", "s3M_2_a_iii", 1⟩, "s3M_2_a_3", "s3M_2_a_3", .printedPath⟩,
  ⟨⟨"459A", "s3ZA", "s3Z_2_a_iii", 1⟩, "s3Z_2_a_3", "s3Z_2_a_3", .printedPath⟩,
  ⟨⟨"459A", "s3ZA_b", "s3Z_2_a_i", 1⟩, "s3Z_2_a_1", "s3Z_2_a_1", .printedPath⟩,
  ⟨⟨"459A", "s3ZK_1_e", "s3Z_2_a_i", 1⟩, "s3Z_2_a_1", "s3Z_2_a_1", .printedPath⟩,
  ⟨⟨"461", "s2_2_a", "s16A", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"461", "s2_2_a", "s17", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"461", "s2_2_a", "s18", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"461", "s2_2_a", "s18A", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"461", "s2_2_a", "s18B", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"461", "s2_2_a", "s18D", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"461", "s2_2_a", "s19", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"461", "s2_2_a", "s21", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"461", "s2_2_a", "s22_2", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"461", "s2_2_a", "s23", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"461", "s2_2_a", "s24", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"461", "s2_2_b", "s71", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"461", "s2_2_b", "s72", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"461", "s2_2_b", "s73", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"461", "s2_2_b", "s74", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"461", "s2_2_b", "s75", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"461", "s2_2_b", "s76", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"478AF", "s2_1", "s70_2_a_ii", 1⟩, "s70_2_a_2", "s70_2_a_2", .printedPath⟩,
  ⟨⟨"478AI", "s5_a", "s9_1_c_i", 1⟩, "s9_1_c_1", "s9_1_c_1", .printedPath⟩,
  ⟨⟨"478AI", "s7_a", "s9_2_c_i", 1⟩, "s9_2_c_1", "s9_2_c_1", .printedPath⟩,
  ⟨⟨"478V", "s4_4_a", "s4B_2_c_i", 1⟩, "s4B_2_c_1", "s4B_2_c_1", .printedPath⟩,
  ⟨⟨"482", "s9_2_a", "s22_1", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"482", "s9_2_b", "s26", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"482", "s9_2_c", "s35", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"485", "s19ZD_5_a", "s19V_2_c_i", 1⟩, "s19V_2_c_1", "s19V_2_c_1", .printedPath⟩,
  ⟨⟨"485", "s19ZD_5_b", "s19V_2_c_ii", 1⟩, "s19V_2_c_2", "s19V_2_c_2", .printedPath⟩,
  ⟨⟨"485", "s34J_2_b_ii", "s197_4", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"485", "s34J_2_c_ii", "s195_4", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"485", "s34K_2_f_ii", "s195_4", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"485A", "s39_2_ca_1", "s27_2A", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"485A", "s39_2_ca_8", "s34DK_2", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"485A", "s75_1_aa_1", "s27_2A", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"485A", "s75_1_aa_8", "s34DK_2", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"485H", "s4_1", "s17B", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"485H", "s4_2", "s17B", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"485H", "s5", "s17B", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"514", "s114A_6", "s113_1A_b_i", 1⟩, "s113_1A_b_1", "s113_1_b_i", .printedPath⟩,
  ⟨⟨"514", "s114A_6", "s113_1A_b_iii", 1⟩, "s113_1A_b_3", "s113_1_b_iii", .printedPath⟩,
  ⟨⟨"514", "s127C_2_c", "s113_1A_b_ii", 1⟩, "s113_1A_b_2", "s113_1_b_ii", .printedPath⟩,
  ⟨⟨"514", "s37L_2_d", "s37B_2_b_ii", 1⟩, "s37B_2_b_2", "s37B_2_b_2", .printedPath⟩,
  ⟨⟨"514", "s37N_6", "s37L_2_b_i", 1⟩, "s37L_2_b_1", "s37L_2_b_1", .printedPath⟩,
  ⟨⟨"514", "s37N_6", "s37L_2_b_iii", 1⟩, "s37L_2_b_3", "s37L_2_b_3", .printedPath⟩,
  ⟨⟨"528", "s88C_4_a", "s88B_2_a_i", 1⟩, "s88B_2_a_1", "s88B_2_a_1", .printedPath⟩,
  ⟨⟨"528D", "s18_3_b", "s17_3_f_ii", 1⟩, "s17_3_f_2", "s17_3_f_2", .printedPath⟩,
  ⟨⟨"541A", "s2A_4", "s10A_12_a_ii", 1⟩, "s10A_12_a_2", "s10A_12_a_2", .printedPath⟩,
  ⟨⟨"541A", "s2A_4", "s10A_12_b_i", 1⟩, "s10A_12_b_1", "s10A_12_b_1", .printedPath⟩,
  ⟨⟨"541A", "s2A_4", "s10A_12_b_ii", 1⟩, "s10A_12_b_2", "s10A_12_b_2", .printedPath⟩,
  ⟨⟨"541A", "s2A_4", "s10A_12_c_i", 2⟩, "s10A_12_c_1", "s10A_12_c_1", .printedPath⟩,
  ⟨⟨"541A", "s2A_4", "s10A_12_c_ii", 1⟩, "s10A_12_c_2", "s10A_12_c_2", .printedPath⟩
]

def reviewed004 : List Item := [
  ⟨⟨"541A", "s2A_4", "s4_3_a_i", 1⟩, "s4_3_a_1", "s4_3_a_1", .printedPath⟩,
  ⟨⟨"541A", "s2A_4", "s4_3_a_ii", 1⟩, "s4_3_a_2", "s4_3_a_2", .printedPath⟩,
  ⟨⟨"541A", "s2A_4", "s4_3_b_i", 1⟩, "s4_3_b_1", "s4_3_b_1", .printedPath⟩,
  ⟨⟨"541A", "s2A_4", "s4_3_b_ii", 1⟩, "s4_3_b_2", "s4_3_b_2", .printedPath⟩,
  ⟨⟨"541A", "s2A_5", "s12_c_ii_A", 1⟩, "s12_c_2_A", "s12_c_2_A", .printedPath⟩,
  ⟨⟨"541A", "s2A_5", "s12_c_ii_B", 1⟩, "s12_c_2_B", "s12_c_2_B", .printedPath⟩,
  ⟨⟨"541A", "s2A_5", "s12_c_iii", 1⟩, "s12_c_3", "s12_c_3", .printedPath⟩,
  ⟨⟨"541A", "s2A_5", "s4_3_a_i", 1⟩, "s4_3_a_1", "s4_3_a_1", .printedPath⟩,
  ⟨⟨"541A", "s2A_5", "s4_3_b_i", 1⟩, "s4_3_b_1", "s4_3_b_1", .printedPath⟩,
  ⟨⟨"541B", "s2A_4", "s19_4A_a_i", 1⟩, "s19_4A_a_1", "s19_4A_a_1", .printedPath⟩,
  ⟨⟨"541B", "s2A_4", "s19_4A_a_ii", 1⟩, "s19_4A_a_2", "s19_4A_a_2", .printedPath⟩,
  ⟨⟨"541B", "s2A_4", "s19_4A_b_i", 1⟩, "s19_4A_b_1", "s19_4A_b_1", .printedPath⟩,
  ⟨⟨"541B", "s2A_4", "s19_4A_b_ii", 1⟩, "s19_4A_b_2", "s19_4A_b_2", .printedPath⟩,
  ⟨⟨"541B", "s2A_4", "s26A_12_a_ii", 1⟩, "s26A_12_a_2", "s26A_12_a_2", .printedPath⟩,
  ⟨⟨"541B", "s2A_4", "s26A_12_b_i", 1⟩, "s26A_12_b_1", "s26A_12_b_1", .printedPath⟩,
  ⟨⟨"541B", "s2A_4", "s26A_12_b_ii", 1⟩, "s26A_12_b_2", "s26A_12_b_2", .printedPath⟩,
  ⟨⟨"541B", "s2A_4", "s26A_12_c_i", 2⟩, "s26A_12_c_1", "s26A_12_c_1", .printedPath⟩,
  ⟨⟨"541B", "s2A_4", "s26A_12_c_ii", 1⟩, "s26A_12_c_2", "s26A_12_c_2", .printedPath⟩,
  ⟨⟨"541B", "s2A_4", "s26_4A_a_i_B", 1⟩, "", "", .layout⟩,
  ⟨⟨"541B", "s2A_4", "s26_4A_a_ii_B", 1⟩, "", "", .layout⟩,
  ⟨⟨"541B", "s2A_4", "s26_4A_b_i_A", 1⟩, "", "", .layout⟩,
  ⟨⟨"541B", "s2A_4", "s26_4A_b_i_B", 1⟩, "", "", .layout⟩,
  ⟨⟨"541B", "s2A_4", "s26_4A_b_ii_A", 1⟩, "", "", .layout⟩,
  ⟨⟨"541B", "s2A_4", "s26_4A_b_ii_B", 1⟩, "", "", .layout⟩,
  ⟨⟨"541B", "s2A_4", "s26_4A_c_i", 3⟩, "", "", .layout⟩,
  ⟨⟨"541B", "s2A_4", "s26_4A_c_ii", 1⟩, "", "", .layout⟩,
  ⟨⟨"541B", "s2A_4", "s29_1A_b_i", 1⟩, "s29_1A_b_1", "s29_1A_b_1", .printedPath⟩,
  ⟨⟨"541B", "s2A_5", "s19_4A_a_i", 1⟩, "s19_4A_a_1", "s19_4A_a_1", .printedPath⟩,
  ⟨⟨"541B", "s2A_5", "s19_4A_b_i", 1⟩, "s19_4A_b_1", "s19_4A_b_1", .printedPath⟩,
  ⟨⟨"541K", "s1A_4", "s19A_12_a_ii", 1⟩, "s19A_12_a_2", "s19A_12_a_2", .printedPath⟩,
  ⟨⟨"541K", "s1A_4", "s19A_12_b_i", 2⟩, "s19A_12_b_1", "s19A_12_b_1", .printedPath⟩,
  ⟨⟨"541K", "s1A_4", "s19A_12_b_ii", 1⟩, "s19A_12_b_2", "s19A_12_b_2", .printedPath⟩,
  ⟨⟨"547A", "s8_1_b", "s7_2_a_i", 1⟩, "s7_2_a_1", "s7_2_a_1", .printedPath⟩,
  ⟨⟨"547A", "s8_1_c", "s7_2_b_i", 1⟩, "s7_2_b_1", "s7_2_b_1", .printedPath⟩,
  ⟨⟨"57", "s32NB_1", "s32NA_1_b_ii", 1⟩, "s32NA_1_b_2", "s32NA_1_b_2", .printedPath⟩,
  ⟨⟨"57", "s43N_1_50_2", "s32NA_1_a_ii", 1⟩, "s32NA_1_a_2", "s32NA_1_a_2", .printedPath⟩,
  ⟨⟨"571", "s122_4", "s121_2_b_i", 1⟩, "s121_2_b_1", "s121_2_b_1", .printedPath⟩,
  ⟨⟨"571AN", "s14_b_1", "s6_1_a_i", 1⟩, "s6_1_a_1", "s6_1_a_1", .printedPath⟩,
  ⟨⟨"571V", "s10_1", "s9_3_b_iii", 1⟩, "s9_3_b_3", "s9_3_b_3", .printedPath⟩,
  ⟨⟨"584", "s8ZZT_1_b_1", "s8ZZS_2_b_ii", 1⟩, "s8ZZS_2_b_2", "s8ZZS_2_b_2", .printedPath⟩,
  ⟨⟨"588", "s37J_1_a", "s37D_3_b_iv", 1⟩, "s37D_3_b_4", "s37D_3_b_4", .printedPath⟩,
  ⟨⟨"588", "s37J_1_b", "s37E_3_b_iii", 1⟩, "s37E_3_b_3", "s37E_3_b_3", .printedPath⟩,
  ⟨⟨"588", "s37W_1_a", "s37U_1_c_i", 1⟩, "s37U_1_c_1", "s37U_1_c_1", .printedPath⟩,
  ⟨⟨"588B", "s16_3", "s20T", 1⟩, "", "", .history⟩,
  ⟨⟨"588B", "s16_3", "s20X", 1⟩, "", "", .history⟩,
  ⟨⟨"591", "s2_1", "s1_2", 1⟩, "", "", .history⟩,
  ⟨⟨"599", "s17_a", "s16_1", 1⟩, "", "", .history⟩,
  ⟨⟨"603C", "s17_1", "s7_1_c_i", 1⟩, "s7_1_c_1", "s7_1_c_1", .printedPath⟩,
  ⟨⟨"603C", "s2_1", "s7_1_c_ii", 1⟩, "s7_1_c_2", "s7_1_c_2", .printedPath⟩,
  ⟨⟨"613A", "s3B_1", "s3A_2_a_i", 1⟩, "s3A_2_a_1", "s3A_2_a_1", .printedPath⟩,
  ⟨⟨"613A", "s3C", "s3A_2_a_iii", 1⟩, "s3A_2_a_3", "s3A_2_a_3", .printedPath⟩,
  ⟨⟨"613A", "s3N", "s3M_2_a_i", 1⟩, "s3M_2_a_1", "s3M_2_a_1", .printedPath⟩,
  ⟨⟨"613A", "s3O", "s3M_2_a_iii", 1⟩, "s3M_2_a_3", "s3M_2_a_3", .printedPath⟩,
  ⟨⟨"613A", "s3ZA", "s3Z_2_a_iii", 1⟩, "s3Z_2_a_3", "s3Z_2_a_3", .printedPath⟩,
  ⟨⟨"613A", "s3ZA_b", "s3Z_2_a_i", 1⟩, "s3Z_2_a_1", "s3Z_2_a_1", .printedPath⟩,
  ⟨⟨"613A", "s3ZK_1_e", "s3Z_2_a_i", 1⟩, "s3Z_2_a_1", "s3Z_2_a_1", .printedPath⟩,
  ⟨⟨"615", "s53ZD_1_a", "s53Z_2_a_i", 1⟩, "s53Z_2_a_1", "s53Z_2_a_1", .printedPath⟩,
  ⟨⟨"615", "s53ZVJ_1_a", "s53ZVF_2_a_i", 1⟩, "s53ZVF_2_a_1", "s53ZVF_2_a_1", .printedPath⟩,
  ⟨⟨"619D", "s13_3_a", "s13_2_b_i", 1⟩, "s13_2_b_1", "s13_2_b_1", .printedPath⟩,
  ⟨⟨"619D", "s13_3_b", "s13_2_b_ii", 1⟩, "s13_2_b_2", "s13_2_b_2", .printedPath⟩,
  ⟨⟨"619D", "s13_4_a_1", "s13_2_b_i", 1⟩, "s13_2_b_1", "s13_2_b_1", .printedPath⟩,
  ⟨⟨"619D", "s13_4_a_2", "s13_2_b_ii", 1⟩, "s13_2_b_2", "s13_2_b_2", .printedPath⟩,
  ⟨⟨"619D", "s13_4_b", "s13_2_b_i", 1⟩, "s13_2_b_1", "s13_2_b_1", .printedPath⟩,
  ⟨⟨"620", "s7_a", "s44", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"620", "s7_c", "s47", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"625", "s30B", "s37A_a_i", 1⟩, "s37A_a_1", "s37A_a_1", .printedPath⟩,
  ⟨⟨"625", "s30C", "s37A_a_ii", 1⟩, "s37A_a_2", "s37A_a_2", .printedPath⟩,
  ⟨⟨"626B", "s4_1_b_8", "s7_1_a_ii", 1⟩, "s7_1_a_2", "s7_1_a_2", .printedPath⟩,
  ⟨⟨"626B", "s4_1_b_9", "s8_1_a_ii", 1⟩, "s8_1_a_2", "s8_1_a_2", .printedPath⟩,
  ⟨⟨"626B", "s5_1_b_6", "s7_1_a_ii", 1⟩, "s7_1_a_2", "s7_1_a_2", .printedPath⟩,
  ⟨⟨"626B", "s5_1_b_7", "s8_1_a_ii", 1⟩, "s8_1_a_2", "s8_1_a_2", .printedPath⟩,
  ⟨⟨"627", "s2", "s9_1_a_i", 1⟩, "s9_1_a_1", "s9_1_a_1", .printedPath⟩,
  ⟨⟨"627", "s2", "s9_1_a_ii", 1⟩, "s9_1_a_2", "s9_1_a_2", .printedPath⟩,
  ⟨⟨"628", "s78_2_a", "s8_1_b_i", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"628", "s78_2_a", "s8_3", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"628", "s78_2_b", "s8_1_b_ii", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"628", "s78_2_c", "s8_3", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"628B", "s33_1_c", "s32_2_a_i", 2⟩, "s32_2_a_1", "s32_2_a_1", .printedPath⟩,
  ⟨⟨"628B", "s33_1_d", "s32_2_a_ii", 2⟩, "s32_2_a_2", "s32_2_a_2", .printedPath⟩,
  ⟨⟨"628B", "s34_1_c", "s32_2_b_i", 2⟩, "s32_2_b_1", "s32_2_b_1", .printedPath⟩,
  ⟨⟨"628B", "s34_1_d", "s32_2_b_ii", 2⟩, "s32_2_b_2", "s32_2_b_2", .printedPath⟩,
  ⟨⟨"629", "s14_1", "s13_1_f_i", 1⟩, "s13_1_f_1", "s13_1_f_1", .printedPath⟩,
  ⟨⟨"629", "s15_2_b", "s13_1_f_i", 1⟩, "s13_1_f_1", "s13_1_f_1", .printedPath⟩,
  ⟨⟨"630", "s19_2", "s18_1_a_iii", 1⟩, "s18_1_a_3", "s18_1_a_3", .printedPath⟩,
  ⟨⟨"630", "s24_1", "s23_1_b_ii", 1⟩, "s23_1_b_2", "s23_1_b_2", .printedPath⟩,
  ⟨⟨"630", "s25_1", "s23_1_b_iii", 1⟩, "s23_1_b_3", "s23_1_b_3", .printedPath⟩,
  ⟨⟨"630", "s84_1_e", "s40_1_a_ii", 1⟩, "s40_1_a_2", "s40_1_a_2", .printedPath⟩,
  ⟨⟨"630", "s99A", "s40_1_a_ii", 1⟩, "s40_1_a_2", "s40_1_a_2", .printedPath⟩,
  ⟨⟨"633", "s143", "s6A", 1⟩, "", "", .amendment⟩,
  ⟨⟨"633", "s146", "s3_a", 1⟩, "", "", .amendment⟩,
  ⟨⟨"633", "s147_3", "s11_3", 1⟩, "", "", .amendment⟩,
  ⟨⟨"633", "s152", "s33_6_a", 1⟩, "", "", .amendment⟩,
  ⟨⟨"633", "s153", "s26D_5", 1⟩, "", "", .amendment⟩,
  ⟨⟨"633", "s163_1", "s5_1_c", 1⟩, "", "", .amendment⟩,
  ⟨⟨"633", "s163_2", "s5_1_c", 1⟩, "", "", .amendment⟩,
  ⟨⟨"633", "s164", "s3_1_b_ii", 1⟩, "", "", .amendment⟩
]

def reviewed005 : List Item := [
  ⟨⟨"633", "s165_2", "s3_aa", 1⟩, "", "", .amendment⟩,
  ⟨⟨"633", "s186", "s20I_l", 1⟩, "", "", .amendment⟩,
  ⟨⟨"633", "s189_1", "s15A_9", 1⟩, "", "", .amendment⟩,
  ⟨⟨"633", "s189_2", "s15A_9", 1⟩, "", "", .amendment⟩,
  ⟨⟨"633", "s189_3", "s15A_9", 1⟩, "", "", .amendment⟩,
  ⟨⟨"633", "s192_1", "s35_1_b_ii", 1⟩, "", "", .amendment⟩,
  ⟨⟨"633", "s192_2", "s35_1_b", 1⟩, "", "", .amendment⟩,
  ⟨⟨"633", "s192_3", "s35_1_b_iii", 1⟩, "", "", .amendment⟩,
  ⟨⟨"633", "s194", "s4_1", 1⟩, "", "", .amendment⟩,
  ⟨⟨"634", "s19_2", "s8_2_a_iii", 1⟩, "s8_2_a_3", "s8_2_a_3", .printedPath⟩,
  ⟨⟨"637", "s5_n", "s51_1_h_ii", 1⟩, "s51_1_h_2", "s51_1_h_2", .printedPath⟩,
  ⟨⟨"637", "s5_r", "s59_1_b_ii", 1⟩, "s59_1_b_2", "s59_1_b_2", .printedPath⟩,
  ⟨⟨"637", "s76_1_b", "s179_1", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"651", "s71_1", "s7_1", 1⟩, "", "", .amendment⟩,
  ⟨⟨"651", "s71_2", "s7_1", 1⟩, "", "", .amendment⟩,
  ⟨⟨"651", "s71_3", "s7_1_d", 1⟩, "", "", .amendment⟩,
  ⟨⟨"651", "s71_4", "s7_1", 1⟩, "", "", .amendment⟩,
  ⟨⟨"651", "s72", "s59ZF", 1⟩, "", "", .amendment⟩,
  ⟨⟨"652", "s2_1", "s19_2_c_i", 1⟩, "s19_2_c_1", "s19_2_c_1", .printedPath⟩,
  ⟨⟨"656", "s13_1_b", "s10_1_b_ii", 1⟩, "s10_1_b_2", "s10_1_b_2", .printedPath⟩,
  ⟨⟨"656", "s13_3_b", "s10_2_b_ii", 1⟩, "s10_2_b_2", "s10_2_b_2", .printedPath⟩,
  ⟨⟨"656", "s16", "s15_5_b_ii", 1⟩, "s15_5_b_2", "s15_5_b_2", .printedPath⟩,
  ⟨⟨"656", "s22_1_a", "s15_5_b_ii", 1⟩, "s15_5_b_2", "s15_5_b_2", .printedPath⟩,
  ⟨⟨"656", "s2_1", "s15_5_b_i", 1⟩, "s15_5_b_1", "s15_5_b_1", .printedPath⟩,
  ⟨⟨"656", "s30_1_a", "s31_1_b_i", 1⟩, "s31_1_b_1", "s31_1_b_1", .printedPath⟩,
  ⟨⟨"656", "s30_1_b", "s31_1_b_iii", 1⟩, "s31_1_b_3", "s31_1_b_3", .printedPath⟩,
  ⟨⟨"656", "s34_1_b_1", "s35_1_b_i", 1⟩, "s35_1_b_1", "s35_1_b_1", .printedPath⟩,
  ⟨⟨"656", "s34_1_b_2", "s35_1_b_iii", 1⟩, "s35_1_b_3", "s35_1_b_3", .printedPath⟩,
  ⟨⟨"658", "s18_1_a", "s17_1_c_ii", 1⟩, "s17_1_c_2", "s17_1_c_2", .printedPath⟩,
  ⟨⟨"658", "s22_1_a", "s21_1_c_ii", 1⟩, "s21_1_c_2", "s21_1_c_2", .printedPath⟩,
  ⟨⟨"658", "s24_5", "s22_2_e_iii", 1⟩, "s22_2_e_3", "s22_2_e_3", .printedPath⟩,
  ⟨⟨"658", "s32_4", "s18_2_e_iii", 1⟩, "s18_2_e_3", "s18_2_e_3", .printedPath⟩,
  ⟨⟨"658", "s33_1", "s31_6_b_ii", 1⟩, "s31_6_b_2", "s31_6_b_2", .printedPath⟩,
  ⟨⟨"658", "s94", "s24AA_10", 1⟩, "", "", .amendment⟩,
  ⟨⟨"658", "s95", "s24C_7", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s106_3_b_3", "s80C", 1⟩, "", "", .otherInstrument⟩,
  ⟨⟨"A305", "s124", "s77_3", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s125_1", "s181_1", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s125_2", "s181_1", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s126_1", "s186_1", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s126_2", "s186_1", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s127_1", "s360C_1", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s127_2", "s360C_2", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s127_3", "s360C_3", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s128", "s360G", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s129", "s360M", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s130_1", "s360N", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s130_1", "s360N_1", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s130_2", "s360N_1", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s130_3", "s360N_1", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s131", "s15_1_a_iii", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s133", "s29_1_c", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s134_1", "s2_1", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s134_2", "s2_1", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s134_3", "s2_1", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s134_4", "s2_4", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s135", "s5A_3_b", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s136", "s5D_1_b", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s140", "s9_3", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s141", "s9G", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s142_1", "s14A_1", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s142_2", "s14A", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s143", "s51_2", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s144_1", "s79I_2_a", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s144_2", "s79I_2", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s147_1", "s123_1", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s147_2", "s123_1", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s147_3", "s123_1A_b", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s147_4", "s123_1B_a", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s147_5", "s123_1B_a", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s147_7", "s123_1B_e", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s147_8", "s123_1B_f", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s149_3", "s13_1_c", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s153", "s2_2", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s154", "s31_1_a", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s157_1", "s17A_1", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s157_2", "s17A_4", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s158", "s17B_5", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s159_1", "s17BA_1", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s159_2", "s17BA_1", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s160_1", "s17BB", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s160_1", "s17BB_1", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s160_2", "s17BB_1", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s160_3", "s17BB_1", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s161", "s31_1_c", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s162", "s3_6_m", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s169_4", "s18_5", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s169_5", "s18_5", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s169_7", "s18_7", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s171_1", "s20_2", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s171_2", "s20_2_a", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s171_3", "s20_4", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s171_4", "s20_6", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s172", "s21_4", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s173_2", "s22_4", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s173_3", "s22_6", 1⟩, "", "", .amendment⟩
]

def reviewed006 : List Item := [
  ⟨⟨"A305", "s176", "s11_1", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s178", "s39_1_c", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s179", "s40_1_b_iii_C", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s180", "s14_1_c", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s181", "s19_1_c", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s183", "s26A_1_c", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s184", "s14_1_g", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s185", "s16_5_c", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s186", "s26_1_c", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s188", "s9_1_c", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s189", "s23_1_c", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A305", "s190", "s4_1_a_vi", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A405", "s13_1", "s11_6_a", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A405", "s13_2", "s11_9", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A405", "s13_3", "s11_9", 1⟩, "", "", .amendment⟩,
  ⟨⟨"A405", "s14", "s4_1_a_v", 1⟩, "", "", .amendment⟩
]

def reviewed : List Item :=
  reviewed002 ++ reviewed003 ++ reviewed004 ++ reviewed005 ++ reviewed006

def noExactKeyBlocks : List Addresses.Block :=
  [batch002, batch003, batch004, batch005, batch006]

def blockProjection (bs : List Addresses.Block) : List (State × State × List Hit) :=
  bs.map fun b => (b.en, b.tc, b.rows)

/-! ## 1. Five-batch `.noExactKey` bijection and route distribution · 五批查無對應條文配對及核查分類 -/

theorem noExactKey_block_partition :
    blockProjection
      (Addresses.Snapshot.blocks.filter fun b =>
        decide (b.result = Addresses.Result.noExactKey)) =
      blockProjection noExactKeyBlocks := by
  decide +kernel

theorem batch002_bijection : reviewed002.map Item.hit = batch002.rows := rfl
theorem batch003_bijection : reviewed003.map Item.hit = batch003.rows := rfl
theorem batch004_bijection : reviewed004.map Item.hit = batch004.rows := rfl
theorem batch005_bijection : reviewed005.map Item.hit = batch005.rows := rfl
theorem batch006_bijection : reviewed006.map Item.hit = batch006.rows := rfl

theorem reviewed_covers_noExactKey :
    reviewed.map Item.hit =
      (noExactKeyBlocks.map Addresses.Block.rows).flatten := by
  simp [reviewed, noExactKeyBlocks, batch002_bijection, batch003_bijection,
    batch004_bijection, batch005_bijection, batch006_bijection, List.append_assoc]

def routeTally (rt : Route) : Nat × Nat :=
  let m := reviewed.filter (·.route == rt)
  (m.length, (m.map fun i => i.hit.occurrences).sum)

theorem route_totals_and_printed_gate :
    reviewed.length = 400 ∧
    (reviewed.map fun i => i.hit.occurrences).sum = 415 ∧
    (reviewed.map fun i => i.hit.chapter).eraseDups.length = 86 ∧
    allRoutes.map routeTally =
      [(197, 206), (100, 100), (66, 66), (15, 19), (11, 13), (6, 6), (5, 5)] ∧
    (reviewed.all fun i =>
      if i.route == .printedPath then
        decide (i.printedEn ≠ "" ∧ i.printedTc ≠ "")
      else
        decide (i.printedEn = "" ∧ i.printedTc = "")) = true := by
  decide +kernel

private def replayDoc (docOpt : Option Document) (marks : List Mark) :
    Option (String × Scope) :=
  docOpt.map fun doc => (doc.digest.sha256, marks.foldl descend (start doc.edition))

/-! ## 2. `layout` route screens · Cap. 541B s. 2A(4) and Cap. 155L s. 382(1)–(7) · 排版層級異常篩查（第 541B 章及第 155L 章） -/

def layoutItems : List Item :=
  reviewed.filter (·.route == .layout)

theorem layout_partition :
    layoutItems.length = 11 ∧
    (layoutItems.map fun i => i.hit.occurrences).sum = 13 ∧
    (layoutItems.filter (fun i => i.hit.chapter == "541B" && i.hit.source == "s2A_4")).length = 8 ∧
    (layoutItems.filter (fun i => i.hit.chapter == "155L")).map Item.hit =
      [⟨"155L", "s382_5", "s281I_2_e", 1⟩,
       ⟨"155L", "s382_6", "s281J_2_e", 1⟩,
       ⟨"155L", "s382_7", "s281K_2_b", 1⟩] := by
  decide +kernel

def cap541BEnSha : String :=
  "5d74ff5af06244253a64e00c21dfa4c89fe87e789ba916e86cc19fad44128e3a"
def cap541BZhSha : String :=
  "aadbc57b4b4b38ba4a1b224a146387d48a8bc78d1ad1fb276cd2d5287ffbf9c2"
def cap155LEnSha : String :=
  "08c8c545b4db5ae04551b46b1e342c135d45461d67cf02d72c245122f9e8f24f"
def cap155LZhSha : String :=
  "58999c26011e7c2b81fac4cdc00a549e67b70a0b79bee4af53d158b99a329fa1"

/-- Both referring provisions and the immediate parent subsections (`Cap. 541B
s. 26(4A)` and `Cap. 155L s. 281I(2)`) replay to `Scope.operationalPath`; exact
leaf lookup fails only because XML sibling flattening (`541B`) and inline
`<formula>` elements (`155L`) alter descendant `temporalId` nesting. -/
theorem layout_edition_paths :
    replayDoc Current.Snapshot.block0159.rows[8]?
      [.absent, .operational, .operational, .absent] =
      some (cap541BEnSha, .operationalPath) ∧
    replayDoc Current.Snapshot.block0159.rows[9]?
      [.absent, .operational, .operational, .absent] =
      some (cap541BZhSha, .operationalPath) ∧
    replayDoc Current.Snapshot.block0042.rows[28]?
      [.absent, .operational, .operational, .operational, .absent] =
      some (cap155LEnSha, .operationalPath) ∧
    replayDoc Current.Snapshot.block0042.rows[29]?
      [.absent, .operational, .operational, .operational, .absent] =
      some (cap155LZhSha, .operationalPath) := by
  decide +kernel

/-- Cap. 541B s. 2A(4)(a)–(c) inclement-weather postponement screen for paired
Table 1 electoral-registration deadlines (including the 8 sibling-flattened
`s. 26(4A)` rows): postponement applies only when the provision pair appears
opposite in Column 1 and Column 2 of Table 1, the former provision specifies a
day and month under `s. 2A(4)(a)` (not merely a relative deadline that happens
to fall on the same date), both prescribe the same date, and that date falls on
an inclement weather warning day. `nextNonWarningWorkingDay`, when present, is
assumed to be a caller-supplied valid working day outside any inclement weather
warning day. -/
inductive WeatherRollover541B where
  | outsideTable1OrDifferentDates
  | formerMissingDayAndMonth
  | keepPrescribedDate
  | postponedToWorkingDay (substitutedDay : Nat)
  | missingNextNonWarningWorkingDay
  deriving Repr, DecidableEq, BEq

def screenCap541B_2A_4 (pairedInTable1 formerSpecifiesDayAndMonth
    sameDatePrescribed fallsOnInclementWeatherDay : Bool)
    (nextNonWarningWorkingDay : Option Nat) : WeatherRollover541B :=
  if !pairedInTable1 || !sameDatePrescribed then
    .outsideTable1OrDifferentDates
  else if !formerSpecifiesDayAndMonth then
    .formerMissingDayAndMonth
  else if !fallsOnInclementWeatherDay then
    .keepPrescribedDate
  else
    match nextNonWarningWorkingDay with
    | some d => .postponedToWorkingDay d
    | none => .missingNextNonWarningWorkingDay

theorem cap541B_s2A_4_a_requires_day_and_month (weather : Bool)
    (nextDay : Option Nat) :
    screenCap541B_2A_4 true false true weather nextDay = .formerMissingDayAndMonth := by
  simp [screenCap541B_2A_4]

theorem cap541B_rollover_boundaries :
    screenCap541B_2A_4 true true true true (some 20260504) = .postponedToWorkingDay 20260504 ∧
    -- Two relative deadlines happening to land on the same date do not satisfy s. 2A(4)(a).
    screenCap541B_2A_4 true false true true (some 20260504) = .formerMissingDayAndMonth ∧
    screenCap541B_2A_4 true true false true (some 20260504) = .outsideTable1OrDifferentDates ∧
    screenCap541B_2A_4 false true true true (some 20260504) = .outsideTable1OrDifferentDates ∧
    screenCap541B_2A_4 true true true false (some 20260504) = .keepPrescribedDate ∧
    screenCap541B_2A_4 true true true true none = .missingNextNonWarningWorkingDay := by
  decide

inductive StmRiskClass where
  | standardSevenClass
  | group2aCryptoAsset
  deriving Repr, DecidableEq, BEq

inductive SbmAggregationTarget where
  | deltaSensitivity_281I_2_a
  | deltaBucketCapital_281I_2_e
  | vegaBucketCapital_281J_2_e
  | curvatureBucketCapital_281K_2_b
  deriving Repr, DecidableEq, BEq

inductive BcrFormula where
  | formula27M | formula27P | formula27T | formula27V
  | formula31  | formula32  | formula32A | formula32B
  deriving Repr, DecidableEq, BEq

/-- Cap. 155L s. 382(1), (3)–(7): applies only to exposures assigned to an
authorized institution's **trading book** under the STM market-risk approach
(`assignedToTradingBook = false` returns `none`); for Group 2a cryptoassets in
the trading book, Formulas 31, 32, 32A, and 32B substitute for Formulas 27M,
27P, 27T, and 27V across `ss. 281I(2)(a), 281I(2)(e), 281J(2)(e), 281K(2)(b)`. -/
def selectSbmFormula (assignedToTradingBook : Bool) (rc : StmRiskClass)
    (t : SbmAggregationTarget) : Option BcrFormula :=
  if !assignedToTradingBook then
    none
  else
    some <|
      match rc, t with
      | .standardSevenClass, .deltaSensitivity_281I_2_a => .formula27M
      | .standardSevenClass, .deltaBucketCapital_281I_2_e => .formula27P
      | .standardSevenClass, .vegaBucketCapital_281J_2_e => .formula27T
      | .standardSevenClass, .curvatureBucketCapital_281K_2_b => .formula27V
      | .group2aCryptoAsset, .deltaSensitivity_281I_2_a => .formula31
      | .group2aCryptoAsset, .deltaBucketCapital_281I_2_e => .formula32
      | .group2aCryptoAsset, .vegaBucketCapital_281J_2_e => .formula32A
      | .group2aCryptoAsset, .curvatureBucketCapital_281K_2_b => .formula32B

theorem crypto2a_trading_book_substitutes_and_banking_book_excluded
    (t : SbmAggregationTarget) (rc : StmRiskClass) :
    selectSbmFormula false rc t = none ∧
    selectSbmFormula true .group2aCryptoAsset t ≠
      selectSbmFormula true .standardSevenClass t := by
  refine ⟨rfl, ?_⟩
  cases t <;> decide

/-! ## 3. `schedule` route screen · Cap. 112 s. 80(2Z) → Schedule 16E vs. main-body collision · 附表範圍與正文碰撞篩查（第 112 章附表 16E） -/

def scheduleItems : List Item :=
  reviewed.filter (·.route == .schedule)

/-- The six lower-numbered paragraphs of `Cap. 112 s. 80(2Z)` (`(a)` `s. 28(2)`
and `(f)–(j)` `s. 29(2)–(6)`, with `(i)` encoded as `_1`) silently match
main-body `Cap. 112` personal-allowance subsections `ss. 28(2), 29(2)–(6)` in
`batch025` (`.bothOperational`), whereas the six higher-numbered subsections
(`s. 28(3)–(6)` and `s. 29(7)–(8)`) exceed the main-body subsection counts and
surface in `batch002` (`.noExactKey`). -/
def cap112Colliding80_2ZHits : List Hit := [
  ⟨"112", "s80_2Z_1", "s29_5", 1⟩,
  ⟨"112", "s80_2Z_a", "s28_2", 1⟩,
  ⟨"112", "s80_2Z_f", "s29_2", 1⟩,
  ⟨"112", "s80_2Z_g", "s29_3", 1⟩,
  ⟨"112", "s80_2Z_h", "s29_4", 1⟩,
  ⟨"112", "s80_2Z_j", "s29_6", 1⟩
]

theorem schedule_exact_and_main_body_collision :
    scheduleItems.map Item.hit =
      [⟨"112", "s80_2Z_50", "s29_8", 1⟩,
       ⟨"112", "s80_2Z_b", "s28_3", 1⟩,
       ⟨"112", "s80_2Z_c", "s28_4", 1⟩,
       ⟨"112", "s80_2Z_d", "s28_5", 1⟩,
       ⟨"112", "s80_2Z_e", "s28_6", 1⟩,
       ⟨"112", "s80_2Z_k", "s29_7", 1⟩] ∧
    batch025.result = .bothOperational ∧
    (∀ h ∈ cap112Colliding80_2ZHits, h ∈ batch025.rows) := by
  decide +kernel

def cap112EnSha : String :=
  "50d7ff5d8fc1e47e01609eb0935c4665e59f29c61c01329b371f46ed84234c1c"
def cap112ZhSha : String :=
  "abe0febc1d4a638b460443bbb3ab6ef36a701896c27ebf8a492a45f79cf975d8"

/-- Both `s. 80(2Z)` and `Schedule 16E` (`sch16E`) exist in Cap. 112
(`block0014.rows[18..19]`, replaying to `.checkEdition` because Cap. 112
contains uncommenced/pending markers elsewhere in the chapter). -/
theorem cap112_schedule16E_paths :
    replayDoc Current.Snapshot.block0014.rows[18]?
      [.absent, .operational, .operational, .absent] =
      some (cap112EnSha, .checkEdition) ∧
    replayDoc Current.Snapshot.block0014.rows[19]?
      [.absent, .operational, .operational, .absent] =
      some (cap112ZhSha, .checkEdition) ∧
    replayDoc Current.Snapshot.block0014.rows[18]?
      [.absent, .operational] =
      some (cap112EnSha, .checkEdition) ∧
    replayDoc Current.Snapshot.block0014.rows[19]?
      [.absent, .operational] =
      some (cap112ZhSha, .checkEdition) := by
  decide +kernel

inductive Cap112Namespace where
  | ordinanceBodyAllowances   -- Cap. 112 Part 5 ss. 28–29 (personal allowances)
  | schedule16EFamilyVehicles -- Cap. 112 Sch. 16E ss. 28–29 (FIHV / FSPE records & returns)
  deriving Repr, DecidableEq, BEq

def topSectionKey (key : String) : String :=
  String.ofList (key.toList.takeWhile (· ≠ '_'))

theorem schedule_scope_required_for_cap112_80_2Z :
    topSectionKey "s28_3" = "s28" ∧
    ¬ ∃ f : String → Cap112Namespace,
      f (topSectionKey "s28_3") = .schedule16EFamilyVehicles ∧
      f "s28" = .ordinanceBodyAllowances := by
  refine ⟨by decide, ?_⟩
  rintro ⟨f, hSch, hBody⟩
  have hEq : topSectionKey "s28_3" = "s28" := by decide
  rw [hEq] at hSch
  exact (by decide :
    Cap112Namespace.schedule16EFamilyVehicles ≠ .ordinanceBodyAllowances)
    (hSch.symm.trans hBody)

/-! ## 4. `printedPath` XML-defect anomalies · Cap. 514 bilingual split and Cap. 159 `s2_3` collision · 印刷層級雙語識別碼異常（第 514 章及第 159 章） -/

def bilingualSplitItems : List Item :=
  reviewed.filter fun i => i.route == .printedPath && i.printedEn != i.printedTc

def corruptedS2_3Items : List Item :=
  reviewed.filter fun i => i.printedEn == "s2_3"

theorem printedPath_xml_anomalies :
    bilingualSplitItems =
      [⟨⟨"514", "s114A_6", "s113_1A_b_i", 1⟩, "s113_1A_b_1", "s113_1_b_i", .printedPath⟩,
       ⟨⟨"514", "s114A_6", "s113_1A_b_iii", 1⟩, "s113_1A_b_3", "s113_1_b_iii", .printedPath⟩,
       ⟨⟨"514", "s127C_2_c", "s113_1A_b_ii", 1⟩, "s113_1A_b_2", "s113_1_b_ii", .printedPath⟩] ∧
    corruptedS2_3Items.map Item.hit =
      [⟨"159", "s7AF_1", "s7AC_1", 1⟩,
       ⟨"159", "s7AF_2", "s7AC_1", 1⟩,
       ⟨"159", "s7AF_3", "s7AC_1", 1⟩,
       ⟨"159", "s7AH", "s7AC_1", 1⟩] := by
  decide +kernel

theorem no_single_xml_key_for_cap514_s113 :
    ∀ i ∈ bilingualSplitItems,
      ¬ ∃ k : String, k = i.printedEn ∧ k = i.printedTc := by
  intro i hi ⟨k, hEn, hTc⟩
  have hFilt := (List.mem_filter.mp hi).2
  simp [bne_iff_ne] at hFilt
  exact hFilt.2 (hEn.symm.trans hTc)

end HKLaw.MissingReview
