import HKLaw.Appointments

-- Generated from the dated bilingual projection by scripts/appointments.py.
-- Department of Justice, HKeL via DATA.GOV.HK. Source rights remain with the providers.
namespace HKLaw.Appointments.Snapshot

set_option maxRecDepth 8192
set_option maxHeartbeats 4000000

def cap1075_s8_5 : Row :=
  ⟨⟨"1075", "2012-08-02", "s8_5", 67, 67⟩,
   "Council", "校董會", .may, .ke,
   .person, .person, .unmarked, .unmarked, none, none⟩
theorem cap1075_s8_5_reading : cap1075_s8_5.mandate = some .authority := by decide +kernel

def cap1075_s15_1 : Row :=
  ⟨⟨"1075", "2012-08-02", "s15_1", 139, 139⟩,
   "Council", "校董會", .shall, .xu,
   .auditor, .auditor, .unmarked, .unmarked, none, none⟩
theorem cap1075_s15_1_reading : cap1075_s15_1.mandate = some .duty := by decide +kernel

def cap1114_s24_1 : Row :=
  ⟨⟨"1114", "2022-11-03", "s24_1", 122, 123⟩,
   "Council", "發展局", .shall, .xu,
   .auditor, .auditor, .unmarked, .unmarked, none, none⟩
theorem cap1114_s24_1_reading : cap1114_s24_1.mandate = some .duty := by decide +kernel

def cap1115_s25_1 : Row :=
  ⟨⟨"1115", "2025-03-28", "s25_1", 103, 104⟩,
   "Corporation", "保險局", .shall, .xu,
   .auditor, .auditor, .fsApproval, .fsApproval, none, none⟩
theorem cap1115_s25_1_reading : cap1115_s25_1.mandate = some .duty := by decide +kernel

def cap1116_s18_1 : Row :=
  ⟨⟨"1116", "2022-08-11", "s18_1", 119, 120⟩,
   "Council", "促進局", .shall, .xu,
   .auditor, .auditor, .unmarked, .unmarked, none, none⟩
theorem cap1116_s18_1_reading : cap1116_s18_1.mandate = some .duty := by decide +kernel

def cap1126_s20_4 : Row :=
  ⟨⟨"1126", "2025-10-03", "s20_4", 137, 137⟩,
   "Council", "校董會", .may, .ke,
   .person, .person, .unmarked, .unmarked, none, none⟩
theorem cap1126_s20_4_reading : cap1126_s20_4.mandate = some .authority := by decide +kernel

def cap1126_s26_1 : Row :=
  ⟨⟨"1126", "2025-10-03", "s26_1", 167, 167⟩,
   "University", "大學", .shall, .xu,
   .auditor, .auditor, .unmarked, .unmarked, none, none⟩
theorem cap1126_s26_1_reading : cap1126_s26_1.mandate = some .duty := by decide +kernel

def cap113_s10_3 : Row :=
  ⟨⟨"113", "2026-06-12", "s10_3", 116, 109⟩,
   "Authority", "醫管局", .shall, .xu,
   .auditor, .auditor, .unmarked, .unmarked, none, none⟩
theorem cap113_s10_3_reading : cap113_s10_3.mandate = some .duty := by decide +kernel

def cap1132_s4_4 : Row :=
  ⟨⟨"1132", "2025-05-23", "s4_4", 25, 25⟩,
   "Chancellor", "監督", .may, .ke,
   .person, .person, .councilRecommendation, .councilRecommendation, none, none⟩
theorem cap1132_s4_4_reading : cap1132_s4_4.mandate = some .authority := by decide +kernel

def cap1132_s14_4 : Row :=
  ⟨⟨"1132", "2025-05-23", "s14_4", 132, 132⟩,
   "Council", "校董會", .may, .ke,
   .person, .person, .unmarked, .unmarked, none, none⟩
theorem cap1132_s14_4_reading : cap1132_s14_4.mandate = some .authority := by decide +kernel

def cap1132_s14_5 : Row :=
  ⟨⟨"1132", "2025-05-23", "s14_5", 133, 133⟩,
   "Council", "校董會", .may, .ke,
   .person, .person, .unmarked, .unmarked, none, none⟩
theorem cap1132_s14_5_reading : cap1132_s14_5.mandate = some .authority := by decide +kernel

def cap1132_s20_1 : Row :=
  ⟨⟨"1132", "2025-05-23", "s20_1", 166, 166⟩,
   "University", "大學", .shall, .xu,
   .auditor, .auditor, .unmarked, .unmarked, none, none⟩
theorem cap1132_s20_1_reading : cap1132_s20_1.mandate = some .duty := by decide +kernel

def cap1135_s4_3 : Row :=
  ⟨⟨"1135", "2022-08-18", "s4_3", 21, 21⟩,
   "Academy", "學院", .may, .ke,
   .person, .person, .unmarked, .unmarked, none, none⟩
theorem cap1135_s4_3_reading : cap1135_s4_3.mandate = some .authority := by decide +kernel

def cap1141_s6_3 : Row :=
  ⟨⟨"1141", "2023-07-21", "s6_3", 43, 43⟩,
   "Chancellor", "監督", .may, .ke,
   .person, .person, .unmarked, .unmarked, none, none⟩
theorem cap1141_s6_3_reading : cap1141_s6_3.mandate = some .authority := by decide +kernel

def cap1141_s19_1 : Row :=
  ⟨⟨"1141", "2023-07-21", "s19_1", 149, 147⟩,
   "University", "大學", .shall, .xu,
   .auditor, .auditor, .unmarked, .unmarked, none, none⟩
theorem cap1141_s19_1_reading : cap1141_s19_1.mandate = some .duty := by decide +kernel

def cap1145_s6_4 : Row :=
  ⟨⟨"1145", "2022-04-14", "s6_4", 62, 63⟩,
   "Chancellor", "校監", .may, .ke,
   .person, .person, .councilRecommendation, .councilRecommendation, none, none⟩
theorem cap1145_s6_4_reading : cap1145_s6_4.mandate = some .authority := by decide +kernel

def cap1145_s15_1 : Row :=
  ⟨⟨"1145", "2022-04-14", "s15_1", 166, 167⟩,
   "Council", "校董會", .shall, .xu,
   .auditor, .auditor, .unmarked, .unmarked, none, none⟩
theorem cap1145_s15_1_reading : cap1145_s15_1.mandate = some .duty := by decide +kernel

def cap122_s10_1 : Row :=
  ⟨⟨"122", "2025-08-24", "s10_1", 67, 67⟩,
   "Chief Executive", "行政長官", .may, .ke,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap122_s10_1_reading : cap122_s10_1.mandate = some .authority := by decide +kernel

def cap123_s5_2A : Row :=
  ⟨⟨"123", "2026-03-01", "s5_2A", 315, 314⟩,
   "chairman of a disciplinary board", "紀律委員會主席", .shall, .xu,
   .legalAdviser, .legalAdviser, .unmarked, .unmarked, none, none⟩
theorem cap123_s5_2A_reading : cap123_s5_2A.mandate = some .duty := by decide +kernel

def cap123_s11_3A : Row :=
  ⟨⟨"123", "2026-03-01", "s11_3A", 561, 560⟩,
   "chairman of a disciplinary board", "紀律委員會主席", .shall, .xu,
   .legalAdviser, .legalAdviser, .unmarked, .unmarked, none, none⟩
theorem cap123_s11_3A_reading : cap123_s11_3A.mandate = some .duty := by decide +kernel

def cap131_s17A_4 : Row :=
  ⟨⟨"131", "2023-11-02", "s17A_4", 606, 606⟩,
   "Chief Executive", "行政長官", .may, .ke,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap131_s17A_4_reading : cap131_s17A_4.mandate = some .authority := by decide +kernel

def cap138_s15_2 : Row :=
  ⟨⟨"138", "2026-05-14", "s15_2", 265, 267⟩,
   "Chief Executive", "行政長官", .shall, .xu,
   .person, .person, .unmarked, .unmarked, none, none⟩
theorem cap138_s15_2_reading : cap138_s15_2.mandate = some .duty := by decide +kernel

def cap161_s20X_3 : Row :=
  ⟨⟨"161", "2026-06-18", "s20X_3", 734, 734⟩,
   "Council", "醫務委員會", .must, .xu,
   .member, .member, .unmarked, .unmarked, none, none⟩
theorem cap161_s20X_3_reading : cap161_s20X_3.mandate = some .duty := by decide +kernel

def cap163_s4_1 : Row :=
  ⟨⟨"163", "2022-12-30", "s4_1", 36, 37⟩,
   "Chief Executive", "行政長官", .shall, .xu,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap163_s4_1_reading : cap163_s4_1.mandate = some .duty := by decide +kernel

def cap200_s159AAL_7 : Row :=
  ⟨⟨"200", "2026-11-16", "s159AAL_7", 1203, 1202⟩,
   "Secretary for Justice", "律政司司長", .may, .ke,
   .person, .person, .unmarked, .unmarked, none, none⟩
theorem cap200_s159AAL_7_reading : cap200_s159AAL_7.mandate = some .authority := by decide +kernel

def cap208_s5_2A : Row :=
  ⟨⟨"208", "2023-10-22", "s5_2A", 38, 38⟩,
   "Chief Executive", "行政長官", .may, .ke,
   .member, .member, .unmarked, .unmarked, none, none⟩
theorem cap208_s5_2A_reading : cap208_s5_2A.mandate = some .authority := by decide +kernel

def cap208_s5_8 : Row :=
  ⟨⟨"208", "2023-10-22", "s5_8", 46, 46⟩,
   "Authority", "總監", .shall, .xu,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap208_s5_8_reading : cap208_s5_8.mandate = some .duty := by decide +kernel

def cap261_s3_5_a : Row :=
  ⟨⟨"261", "2014-01-01", "s3_5_a", 13, 13⟩,
   "Chief Executive", "行政長官", .shall, .xu,
   .member, .member, .unmarked, .unmarked, some 3, some 3⟩
theorem cap261_s3_5_a_reading : cap261_s3_5_a.mandate = some .duty := by decide +kernel

def cap277_s6_6 : Row :=
  ⟨⟨"277", "2023-03-16", "s6_6", 37, 37⟩,
   "Director", "處長", .shall, .xu,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap277_s6_6_reading : cap277_s6_6.mandate = some .duty := by decide +kernel

def cap28_s10M_12 : Row :=
  ⟨⟨"28", "2020-09-10", "s10M_12", 283, 283⟩,
   "Director of Highways", "路政署署長", .shall, .xu,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap28_s10M_12_reading : cap28_s10M_12.mandate = some .duty := by decide +kernel

def cap282_s16E_6 : Row :=
  ⟨⟨"282", "2026-05-14", "s16E_6", 729, 730⟩,
   "Commissioner", "處長", .shall, .xu,
   .member, .member, .unmarked, .unmarked, none, none⟩
theorem cap282_s16E_6_reading : cap282_s16E_6.mandate = some .duty := by decide +kernel

def cap283_s6A_1 : Row :=
  ⟨⟨"283", "2026-03-31", "s6A_1", 78, 78⟩,
   "Authority", "委員會", .may, .ke,
   .person, .person, .unmarked, .unmarked, none, none⟩
theorem cap283_s6A_1_reading : cap283_s6A_1.mandate = some .authority := by decide +kernel

def cap285_s32_4 : Row :=
  ⟨⟨"285", "2023-09-01", "s32_4", 148, 149⟩,
   "Chief Executive", "行政長官", .shall, .xu,
   .secretary, .secretary, .unmarked, .unmarked, none, none⟩
theorem cap285_s32_4_reading : cap285_s32_4.mandate = some .duty := by decide +kernel

def cap291_s16_5A : Row :=
  ⟨⟨"291", "2022-11-17", "s16_5A", 114, 114⟩,
   "Director", "處長", .shall, .xu,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap291_s16_5A_reading : cap291_s16_5A.mandate = some .duty := by decide +kernel

def cap311_s63 : Row :=
  ⟨⟨"311", "2025-04-11", "s63", 876, 876⟩,
   "Administration Committee", "行政管理委員會", .may, .ke,
   .legalAdviser, .legalAdviser, .unmarked, .unmarked, none, none⟩
theorem cap311_s63_reading : cap311_s63.mandate = some .authority := by decide +kernel

def cap318_s8_1 : Row :=
  ⟨⟨"318", "2025-07-11", "s8_1", 63, 63⟩,
   "Chief Executive", "行政長官", .shall, .xu,
   .member, .member, .unmarked, .unmarked, none, none⟩
theorem cap318_s8_1_reading : cap318_s8_1.mandate = some .duty := by decide +kernel

def cap318_s19_1 : Row :=
  ⟨⟨"318", "2025-07-11", "s19_1", 110, 110⟩,
   "Authority", "訓練局", .shall, .xu,
   .auditor, .auditor, .unmarked, .unmarked, none, none⟩
theorem cap318_s19_1_reading : cap318_s19_1.mandate = some .duty := by decide +kernel

def cap322_s6_1 : Row :=
  ⟨⟨"322", "2021-10-28", "s6_1", 60, 59⟩,
   "Chief Executive", "行政長官", .may, .ke,
   .person, .person, .unmarked, .unmarked, none, none⟩
theorem cap322_s6_1_reading : cap322_s6_1.mandate = some .authority := by decide +kernel

def cap349_s21D : Row :=
  ⟨⟨"349", "2023-09-01", "s21D", 811, 811⟩,
   "Authority", "監督", .may, .ke,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap349_s21D_reading : cap349_s21D.mandate = some .authority := by decide +kernel

def cap360_s33_1 : Row :=
  ⟨⟨"360", "2026-05-21", "s33_1", 501, 501⟩,
   "Board", "委員會", .shall, .xu,
   .auditor, .auditor, .unmarked, .unmarked, none, none⟩
theorem cap360_s33_1_reading : cap360_s33_1.mandate = some .duty := by decide +kernel

def cap362_s14_1 : Row :=
  ⟨⟨"362", "2026-08-24", "s14_1", 309, 309⟩,
   "Commissioner", "關長", .may, .ke,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap362_s14_1_reading : cap362_s14_1.mandate = some .authority := by decide +kernel

def cap365_s13_1 : Row :=
  ⟨⟨"365", "2021-05-14", "s13_1", 114, 114⟩,
   "Board", "管理局", .shall, .xu,
   .auditor, .auditor, .unmarked, .unmarked, none, none⟩
theorem cap365_s13_1_reading : cap365_s13_1.mandate = some .duty := by decide +kernel

def cap368_s14AA : Row :=
  ⟨⟨"368", "2025-09-15", "s14AA", 169, 169⟩,
   "Authority", "監督", .may, .ke,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap368_s14AA_reading : cap368_s14AA.mandate = some .authority := by decide +kernel

def cap371_s15F : Row :=
  ⟨⟨"371", "2026-08-03", "s15F", 466, 467⟩,
   "Secretary", "局長", .may, .ke,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap371_s15F_reading : cap371_s15F.mandate = some .authority := by decide +kernel

def cap374_s58_1 : Row :=
  ⟨⟨"374", "2026-08-03", "s58_1", 1822, 1823⟩,
   "Commissioner of Police", "警務處處長", .may, .ke,
   .person, .person, .unmarked, .unmarked, none, none⟩
theorem cap374_s58_1_reading : cap374_s58_1.mandate = some .authority := by decide +kernel

def cap397_s3_3 : Row :=
  ⟨⟨"397", "2022-10-01", "s3_3", 28, 28⟩,
   "Chief Executive", "行政長官", .shall, .xu,
   .person, .person, .unmarked, .unmarked, none, none⟩
theorem cap397_s3_3_reading : cap397_s3_3.mandate = some .duty := by decide +kernel

def cap400_s3_1 : Row :=
  ⟨⟨"400", "2024-08-18", "s3_1", 44, 44⟩,
   "Chief Executive", "行政長官", .shall, .xu,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap400_s3_1_reading : cap400_s3_1.mandate = some .duty := by decide +kernel

def cap408_s23 : Row :=
  ⟨⟨"408", "2020-09-30", "s23", 189, 189⟩,
   "Board", "管理局", .may, .ke,
   .legalPractitioner, .legalPractitioner, .unmarked, .unmarked, none, none⟩
theorem cap408_s23_reading : cap408_s23.mandate = some .authority := by decide +kernel

def cap409_s22 : Row :=
  ⟨⟨"409", "2020-09-30", "s22", 193, 193⟩,
   "Board", "管理局", .may, .ke,
   .legalPractitioner, .legalPractitioner, .unmarked, .unmarked, none, none⟩
theorem cap409_s22_reading : cap409_s22.mandate = some .authority := by decide +kernel

def cap41_s5E_1 : Row :=
  ⟨⟨"41", "2026-11-16", "s5E_1", 408, 407⟩,
   "Authority", "保監局", .must, .xu,
   .auditor, .auditor, .fsApproval, .fsApproval, none, none⟩
theorem cap41_s5E_1_reading : cap41_s5E_1.mandate = some .duty := by decide +kernel

def cap41_s41B_6 : Row :=
  ⟨⟨"41", "2026-11-16", "s41B_6", 1802, 1801⟩,
   "Authority", "保監局", .may, .ke,
   .person, .person, .unmarked, .unmarked, none, none⟩
theorem cap41_s41B_6_reading : cap41_s41B_6.mandate = some .authority := by decide +kernel

def cap41_s64ZZF_6 : Row :=
  ⟨⟨"41", "2026-11-16", "s64ZZF_6", 3034, 3034⟩,
   "Authority", "保監局", .may, .ke,
   .person, .person, .unmarked, .unmarked, none, none⟩
theorem cap41_s64ZZF_6_reading : cap41_s64ZZF_6.mandate = some .authority := by decide +kernel

def cap41_s95ZZE_6 : Row :=
  ⟨⟨"41", "2026-11-16", "s95ZZE_6", 4564, 4564⟩,
   "Authority", "保監局", .may, .ke,
   .person, .person, .unmarked, .unmarked, none, none⟩
theorem cap41_s95ZZE_6_reading : cap41_s95ZZE_6.mandate = some .authority := by decide +kernel

def cap415_s4_1 : Row :=
  ⟨⟨"415", "2025-05-23", "s4_1", 54, 54⟩,
   "Director", "處長", .shall, .xu,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap415_s4_1_reading : cap415_s4_1.mandate = some .duty := by decide +kernel

def cap424_s19 : Row :=
  ⟨⟨"424", "2026-08-01", "s19", 193, 193⟩,
   "Commissioner", "關長", .may, .ke,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap424_s19_reading : cap424_s19.mandate = some .authority := by decide +kernel

def cap444_s15_1 : Row :=
  ⟨⟨"444", "2021-06-24", "s15_1", 132, 132⟩,
   "Council", "校董會", .shall, .xu,
   .auditor, .auditor, .unmarked, .unmarked, none, none⟩
theorem cap444_s15_1_reading : cap444_s15_1.mandate = some .duty := by decide +kernel

def cap446_s29_4 : Row :=
  ⟨⟨"446", "2023-09-01", "s29_4", 301, 301⟩,
   "Chief Executive", "行政長官", .may, .ke,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap446_s29_4_reading : cap446_s29_4.mandate = some .authority := by decide +kernel

def cap47_s33_1 : Row :=
  ⟨⟨"47", "2022-03-31", "s33_1", 267, 267⟩,
   "Chief Executive", "行政長官", .may, .ke,
   .person, .person, .unmarked, .unmarked, none, none⟩
theorem cap47_s33_1_reading : cap47_s33_1.mandate = some .authority := by decide +kernel

def cap472_s6_1 : Row :=
  ⟨⟨"472", "2024-03-23", "s6_1", 93, 93⟩,
   "Council", "發展局", .shall, .xu,
   .person, .person, .unmarked, .unmarked, none, none⟩
theorem cap472_s6_1_reading : cap472_s6_1.mandate = some .duty := by decide +kernel

def cap473_s10_1 : Row :=
  ⟨⟨"473", "2024-08-18", "s10_1", 83, 84⟩,
   "Authority", "監督", .shall, .xu,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap473_s10_1_reading : cap473_s10_1.mandate = some .duty := by decide +kernel

def cap478_s5_3 : Row :=
  ⟨⟨"478", "2023-07-21", "s5_3", 108, 107⟩,
   "Authority", "監督", .may, .ke,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap478_s5_3_reading : cap478_s5_3.mandate = some .authority := by decide +kernel

def cap485_s6D_2 : Row :=
  ⟨⟨"485", "2026-10-05", "s6D_2", 247, 247⟩,
   "Authority", "管理局", .may, .ke,
   .person, .person, .unmarked, .unmarked, none, none⟩
theorem cap485_s6D_2_reading : cap485_s6D_2.mandate = some .authority := by decide +kernel

def cap486_s5_3 : Row :=
  ⟨⟨"486", "2022-10-01", "s5_3", 131, 131⟩,
   "Chief Executive", "行政長官", .shall, .xu,
   .person, .person, .unmarked, .unmarked, none, none⟩
theorem cap486_s5_3_reading : cap486_s5_3.mandate = some .duty := by decide +kernel

def cap493_s23 : Row :=
  ⟨⟨"493", "2021-09-01", "s23", 333, 334⟩,
   "Registrar", "處長", .may, .ke,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap493_s23_reading : cap493_s23.mandate = some .authority := by decide +kernel

def cap494_s22_1 : Row :=
  ⟨⟨"494", "2025-03-01", "s22_1", 288, 288⟩,
   "Chief Executive", "行政長官", .shall, .xu,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap494_s22_1_reading : cap494_s22_1.mandate = some .duty := by decide +kernel

def cap494_s63 : Row :=
  ⟨⟨"494", "2025-03-01", "s63", 730, 730⟩,
   "Authority", "監督", .may, .ke,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap494_s63_reading : cap494_s63.mandate = some .authority := by decide +kernel

def cap498_s11 : Row :=
  ⟨⟨"498", "2025-09-15", "s11", 57, 57⟩,
   "Commissioner", "運輸署署長", .may, .ke,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap498_s11_reading : cap498_s11.mandate = some .authority := by decide +kernel

def cap504_s3_1 : Row :=
  ⟨⟨"504", "2026-05-21", "s3_1", 32, 32⟩,
   "Chief Executive", "行政長官", .may, .ke,
   .person, .person, .unmarked, .unmarked, none, none⟩
theorem cap504_s3_1_reading : cap504_s3_1.mandate = some .authority := by decide +kernel

def cap505_s28 : Row :=
  ⟨⟨"505", "2024-07-05", "s28", 415, 415⟩,
   "Board", "註冊局", .may, .ke,
   .legalPractitioner, .legalPractitioner, .unmarked, .unmarked, none, none⟩
theorem cap505_s28_reading : cap505_s28.mandate = some .authority := by decide +kernel

def cap506_s18 : Row :=
  ⟨⟨"506", "2023-03-16", "s18", 224, 224⟩,
   "Director", "處長", .may, .ke,
   .person, .person, .unmarked, .unmarked, none, none⟩
theorem cap506_s18_reading : cap506_s18.mandate = some .authority := by decide +kernel

def cap51_s11_1 : Row :=
  ⟨⟨"51", "2022-07-01", "s11_1", 261, 247⟩,
   "Authority", "監督", .may, .ke,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap51_s11_1_reading : cap51_s11_1.mandate = some .authority := by decide +kernel

def cap511_s11_1 : Row :=
  ⟨⟨"511", "2025-08-24", "s11_1", 169, 170⟩,
   "Authority", "監管局", .may, .ke,
   .person, .person, .unmarked, .unmarked, none, none⟩
theorem cap511_s11_1_reading : cap511_s11_1.mandate = some .authority := by decide +kernel

def cap516_s22 : Row :=
  ⟨⟨"516", "2021-04-01", "s22", 188, 188⟩,
   "Board", "管理局", .may, .ke,
   .legalPractitioner, .legalPractitioner, .unmarked, .unmarked, none, none⟩
theorem cap516_s22_reading : cap516_s22.mandate = some .authority := by decide +kernel

def cap518_s7_1 : Row :=
  ⟨⟨"518", "2021-10-28", "s7_1", 34, 34⟩,
   "Chief Executive", "行政長官", .shall, .xu,
   .person, .person, .unmarked, .unmarked, none, none⟩
theorem cap518_s7_1_reading : cap518_s7_1.mandate = some .duty := by decide +kernel

def cap542_s77_1 : Row :=
  ⟨⟨"542", "2026-08-24", "s77_1", 1128, 1129⟩,
   "Chief Justice", "終審法院首席法官", .may, .ke,
   .person, .person, .unmarked, .unmarked, none, none⟩
theorem cap542_s77_1_reading : cap542_s77_1.mandate = some .authority := by decide +kernel

def cap548_s39 : Row :=
  ⟨⟨"548", "2025-08-24", "s39", 588, 588⟩,
   "Director", "處長", .shall, .xu,
   .person, .person, .unmarked, .unmarked, none, none⟩
theorem cap548_s39_reading : cap548_s39.mandate = some .duty := by decide +kernel

def cap556_s26_1 : Row :=
  ⟨⟨"556", "2023-12-22", "s26_1", 288, 287⟩,
   "Secretary", "局長", .may, .ke,
   .person, .person, .unmarked, .unmarked, none, none⟩
theorem cap556_s26_1_reading : cap556_s26_1.mandate = some .authority := by decide +kernel

def cap561_s6_5 : Row :=
  ⟨⟨"561", "2026-05-21", "s6_5", 149, 149⟩,
   "Secretary for Health", "醫務衞生局局長", .shall, .xu,
   .secretary, .secretary, .unmarked, .unmarked, none, none⟩
theorem cap561_s6_5_reading : cap561_s6_5.mandate = some .duty := by decide +kernel

def cap563_s17_1 : Row :=
  ⟨⟨"563", "2023-09-01", "s17_1", 148, 150⟩,
   "Authority", "市建局", .shall, .xu,
   .auditor, .auditor, .unmarked, .unmarked, none, none⟩
theorem cap563_s17_1_reading : cap563_s17_1.mandate = some .duty := by decide +kernel

def cap563_s27_5 : Row :=
  ⟨⟨"563", "2023-09-01", "s27_5", 270, 272⟩,
   "Chief Executive", "行政長官", .may, .ke,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap563_s27_5_reading : cap563_s27_5.mandate = some .authority := by decide +kernel

def cap565_s23_5 : Row :=
  ⟨⟨"565", "2022-12-01", "s23_5", 175, 176⟩,
   "Board", "董事局", .shall, .xu,
   .auditor, .auditor, .unmarked, .unmarked, none, none⟩
theorem cap565_s23_5_reading : cap565_s23_5.mandate = some .duty := by decide +kernel

def cap571_s16_1 : Row :=
  ⟨⟨"571", "2026-11-16", "s16_1", 145, 145⟩,
   "Commission", "證監會", .shall, .xu,
   .auditor, .auditor, .fsApproval, .fsApproval, none, none⟩
theorem cap571_s16_1_reading : cap571_s16_1.mandate = some .duty := by decide +kernel

def cap571_s240_5 : Row :=
  ⟨⟨"571", "2026-11-16", "s240_5", 5330, 5335⟩,
   "Commission", "證監會", .shall, .xu,
   .auditor, .auditor, .unmarked, .unmarked, none, none⟩
theorem cap571_s240_5_reading : cap571_s240_5.mandate = some .duty := by decide +kernel

def cap576_s53_1 : Row :=
  ⟨⟨"576", "2024-03-23", "s53_1", 578, 579⟩,
   "Chief Justice", "終審法院首席法官", .may, .ke,
   .person, .person, .unmarked, .unmarked, none, none⟩
theorem cap576_s53_1_reading : cap576_s53_1.mandate = some .authority := by decide +kernel

def cap581_s19_1 : Row :=
  ⟨⟨"581", "2026-09-24", "s19_1", 231, 231⟩,
   "Board", "存保委員會", .shall, .xu,
   .auditor, .auditor, .priorFSApproval, .priorFSApproval, none, none⟩
theorem cap581_s19_1_reading : cap581_s19_1.mandate = some .duty := by decide +kernel

def cap581_s40_4 : Row :=
  ⟨⟨"581", "2026-09-24", "s40_4", 513, 513⟩,
   "Chief Executive", "行政長官", .shall, .xu,
   .judge, .judge, .chiefJusticeRecommendation, .chiefJusticeRecommendation, none, none⟩
theorem cap581_s40_4_reading : cap581_s40_4.mandate = some .duty := by decide +kernel

def cap583_s16_1 : Row :=
  ⟨⟨"583", "2021-07-08", "s16_1", 260, 260⟩,
   "Council", "議會", .may, .ke,
   .person, .person, .secretaryApproval, .secretaryApproval, none, none⟩
theorem cap583_s16_1_reading : cap583_s16_1.mandate = some .authority := by decide +kernel

def cap583_s33 : Row :=
  ⟨⟨"583", "2021-07-08", "s33", 464, 469⟩,
   "Council", "議會", .may, .ke,
   .person, .person, .secretaryApproval, .secretaryApproval, none, none⟩
theorem cap583_s33_reading : cap583_s33.mandate = some .authority := by decide +kernel

def cap583_s36_1 : Row :=
  ⟨⟨"583", "2021-07-08", "s36_1", 473, 478⟩,
   "Council", "議會", .shall, .xu,
   .person, .person, .secretaryApproval, .secretaryApproval, none, none⟩
theorem cap583_s36_1_reading : cap583_s36_1.mandate = some .duty := by decide +kernel

def cap583_s56_1 : Row :=
  ⟨⟨"583", "2021-07-08", "s56_1", 856, 861⟩,
   "Secretary", "局長", .may, .ke,
   .legalPractitioner, .legalPractitioner, .unmarked, .unmarked, none, none⟩
theorem cap583_s56_1_reading : cap583_s56_1.mandate = some .authority := by decide +kernel

def cap583_s82_1 : Row :=
  ⟨⟨"583", "2021-07-08", "s82_1", 1107, 1112⟩,
   "Council", "議會", .must, .xu,
   .auditor, .auditor, .unmarked, .unmarked, none, none⟩
theorem cap583_s82_1_reading : cap583_s82_1.mandate = some .duty := by decide +kernel

def cap584_s9_3 : Row :=
  ⟨⟨"584", "2025-05-23", "s9_3", 1529, 1529⟩,
   "Monetary Authority", "金融管理專員", .may, .ke,
   .person, .person, .unmarked, .unmarked, none, none⟩
theorem cap584_s9_3_reading : cap584_s9_3.mandate = some .authority := by decide +kernel

def cap587_s26_1 : Row :=
  ⟨⟨"587", "2018-07-30", "s26_1", 228, 228⟩,
   "Council", "議會", .shall, .xu,
   .auditor, .auditor, .unmarked, .unmarked, none, none⟩
theorem cap587_s26_1_reading : cap587_s26_1.mandate = some .duty := by decide +kernel

def cap587_s82_1 : Row :=
  ⟨⟨"587", "2018-07-30", "s82_1", 506, 509⟩,
   "Council", "議會", .shall, .xu,
   .auditor, .auditor, .unmarked, .unmarked, none, none⟩
theorem cap587_s82_1_reading : cap587_s82_1.mandate = some .duty := by decide +kernel

def cap589_s6_1 : Row :=
  ⟨⟨"589", "2020-12-10", "s6_1", 170, 170⟩,
   "Chief Executive", "行政長官", .shall, .xu,
   .judge, .judge, .chiefJusticeRecommendation, .chiefJusticeRecommendation, none, none⟩
theorem cap589_s6_1_reading : cap589_s6_1.mandate = some .duty := by decide +kernel

def cap589_s39_2 : Row :=
  ⟨⟨"589", "2020-12-10", "s39_2", 488, 488⟩,
   "Chief Executive", "行政長官", .shall, .xu,
   .judge, .judge, .chiefJusticeRecommendation, .chiefJusticeRecommendation, none, none⟩
theorem cap589_s39_2_reading : cap589_s39_2.mandate = some .duty := by decide +kernel

def cap594_s9 : Row :=
  ⟨⟨"594", "2025-09-15", "s9", 122, 120⟩,
   "Commissioner", "運輸署署長", .may, .ke,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap594_s9_reading : cap594_s9.mandate = some .authority := by decide +kernel

def cap594_s17A : Row :=
  ⟨⟨"594", "2025-09-15", "s17A", 202, 200⟩,
   "Commissioner", "運輸署署長", .may, .ke,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap594_s17A_reading : cap594_s17A.mandate = some .authority := by decide +kernel

def cap595_s38 : Row :=
  ⟨⟨"595", "2023-11-16", "s38", 240, 240⟩,
   "Director", "署長", .may, .ke,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap595_s38_reading : cap595_s38.mandate = some .authority := by decide +kernel

def cap601_s7 : Row :=
  ⟨⟨"601", "2022-10-01", "s7", 112, 112⟩,
   "Authority", "管理局", .may, .ke,
   .person, .person, .priorCEApproval, .priorCEApproval, none, none⟩
theorem cap601_s7_reading : cap601_s7.mandate = some .authority := by decide +kernel

def cap615_s46 : Row :=
  ⟨⟨"615", "2026-09-24", "s46", 793, 794⟩,
   "Commissioner", "關長", .may, .ke,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap615_s46_reading : cap615_s46.mandate = some .authority := by decide +kernel

def cap615_s53ZE : Row :=
  ⟨⟨"615", "2026-09-24", "s53ZE", 1154, 1155⟩,
   "Registrar", "處長", .may, .ke,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap615_s53ZE_reading : cap615_s53ZE.mandate = some .authority := by decide +kernel

def cap618_s124 : Row :=
  ⟨⟨"618", "2024-03-14", "s124", 1291, 1294⟩,
   "Director", "署長", .may, .ke,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap618_s124_reading : cap618_s124.mandate = some .authority := by decide +kernel

def cap622_s21_1 : Row :=
  ⟨⟨"622", "2026-11-16", "s21_1", 298, 305⟩,
   "Chief Executive", "行政長官", .may, .ke,
   .person, .person, .unmarked, .unmarked, none, none⟩
theorem cap622_s21_1_reading : cap622_s21_1.mandate = some .authority := by decide +kernel

def cap625_s48_1 : Row :=
  ⟨⟨"625", "2026-08-24", "s48_1", 872, 872⟩,
   "Secretary", "局長", .may, .ke,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap625_s48_1_reading : cap625_s48_1.mandate = some .authority := by decide +kernel

def cap625_s49_3 : Row :=
  ⟨⟨"625", "2026-08-24", "s49_3", 889, 889⟩,
   "Commissioner", "專員", .may, .ke,
   .person, .person, .unmarked, .unmarked, none, none⟩
theorem cap625_s49_3_reading : cap625_s49_3.mandate = some .authority := by decide +kernel

def cap629_s29_1 : Row :=
  ⟨⟨"629", "2026-07-31", "s29_1", 310, 310⟩,
   "Commissioner", "關長", .may, .ke,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap629_s29_1_reading : cap629_s29_1.mandate = some .authority := by decide +kernel

def cap630_s83_6 : Row :=
  ⟨⟨"630", "2025-05-30", "s83_6", 1180, 1180⟩,
   "Secretary", "局長", .may, .ke,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap630_s83_6_reading : cap630_s83_6.mandate = some .authority := by decide +kernel

def cap630_s83_7 : Row :=
  ⟨⟨"630", "2025-05-30", "s83_7", 1181, 1181⟩,
   "Secretary", "局長", .may, .ke,
   .legalAdviser, .legalAdviser, .unmarked, .unmarked, none, none⟩
theorem cap630_s83_7_reading : cap630_s83_7.mandate = some .authority := by decide +kernel

def cap630_s93_3 : Row :=
  ⟨⟨"630", "2025-05-30", "s93_3", 1299, 1299⟩,
   "Director", "署長", .may, .ke,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap630_s93_3_reading : cap630_s93_3.mandate = some .authority := by decide +kernel

def cap635_s9_1 : Row :=
  ⟨⟨"635", "2022-07-01", "s9_1", 88, 87⟩,
   "Director", "署長", .may, .ke,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap635_s9_1_reading : cap635_s9_1.mandate = some .authority := by decide +kernel

def cap653_s50_1 : Row :=
  ⟨⟨"653", "2026-09-10", "s50_1", 651, 651⟩,
   "Commissioner", "專員", .may, .ke,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap653_s50_1_reading : cap653_s50_1.mandate = some .authority := by decide +kernel

def cap658_s74_1 : Row :=
  ⟨⟨"658", "2026-03-01", "s74_1", 874, 874⟩,
   "Secretary", "局長", .may, .ke,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap658_s74_1_reading : cap658_s74_1.mandate = some .authority := by decide +kernel

def cap66_s5A_1 : Row :=
  ⟨⟨"66", "2019-09-19", "s5A_1", 44, 44⟩,
   "Financial Secretary", "財政司司長", .shall, .xu,
   .person, .person, .unmarked, .unmarked, none, none⟩
theorem cap66_s5A_1_reading : cap66_s5A_1.mandate = some .duty := by decide +kernel

def cap8_s26_2 : Row :=
  ⟨⟨"8", "2026-05-14", "s26_2", 207, 210⟩,
   "Commissioner of Police", "警務處處長", .may, .ke,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap8_s26_2_reading : cap8_s26_2.mandate = some .authority := by decide +kernel

def cap92_s5_1 : Row :=
  ⟨⟨"92", "2015-02-06", "s5_1", 53, 53⟩,
   "Chief Executive", "行政長官", .shall, .xu,
   .publicOfficer, .publicOfficer, .unmarked, .unmarked, none, none⟩
theorem cap92_s5_1_reading : cap92_s5_1.mandate = some .duty := by decide +kernel

def rows : List Row := [
  cap1075_s8_5, cap1075_s15_1, cap1114_s24_1, cap1115_s25_1, cap1116_s18_1,
  cap1126_s20_4, cap1126_s26_1, cap113_s10_3, cap1132_s4_4, cap1132_s14_4,
  cap1132_s14_5, cap1132_s20_1, cap1135_s4_3, cap1141_s6_3, cap1141_s19_1,
  cap1145_s6_4, cap1145_s15_1, cap122_s10_1, cap123_s5_2A, cap123_s11_3A,
  cap131_s17A_4, cap138_s15_2, cap161_s20X_3, cap163_s4_1, cap200_s159AAL_7,
  cap208_s5_2A, cap208_s5_8, cap261_s3_5_a, cap277_s6_6, cap28_s10M_12,
  cap282_s16E_6, cap283_s6A_1, cap285_s32_4, cap291_s16_5A, cap311_s63,
  cap318_s8_1, cap318_s19_1, cap322_s6_1, cap349_s21D, cap360_s33_1,
  cap362_s14_1, cap365_s13_1, cap368_s14AA, cap371_s15F, cap374_s58_1,
  cap397_s3_3, cap400_s3_1, cap408_s23, cap409_s22, cap41_s5E_1,
  cap41_s41B_6, cap41_s64ZZF_6, cap41_s95ZZE_6, cap415_s4_1, cap424_s19,
  cap444_s15_1, cap446_s29_4, cap47_s33_1, cap472_s6_1, cap473_s10_1,
  cap478_s5_3, cap485_s6D_2, cap486_s5_3, cap493_s23, cap494_s22_1,
  cap494_s63, cap498_s11, cap504_s3_1, cap505_s28, cap506_s18,
  cap51_s11_1, cap511_s11_1, cap516_s22, cap518_s7_1, cap542_s77_1,
  cap548_s39, cap556_s26_1, cap561_s6_5, cap563_s17_1, cap563_s27_5,
  cap565_s23_5, cap571_s16_1, cap571_s240_5, cap576_s53_1, cap581_s19_1,
  cap581_s40_4, cap583_s16_1, cap583_s33, cap583_s36_1, cap583_s56_1,
  cap583_s82_1, cap584_s9_3, cap587_s26_1, cap587_s82_1, cap589_s6_1,
  cap589_s39_2, cap594_s9, cap594_s17A, cap595_s38, cap601_s7,
  cap615_s46, cap615_s53ZE, cap618_s124, cap622_s21_1, cap625_s48_1,
  cap625_s49_3, cap629_s29_1, cap630_s83_6, cap630_s83_7, cap630_s93_3,
  cap635_s9_1, cap653_s50_1, cap658_s74_1, cap66_s5A_1, cap8_s26_2,
  cap92_s5_1]

theorem row_count : rows.length = 116 := by decide +kernel
theorem all_paired : rows.all (fun row => row.mandate.isSome) = true := by decide +kernel

-- Hypothetical review inputs. No facts about any individual or proposed action.
private def assumeReviewed (p : Proposal) (gates : List Requirement)
    (answers : List Response := []) : Review where
  proposal := some p
  applicableVersionAndScope := some true
  grantAsRead := some true
  holderActingUnderThisGrant := some true
  personAppointedUnderThisGrant := some true
  contraryIntentionForThisPower := some false
  otherConditionsMet := some true
  requirements := some gates
  responses := answers

-- Exchange Fund Ordinance. The duty to appoint is distinct from the further power.
private def ma : Proposal := ⟨cap66_s5A_1.loc, .remove, "example-MA", none⟩

theorem ma_conditional :
    cap66_s5A_1.mandate = some .duty ∧
    evaluate cap66_s5A_1 ma (assumeReviewed ma []) = .power .remove ∧
    evaluate cap66_s5A_1 ma { assumeReviewed ma [] with requirements := none } = .unknown ∧
    evaluate cap66_s5A_1 ma { assumeReviewed ma [] with
      contraryIntentionForThisPower := some true } = .outside := by decide +kernel

-- City University of Hong Kong Ordinance. Original recommendation is not carried over.
private def city : Proposal := ⟨cap1132_s4_4.loc, .suspend, "example-city", none⟩
private def council : Requirement := ⟨.recommendation, "Council", false⟩
private def cityResponse (p : Option Proposal) (b : Bool) : Response := ⟨p, council, b⟩

theorem council_review :
    cap1132_s4_4.mandate = some .authority ∧
    evaluate cap1132_s4_4 city (assumeReviewed city []) = .unknown ∧
    evaluate cap1132_s4_4 city (assumeReviewed city [council]
      [cityResponse none true]) = .unknown ∧
    evaluate cap1132_s4_4 city (assumeReviewed city [council]
      [cityResponse (some city) false]) = .conditionFailed ∧
    evaluate cap1132_s4_4 city (assumeReviewed city [council]
      [cityResponse (some city) true]) = .power .suspend := by decide +kernel

-- Deposit Protection Scheme Ordinance. The visible prior-approval cue matters.
private def audit : Proposal := ⟨cap581_s19_1.loc, .reappoint, "example-audit", none⟩
private def priorFS : Requirement := ⟨.approval, "Financial Secretary", true⟩

theorem prior_approval :
    evaluate cap581_s19_1 audit (assumeReviewed audit [priorFS]
      [⟨some audit, { priorFS with prior := false }, true⟩]) = .unknown ∧
    evaluate cap581_s19_1 audit (assumeReviewed audit [priorFS]
      [⟨some audit, priorFS, true⟩]) = .power .reappoint := by decide +kernel

-- Hong Kong Examinations and Assessment Authority Ordinance. One role at a time.
private def term (years : Option Nat) : Proposal :=
  ⟨cap261_s3_5_a.loc, .specifyTerm, "example-HKEAA", years⟩

private def testTerm (years : Option Nat) : Outcome :=
  evaluate cap261_s3_5_a (term years) (assumeReviewed (term years) [])

theorem three_year_ceiling :
    testTerm none = .unknown ∧ testTerm (some 0) = .unknown ∧
    testTerm (some 3) = .power .specifyTerm ∧
    testTerm (some 4) = .conditionFailed := by decide +kernel

end HKLaw.Appointments.Snapshot
