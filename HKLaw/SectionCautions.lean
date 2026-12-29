import HKLaw.Qualifications

/-!
# Section caution-note screening rows · 條文附註提示篩查紀錄

Embeds all 246 edition-level rows from `results/section-cautions.tsv` for the
7 December 2026 HKeL release (`a06088fd2679d2bf48262ac6`). Each row records an
editorial note screening cue and the SHA-256 digest of the scanned note texts.
A cue is a review prompt, not a legal conclusion; see `docs/QUALIFICATIONS.md`
and `HKLaw.Qualifications`.
-/

namespace HKLaw.SectionCautions

inductive LanguageSide where
  | en
  | zhHant
  deriving Repr, DecidableEq, BEq

def languageLabel : LanguageSide → String
  | .en => "en"
  | .zhHant => "zh-Hant"

inductive CueKind where
  | transition
  | «partial»
  | commencement
  | scope
  | cessation
  deriving Repr, DecidableEq, BEq

def cueLabel : CueKind → String
  | .transition => "transition"
  | .«partial» => "partial"
  | .commencement => "commencement"
  | .scope => "scope"
  | .cessation => "cessation"

def cuesLabel (cs : List CueKind) : String :=
  String.intercalate "+" (cs.map cueLabel)

structure CautionRow where
  chapter : String
  language : LanguageSide
  edition : Nat
  position : Nat
  sectionKey : String
  cues : List CueKind
  notesSha256 : String
  deriving Repr, DecidableEq, BEq

def rows : List CautionRow := [
  ⟨"102A", .en, 87, 282, "s46", [.transition], "85f11729f8631d5ae859b05af24d190f1ee6f6be641ba1255247433c11ba7b9a"⟩,
  ⟨"102A", .zhHant, 88, 282, "s46", [.transition], "c87feeb921f741c9a3d974f0776fc887f2e75792afb500a6a872ce9d7203fa8a"⟩,
  ⟨"104", .en, 113, 155, "s22", [.transition], "1cf7bd226e87e772cedb5b374e12515228452490f37cd2a2ba2321852b85eb54"⟩,
  ⟨"104", .en, 113, 202, "s28", [.transition], "7b2fdb324f99e1589ff99370c39c3bb029af81671a37009fcaef009713cb35ea"⟩,
  ⟨"104", .en, 113, 269, "s41", [.transition], "7b2fdb324f99e1589ff99370c39c3bb029af81671a37009fcaef009713cb35ea"⟩,
  ⟨"104", .zhHant, 114, 155, "s22", [.transition], "154987dcfb0ca23e6e00253579bebe33820addb0c061779fbb17ed5fb93f8d7a"⟩,
  ⟨"104", .zhHant, 114, 202, "s28", [.transition], "fe401a59edebf5f382eb8015e9304b9f286607900c8920c7daff74ccf8d1df07"⟩,
  ⟨"104", .zhHant, 114, 269, "s41", [.transition], "fe401a59edebf5f382eb8015e9304b9f286607900c8920c7daff74ccf8d1df07"⟩,
  ⟨"1053", .en, 157, 43, "s12", [.transition], "72424967b3509b58958a1e5647283a76b8e40f357294b25352cccef4a1c086e9"⟩,
  ⟨"1053", .zhHant, 158, 44, "s12", [.transition], "8d16e64c462b6f05a0370c4add029dab9edab6f681d56f996c7270e8e49bb97f"⟩,
  ⟨"109", .en, 321, 855, "s68J", [.«partial»], "44914d17dd7a9ebb13e859ba09882e329d5698dc9bc1d1f8690cbafb6af13c37"⟩,
  ⟨"109", .zhHant, 322, 856, "s68J", [.«partial»], "3e48cb6a50778191f43518d4bcdb5173505d3058cbb8bd2acd45bb5b3fc40d94"⟩,
  ⟨"1109", .en, 397, 49, "s5", [.transition], "247896fff1973c820da0db75bc919c01cb08c1a494aad4993a45fb824fd1b6e0"⟩,
  ⟨"1109", .zhHant, 398, 49, "s5", [.transition], "9eff462397e2629d0f039b41d34ed5335522487dc806293d5e1f5957e42e63a1"⟩,
  ⟨"1141", .en, 755, 104, "s12", [.transition], "02bf9ed926ac437ff96aeb23dc136f185f2ffbb6a97eefb9d77ebac504b2c3af"⟩,
  ⟨"1141", .zhHant, 756, 104, "s12", [.transition], "e551cb92f4ab9687a4c2c04cd02e6a21f94c85d7cf11886f0983cef4bf7477a6"⟩,
  ⟨"137", .en, 1193, 87, "s12", [.transition], "0c9fd9dd3dbd93bd52a08b24e608a0bc824642647a3a3824f01b029f4fae6b0f"⟩,
  ⟨"137", .zhHant, 1194, 87, "s12", [.transition], "e930ffaee2f7e17f17fac9fbdfc27d8a8cb21e80a9d63150e1753101dfbb8efa"⟩,
  ⟨"151", .en, 1299, 194, "s26A", [.cessation], "7dd00828ba4d7c6839c072bc8fbafa40c858e4908fbb3adbbf76503afa979322"⟩,
  ⟨"151", .en, 1299, 202, "s26B", [.cessation], "7dd00828ba4d7c6839c072bc8fbafa40c858e4908fbb3adbbf76503afa979322"⟩,
  ⟨"151", .en, 1299, 212, "s26C", [.cessation], "3d1807f15492386ae5f5b1f853db7594fdabe40bd1853d7e9b9a208bf4121f40"⟩,
  ⟨"151", .zhHant, 1300, 194, "s26A", [.cessation], "eba99ab34e0c0f8a42132f4d851f27b89ae2edb838e32ccefa596d79ca08bd0d"⟩,
  ⟨"151", .zhHant, 1300, 202, "s26B", [.cessation], "eba99ab34e0c0f8a42132f4d851f27b89ae2edb838e32ccefa596d79ca08bd0d"⟩,
  ⟨"151", .zhHant, 1300, 212, "s26C", [.cessation], "c516e558f2560bc372e8312b99c7ca1c348c93d76fd2cc2826916ae4e92c4b5a"⟩,
  ⟨"156", .en, 1357, 5, "s2", [.«partial»], "ebbb2a584c113317f3d5fe0d31eae2a63d77d9ae022a846a2878623e7c98bd40"⟩,
  ⟨"156", .en, 1357, 171, "s4AA", [.«partial»], "f5269908f6d8c4c38e9fdf004c62727dcaaba392daf4b29e9dde289f9e21f728"⟩,
  ⟨"156", .en, 1357, 176, "s4AAB", [.«partial»], "f5269908f6d8c4c38e9fdf004c62727dcaaba392daf4b29e9dde289f9e21f728"⟩,
  ⟨"156", .en, 1357, 183, "s4AAC", [.«partial»], "f5269908f6d8c4c38e9fdf004c62727dcaaba392daf4b29e9dde289f9e21f728"⟩,
  ⟨"156", .en, 1357, 190, "s4AAD", [.«partial»], "f5269908f6d8c4c38e9fdf004c62727dcaaba392daf4b29e9dde289f9e21f728"⟩,
  ⟨"156", .en, 1357, 236, "s5AC", [.«partial»], "f5269908f6d8c4c38e9fdf004c62727dcaaba392daf4b29e9dde289f9e21f728"⟩,
  ⟨"156", .en, 1357, 251, "s5AD", [.«partial»], "f5269908f6d8c4c38e9fdf004c62727dcaaba392daf4b29e9dde289f9e21f728"⟩,
  ⟨"156", .en, 1357, 256, "s5AE", [.«partial»], "f5269908f6d8c4c38e9fdf004c62727dcaaba392daf4b29e9dde289f9e21f728"⟩,
  ⟨"156", .en, 1357, 365, "s5S", [.«partial»], "f5269908f6d8c4c38e9fdf004c62727dcaaba392daf4b29e9dde289f9e21f728"⟩,
  ⟨"156", .en, 1357, 592, "s9F", [.«partial»], "f5269908f6d8c4c38e9fdf004c62727dcaaba392daf4b29e9dde289f9e21f728"⟩,
  ⟨"156", .en, 1357, 618, "s9I", [.«partial»], "f5269908f6d8c4c38e9fdf004c62727dcaaba392daf4b29e9dde289f9e21f728"⟩,
  ⟨"156", .en, 1357, 657, "s9L", [.«partial»], "f5269908f6d8c4c38e9fdf004c62727dcaaba392daf4b29e9dde289f9e21f728"⟩,
  ⟨"156", .en, 1357, 836, "s15A", [.«partial»], "b7511de90198465155bbebc8b34a883668afc45fd93840fd5fe9c3d9dbb4ee85"⟩,
  ⟨"156", .en, 1357, 1013, "s19", [.«partial»], "237afbd990edabbc44725e3dfd864fae0a4d9a9b2d3816978eb8c7a6513a0b2b"⟩,
  ⟨"156", .en, 1357, 1029, "s22", [.«partial»], "aaddd359ff8df12e2f647ac25c0bd8925eaf552cd3b9798e901963c2e074b19c"⟩,
  ⟨"156", .en, 1357, 1038, "s23", [.«partial»], "237afbd990edabbc44725e3dfd864fae0a4d9a9b2d3816978eb8c7a6513a0b2b"⟩,
  ⟨"156", .en, 1357, 1119, "s27A", [.«partial»], "432ee86e5f0b275837ffe45457c43485f57f7517a252ad31d402843d3973ab0b"⟩,
  ⟨"156", .en, 1357, 1156, "s27D", [.«partial»], "be716076ea6b36cffe041d4527f380af98b6193db33cf2aa9621947c4ba8fb14"⟩,
  ⟨"156", .zhHant, 1358, 5, "s2", [.«partial»], "7c2478c305049980739aceaa2115a7297350bf24d964a47c9d7439aaa82a62f0"⟩,
  ⟨"156", .zhHant, 1358, 172, "s4AA", [.«partial»], "efc1af30c5ab8a599fccd24da62371c1978286f983efbf0449aae6f261657527"⟩,
  ⟨"156", .zhHant, 1358, 177, "s4AAB", [.«partial»], "efc1af30c5ab8a599fccd24da62371c1978286f983efbf0449aae6f261657527"⟩,
  ⟨"156", .zhHant, 1358, 184, "s4AAC", [.«partial»], "efc1af30c5ab8a599fccd24da62371c1978286f983efbf0449aae6f261657527"⟩,
  ⟨"156", .zhHant, 1358, 191, "s4AAD", [.«partial»], "efc1af30c5ab8a599fccd24da62371c1978286f983efbf0449aae6f261657527"⟩,
  ⟨"156", .zhHant, 1358, 237, "s5AC", [.«partial»], "efc1af30c5ab8a599fccd24da62371c1978286f983efbf0449aae6f261657527"⟩,
  ⟨"156", .zhHant, 1358, 252, "s5AD", [.«partial»], "efc1af30c5ab8a599fccd24da62371c1978286f983efbf0449aae6f261657527"⟩,
  ⟨"156", .zhHant, 1358, 257, "s5AE", [.«partial»], "efc1af30c5ab8a599fccd24da62371c1978286f983efbf0449aae6f261657527"⟩,
  ⟨"156", .zhHant, 1358, 366, "s5S", [.«partial»], "efc1af30c5ab8a599fccd24da62371c1978286f983efbf0449aae6f261657527"⟩,
  ⟨"156", .zhHant, 1358, 593, "s9F", [.«partial»], "efc1af30c5ab8a599fccd24da62371c1978286f983efbf0449aae6f261657527"⟩,
  ⟨"156", .zhHant, 1358, 619, "s9I", [.«partial»], "efc1af30c5ab8a599fccd24da62371c1978286f983efbf0449aae6f261657527"⟩,
  ⟨"156", .zhHant, 1358, 658, "s9L", [.«partial»], "efc1af30c5ab8a599fccd24da62371c1978286f983efbf0449aae6f261657527"⟩,
  ⟨"156", .zhHant, 1358, 837, "s15A", [.«partial»], "f97481645a0d83456156f1b94a463a60c152b0eda86b1779d180d0d7b226b913"⟩,
  ⟨"156", .zhHant, 1358, 1014, "s19", [.«partial»], "7c2478c305049980739aceaa2115a7297350bf24d964a47c9d7439aaa82a62f0"⟩,
  ⟨"156", .zhHant, 1358, 1030, "s22", [.«partial»], "de59a0e10fb255883a0fb8ee6771b708ffb817ab087e328efe9ccffb0b8ddd81"⟩,
  ⟨"156", .zhHant, 1358, 1039, "s23", [.«partial»], "7c2478c305049980739aceaa2115a7297350bf24d964a47c9d7439aaa82a62f0"⟩,
  ⟨"156", .zhHant, 1358, 1120, "s27A", [.«partial»], "6e866d4200eb155b958277b526b4a1a2a6b19dbe855c94a23c5fccfbb3e36044"⟩,
  ⟨"156", .zhHant, 1358, 1157, "s27D", [.«partial»], "daf6ddbed2c6fd9674418c12158f20e0efde05960e377f02b6e1524c66745ed3"⟩,
  ⟨"159", .en, 1377, 535, "s27", [.transition], "5ec729c00b447d2848ff8f2232ac99ad1e65229452a8bb22605a151a6fad6334"⟩,
  ⟨"159", .en, 1377, 622, "s31A", [.transition], "ede1f76889133e693a1b83a85080bf965dfaf17d378097ea421112cad1e98863"⟩,
  ⟨"159", .en, 1377, 659, "s34", [.transition], "7ae08ca26c2017c415afc58047a183b2f206b2609354a5b316c39b4fbcf752c9"⟩,
  ⟨"159", .en, 1377, 1431, "s73D", [.transition], "0126c8b668b2787e24c5891e446001d246e9832ef3d39d6a528ed05011ef05cc"⟩,
  ⟨"159", .en, 1377, 1448, "s73E", [.transition], "6e4eb2297704907119904f0b71f40d2a1d3e1857e11e2960ad26fd33e8d9ed9a"⟩,
  ⟨"159", .en, 1377, 1468, "s73F", [.transition], "6e4eb2297704907119904f0b71f40d2a1d3e1857e11e2960ad26fd33e8d9ed9a"⟩,
  ⟨"159", .zhHant, 1378, 534, "s27", [.transition], "dc4b98ce534bea1de57db06612ab283bab94ba5101e5e7930304112b4c6c2f5e"⟩,
  ⟨"159", .zhHant, 1378, 621, "s31A", [.transition], "70ea0e0b90c7849fdb6786413de832f78ffae57affbb9247fc2532f4f16784b9"⟩,
  ⟨"159", .zhHant, 1378, 658, "s34", [.transition], "aa201e0a4e7a92336e1e6a65e3f85cab6d821b1ad90cc348ed2bba38483e88f7"⟩,
  ⟨"159", .zhHant, 1378, 1430, "s73D", [.transition], "54550b926bd28a0212dabfb1a15b4326c208143cbcf7bb8ca51ced7902b5ff91"⟩,
  ⟨"159", .zhHant, 1378, 1447, "s73E", [.transition], "9084ae655959556ca943883b351f5ce80ad69b288271e14788d6f4bb9e02b908"⟩,
  ⟨"159", .zhHant, 1378, 1467, "s73F", [.transition], "9084ae655959556ca943883b351f5ce80ad69b288271e14788d6f4bb9e02b908"⟩,
  ⟨"159R", .en, 1439, 111, "s9A", [.transition], "987e24575c92d548ae90d9e56464f6197f8bcd18016adc11d17e05418ed4b73f"⟩,
  ⟨"159R", .zhHant, 1440, 112, "s9A", [.transition], "5b2259feff335f612283c618fbac0b7bc17081ee5b40fd62e9a9bfe101f0781f"⟩,
  ⟨"159S", .en, 1441, 18, "s5", [.transition], "00725e3da59a6066f20cfe27b09ec8770aa0171a1a928a93a07240c5e7f27fba"⟩,
  ⟨"159S", .zhHant, 1442, 18, "s5", [.transition], "5c1720b9ff85075f25260cb680f7926a024c9a674ada88c1b58f1b1659164470"⟩,
  ⟨"179", .en, 1609, 87, "s13", [.transition], "f83256c97d348c79dbb05a1e174c2a331505767cbdc23fa90c11ecddee7b3bee"⟩,
  ⟨"179", .en, 1609, 167, "s20", [.transition], "85d3b7cef4318b3142f49f2a77db982d21ae40d91cd55bbcff2a7e7b724a8e0f"⟩,
  ⟨"179", .zhHant, 1610, 87, "s13", [.transition], "7ddc1aff5ee10cd51ff23ad97ef6552055de8eab296f2dce46fc92a19821b347"⟩,
  ⟨"201", .en, 1753, 289, "s14C", [.transition], "53b6b96e0abaea58edc252329432d2d447ade6478e8d3fdd18081c2d02383211"⟩,
  ⟨"201", .zhHant, 1754, 290, "s14C", [.transition], "05b541e6ca7f5da9b67d03b055ff45899908d89e66e40e3f8e05eb3146254518"⟩,
  ⟨"213", .en, 1817, 153, "s39", [.transition], "7b2fdb324f99e1589ff99370c39c3bb029af81671a37009fcaef009713cb35ea"⟩,
  ⟨"213", .zhHant, 1818, 153, "s39", [.transition], "fe401a59edebf5f382eb8015e9304b9f286607900c8920c7daff74ccf8d1df07"⟩,
  ⟨"219", .en, 1881, 247, "s34A", [.scope], "125ca2af8d85b00115d488568b80ef9c56b09cf620239749eb1fad2ebee35be5"⟩,
  ⟨"219", .zhHant, 1882, 247, "s34A", [.scope], "e6c81dc80beaf2a32ec25e0dd507ca33b6ad295531e741ef7d0b91b1f6b47e06"⟩,
  ⟨"232", .en, 1963, 148, "s31", [.transition], "f69fc7f3ee0ad0c6d89f9002952adfa8ee0b304c5b2bac2f449e4d5766fcb744"⟩,
  ⟨"232", .en, 1963, 160, "s37", [.transition], "eb5e28508fad8e33e6f7ef54108ce4617a88f1c246048c7deddb041197f1a399"⟩,
  ⟨"232", .zhHant, 1964, 148, "s31", [.transition], "4a6ebd12013e437ea5be2e3aee575d09007828f4ee59b1a6ec3f8cf1e5dc438b"⟩,
  ⟨"232", .zhHant, 1964, 160, "s37", [.transition], "bbea383d133ac44fce445cab56effa00dd33e83013d5cefefe65fcfa8a9c2857"⟩,
  ⟨"234", .en, 1977, 248, "s25", [.transition], "042774cde526d271ec47b197471161f2fe494f6d597305756c2e6118d7ecd267"⟩,
  ⟨"234", .zhHant, 1978, 247, "s25", [.transition], "c3b84c4b0e008ebdafc8583b4ceade023086f9eb44cd2822bdcfdcdb620a0ef8"⟩,
  ⟨"234A", .en, 1979, 1127, "s254", [.transition], "7f10c8aaa47e4e7aecd9d0a27e25063906c0c4a8329b98fabb1d351fdebae6ef"⟩,
  ⟨"234A", .zhHant, 1980, 1127, "s254", [.transition], "8c6bd9fdc2cefdcb178775a02154ae98e100cfbd5a12bfa805e0825e2bced643"⟩,
  ⟨"243A", .en, 2057, 18, "s3", [.transition], "bfd29d7be9394d854c90fa7f13f634a2bfe1a8475b510160027c9ce09319ac56"⟩,
  ⟨"243A", .zhHant, 2058, 18, "s3", [.transition], "c026e446c2c6e64f2485ddd7d9fcef662e862a64b220aae3dc656e0b0a23efb0"⟩,
  ⟨"25", .en, 2147, 178, "s23", [.cessation], "4bed83de64d98f9e8f60e28e602e84d087e37223e4397b8885db95236e48a97b"⟩,
  ⟨"261", .en, 2279, 26, "s7", [.transition], "debecf4cc1ef78b192b373ea99c9532ecbcc8b6b6c4c5f04c766956debe4165d"⟩,
  ⟨"261", .zhHant, 2280, 26, "s7", [.transition], "d57c6c527b4df549b0ac09656ec9b3257c5bf8bdb51f13ca5f8b0ec76b03c209"⟩,
  ⟨"279", .en, 2369, 1057, "s59", [.transition], "6a2102b22911db1a30b71433bc1e9681566fcdded5d53272590c604856e2fecd"⟩,
  ⟨"279", .en, 2369, 1187, "s74A", [.transition], "a0e40ee8813d08496f18c228f9f3013ac5753af4744972cce5869d4549fe9c13"⟩,
  ⟨"279", .zhHant, 2370, 1055, "s59", [.transition], "1a4f2da1f32e00b557ce95eea8c0b6c21be99a3a85dd74e729a42686b570f84e"⟩,
  ⟨"279", .zhHant, 2370, 1185, "s74A", [.transition], "bb7efa3bee7b5a7bc8ff082f95f3fff1b9f0dd60b7e791fee10636acb110e319"⟩,
  ⟨"282", .en, 2421, 1189, "s55", [.scope, .transition], "d73d405d962a2e2d860ba354a76dc3c308b9d677061d1778311751bc2b617a95"⟩,
  ⟨"282", .zhHant, 2422, 1190, "s55", [.scope, .transition], "5631968e986bd6f2e9c4a193f63e08f82e45a74b9976aae52382a30936155e6e"⟩,
  ⟨"283", .en, 2427, 204, "s17B", [.transition], "a202c21f8e999c2f52db078bb9a680833caf133ac7338ba244c5c8e3135bef0e"⟩,
  ⟨"283", .en, 2427, 240, "s20", [.transition], "bdb653e02899c809b5c007904dcf167ca1d2cc7ee327ef5700588b40a68913bd"⟩,
  ⟨"283", .zhHant, 2428, 204, "s17B", [.transition], "2e2b5a44f5ede40b7c6f5ffe7fcd1a7b8e282b3616d5c455de58cef0d61e17d9"⟩,
  ⟨"283", .zhHant, 2428, 240, "s20", [.transition], "ebde1c69aa18d49db619d192961ce3d0905ae0da8c77b42324b29862184c0d19"⟩,
  ⟨"296", .en, 2533, 4, "s2", [.transition], "7b2fdb324f99e1589ff99370c39c3bb029af81671a37009fcaef009713cb35ea"⟩,
  ⟨"296", .zhHant, 2534, 4, "s2", [.transition], "fe401a59edebf5f382eb8015e9304b9f286607900c8920c7daff74ccf8d1df07"⟩,
  ⟨"32", .en, 2839, 2200, "s265", [.transition], "a91d51130bcea3c36ce92041a495184aac897ad4438dd80aef5a0b400fe59bbf"⟩,
  ⟨"32", .zhHant, 2840, 2190, "s265", [.transition], "da0ab8ac88c65ee49eb04f24d368b65de0bb40dffe797a7a7e3d1c0b7a19c7ad"⟩,
  ⟨"322A", .en, 2849, 123, "s17", [.transition], "3ba2c92433641ac7b8e371b60d9ff1427c47fd60085ef01bbdfdb5930dbf4a8b"⟩,
  ⟨"322A", .zhHant, 2850, 123, "s17", [.transition], "21ed9ad2092dac21f314f25b767960890ea475cf0380df335aab6ab4ee074677"⟩,
  ⟨"336", .en, 2961, 622, "s69", [.transition], "7b2fdb324f99e1589ff99370c39c3bb029af81671a37009fcaef009713cb35ea"⟩,
  ⟨"336", .zhHant, 2962, 622, "s69", [.transition], "fe401a59edebf5f382eb8015e9304b9f286607900c8920c7daff74ccf8d1df07"⟩,
  ⟨"342B", .en, 3011, 115, "s15", [.transition], "7fb6d2b6f2d505ddd99f9b03b06a5bbe05b2f5519ce17185d9f35a8f2e6f04c1"⟩,
  ⟨"342B", .zhHant, 3012, 115, "s15", [.transition], "dbe23b507635da352fa1c7561114d97f5c41833b6707824741c9738375175766"⟩,
  ⟨"360", .en, 3273, 5, "s2", [.transition], "008a4f85c0f8db2f61ef55c2dffc1d23a02a2808c491cc2909e90dbcf9484b9c"⟩,
  ⟨"360", .en, 3273, 636, "s47", [.transition], "008a4f85c0f8db2f61ef55c2dffc1d23a02a2808c491cc2909e90dbcf9484b9c"⟩,
  ⟨"360", .zhHant, 3274, 5, "s2", [.transition], "01a64edc88e13e24f9e48312447be51f7e3a43b8034079d3a450203a27697004"⟩,
  ⟨"360", .zhHant, 3274, 639, "s47", [.transition], "01a64edc88e13e24f9e48312447be51f7e3a43b8034079d3a450203a27697004"⟩,
  ⟨"365", .en, 3329, 5, "s2", [.transition], "7b2fdb324f99e1589ff99370c39c3bb029af81671a37009fcaef009713cb35ea"⟩,
  ⟨"365", .zhHant, 3330, 5, "s2", [.transition], "fe401a59edebf5f382eb8015e9304b9f286607900c8920c7daff74ccf8d1df07"⟩,
  ⟨"369AM", .zhHant, 3428, 975, "s83", [.transition], "4e7a1d86185ef65c15ed0bffa5e56d39f4dc9697ed331fdb0e26b5b1be8f08f3"⟩,
  ⟨"374Z", .en, 3615, 75, "s5", [.«partial»], "6b6bbaf981043b7903f25991a7ba5af16cd19f8a3226529aa016ac7edb387e5e"⟩,
  ⟨"374Z", .en, 3615, 82, "s6", [.«partial»], "6b6bbaf981043b7903f25991a7ba5af16cd19f8a3226529aa016ac7edb387e5e"⟩,
  ⟨"374Z", .zhHant, 3616, 75, "s5", [.«partial»], "a073885053c10d97a68e4a3cd648a46e9e91e0b30365f5ec6b5e2117c3cfc756"⟩,
  ⟨"374Z", .zhHant, 3616, 82, "s6", [.«partial»], "a073885053c10d97a68e4a3cd648a46e9e91e0b30365f5ec6b5e2117c3cfc756"⟩,
  ⟨"380", .en, 3637, 5, "s2", [.transition], "6aa5c0d67df257e2053184e57ff773110d6734cb3b39bfca84695f3a59b0b27b"⟩,
  ⟨"380", .en, 3637, 92, "s16", [.transition], "002ac925f51576aa6ea61d11e9a10ecf472589394aa8d47b094758cf5dd1dd2b"⟩,
  ⟨"380", .en, 3637, 187, "s24", [.transition], "b35621919e2fcb8a32fe1dce0bcd6a424be452da4935d5d66a6425b47955edba"⟩,
  ⟨"380", .zhHant, 3638, 5, "s2", [.transition], "32907786c74a6f29b1380770d0b912975957b2c35dd8effbfdd604505542c0e5"⟩,
  ⟨"380", .zhHant, 3638, 92, "s16", [.transition], "ed8f4bf12a77ca19d1299eab65e00cb134df42f0b85a95b683cdf1a63ff52a9a"⟩,
  ⟨"380", .zhHant, 3638, 187, "s24", [.transition], "f0678887ebf69a0bf1bce5f83e460602b28e4d614d90472ed5132141de26bdf9"⟩,
  ⟨"4", .en, 3737, 470, "s21F", [.transition], "7b2fdb324f99e1589ff99370c39c3bb029af81671a37009fcaef009713cb35ea"⟩,
  ⟨"400", .en, 3741, 84, "s7", [.commencement], "c528c935fea9e3aa6a46a464d7f1d0d6ac3ad90f30fe3526f01967f49a7b40bb"⟩,
  ⟨"400", .en, 3741, 152, "s13", [.commencement], "1902eca132d03021a216893f3c7cb7ad9af4e18cccd5b363d98654b62425f009"⟩,
  ⟨"400", .en, 3741, 182, "s14", [.commencement], "7ba08528573b17ad07403e834772b902ab84f14eab0264ce2b525bf855109585"⟩,
  ⟨"400", .zhHant, 3742, 84, "s7", [.commencement], "55c18e16ea527386d7743dcb65cf5c714b20a241cd2f82216163764a4eb28687"⟩,
  ⟨"400", .zhHant, 3742, 152, "s13", [.commencement], "ae3ba906479abaaaaa6905fa1cda1734f3218ab70c259ab519b1360da3439b4f"⟩,
  ⟨"400", .zhHant, 3742, 182, "s14", [.commencement], "094559c171755b8bd92327ee245fbdb03b93933451d67d7dbc0ad086635f6384"⟩,
  ⟨"401", .en, 3767, 248, "s18", [.transition], "accaf3c056eab1727d56d81ccde7b0517080a5031447497c774fc8c8d446f318"⟩,
  ⟨"401", .zhHant, 3768, 250, "s18", [.transition], "e3808a38d791cc22b109bbaa0a8735ecb55674e5dc7bab86fd996ed8ba392353"⟩,
  ⟨"448G", .en, 4119, 136, "s12", [.commencement], "d5c650c67f84cd8ba552b39432630b3e8f2d178500b472ce197b5d42a4300256"⟩,
  ⟨"448G", .zhHant, 4120, 136, "s12", [.commencement], "d5eba29ee96df6e2b55d8399fdc2c04f56f5c53420684cbddd481436193510a7"⟩,
  ⟨"463", .en, 4203, 19, "s3", [.commencement], "d5c650c67f84cd8ba552b39432630b3e8f2d178500b472ce197b5d42a4300256"⟩,
  ⟨"463", .zhHant, 4204, 19, "s3", [.commencement], "dc06b97d920b7b03a8ec978c9e0cb0d1d323e419a24dde29cf69e872cb50e64c"⟩,
  ⟨"463B", .en, 4207, 30, "s4", [.transition], "461bd747147cb8cd05e9e1e4099fcd6b30f16bbe68d628dd8358068a49cc86e5"⟩,
  ⟨"463B", .zhHant, 4208, 30, "s4", [.transition], "d3fe6a3e2f8aa9e330c6a09228caf51bca07f6988b032677ed80bd6450271249"⟩,
  ⟨"465", .en, 4213, 7, "s2", [.transition], "c24d6e868f2dbb721c30523df84dcc83b31b2916250a2ed837ce361d0403ed0a"⟩,
  ⟨"465", .zhHant, 4214, 7, "s2", [.transition], "3c170fb682210e51bff8f700cee6be82b5f2331271df10fe8b262ccc6bfe1ef1"⟩,
  ⟨"484", .en, 4395, 263, "s27F", [.transition], "ae425b259141a5180d929c9180f35814f4d908a6800a08177aaf31e7f31978c2"⟩,
  ⟨"484", .zhHant, 4396, 263, "s27F", [.transition], "30f33e352687a3cbdfac2063dbd905ec8e3a5c43a617e43dc2117356c650ebd9"⟩,
  ⟨"485A", .en, 4405, 1557, "s122", [.transition], "3848304fa4e213770ff283760e54105c28bb4a0a32fdb5426b12dbdf6502cf13"⟩,
  ⟨"485A", .en, 4405, 1585, "s123", [.transition], "4298b334ea12e0be3df869882363f5b0ee6fbbf2d5f43245d4caae485b6146fd"⟩,
  ⟨"485A", .en, 4405, 1641, "s131", [.transition], "4efbb6db380348073a86f6e9366398cd9a6f1fafb8af4bc11df14fe37b81059c"⟩,
  ⟨"485A", .zhHant, 4406, 1557, "s122", [.transition], "186cbd2897a49fdca7d35c9e4d1212138389c0c489e813dbfeb9a350e2fddbc6"⟩,
  ⟨"485A", .zhHant, 4406, 1585, "s123", [.transition], "3a186c3639228e04d46638f4dc0cde0f717b62c2925638639548370276fc906e"⟩,
  ⟨"485A", .zhHant, 4406, 1641, "s131", [.transition], "348854f8b79d9dbd2fcb50c15f3e4fbee13bed6609b41a4c15cf873bd1d9e32b"⟩,
  ⟨"485F", .en, 4415, 3, "s1", [.transition], "b5d64764a6ab0cecfe7baa8922a1f145713241476d86afe01dcfe5c86c8fe389"⟩,
  ⟨"485F", .zhHant, 4416, 3, "s1", [.transition], "11a0afffe2c59054415abbd73885eda4ce30e767070507d4125a0094504a9279"⟩,
  ⟨"485G", .zhHant, 4418, 26, "s4", [.transition], "b4d491f3ac18c4b69ed19d89028c9d676a81ccc2cf2d78b6f6f28bcc1076f33a"⟩,
  ⟨"487", .en, 4435, 733, "s65", [.transition], "00d6987334f8e0eddf61b4aac28e3cbddcbadc2f108175d327e55eba7ec184ac"⟩,
  ⟨"487", .en, 4435, 993, "s86", [.transition], "c24d6e868f2dbb721c30523df84dcc83b31b2916250a2ed837ce361d0403ed0a"⟩,
  ⟨"487", .en, 4435, 1000, "s87", [.transition], "c24d6e868f2dbb721c30523df84dcc83b31b2916250a2ed837ce361d0403ed0a"⟩,
  ⟨"487", .zhHant, 4436, 733, "s65", [.transition], "67920d9032b15cb50bfd07b4864283ac901c591a3de3c3a4af3449a5853db379"⟩,
  ⟨"487", .zhHant, 4436, 994, "s86", [.transition], "3c170fb682210e51bff8f700cee6be82b5f2331271df10fe8b262ccc6bfe1ef1"⟩,
  ⟨"487", .zhHant, 4436, 1001, "s87", [.transition], "3c170fb682210e51bff8f700cee6be82b5f2331271df10fe8b262ccc6bfe1ef1"⟩,
  ⟨"49", .en, 4447, 91, "s10", [.transition], "7b2fdb324f99e1589ff99370c39c3bb029af81671a37009fcaef009713cb35ea"⟩,
  ⟨"49", .zhHant, 4448, 91, "s10", [.transition], "fe401a59edebf5f382eb8015e9304b9f286607900c8920c7daff74ccf8d1df07"⟩,
  ⟨"499", .en, 4483, 176, "s16", [.transition], "c8e5442c405d0fea1c22b812736d780748f3cfe3d298220c2dc025cea3c6e92e"⟩,
  ⟨"499", .zhHant, 4484, 176, "s16", [.transition], "b1bec7903dc596dc469477cffec9deaa16e235d37c25dcb5638eaa591fc6b4d9"⟩,
  ⟨"503", .en, 4515, 64, "s3", [.transition], "f3aeee441209acb9d78f2b6bf765eed4e355dc3a053bb5191ec83bedf560e8b0"⟩,
  ⟨"503", .zhHant, 4516, 64, "s3", [.transition], "cae61fc1de59a1d3927c70d1517d6a42fb13c616d033bd97df14fc8917df5e52"⟩,
  ⟨"511", .en, 4633, 495, "s36", [.«partial»], "3c8d7c5c42457129605bb47c9761b4d0eaf103a39f44fc08ad706b28338ac9cc"⟩,
  ⟨"511", .en, 4633, 538, "s37", [.«partial»], "3c8d7c5c42457129605bb47c9761b4d0eaf103a39f44fc08ad706b28338ac9cc"⟩,
  ⟨"511", .en, 4633, 613, "s44", [.«partial»], "3c8d7c5c42457129605bb47c9761b4d0eaf103a39f44fc08ad706b28338ac9cc"⟩,
  ⟨"511", .en, 4633, 621, "s45", [.«partial»], "3c8d7c5c42457129605bb47c9761b4d0eaf103a39f44fc08ad706b28338ac9cc"⟩,
  ⟨"511", .en, 4633, 629, "s46", [.«partial»], "3c8d7c5c42457129605bb47c9761b4d0eaf103a39f44fc08ad706b28338ac9cc"⟩,
  ⟨"511", .en, 4633, 665, "s47", [.«partial»], "3c8d7c5c42457129605bb47c9761b4d0eaf103a39f44fc08ad706b28338ac9cc"⟩,
  ⟨"511", .en, 4633, 669, "s48", [.«partial»], "3c8d7c5c42457129605bb47c9761b4d0eaf103a39f44fc08ad706b28338ac9cc"⟩,
  ⟨"511", .zhHant, 4634, 496, "s36", [.«partial»], "f46d0e31f1c7dbe0c1c67033e157eeb955f71e99ed854ee51a1718160f7645a9"⟩,
  ⟨"511", .zhHant, 4634, 539, "s37", [.«partial»], "f46d0e31f1c7dbe0c1c67033e157eeb955f71e99ed854ee51a1718160f7645a9"⟩,
  ⟨"511", .zhHant, 4634, 614, "s44", [.«partial»], "f46d0e31f1c7dbe0c1c67033e157eeb955f71e99ed854ee51a1718160f7645a9"⟩,
  ⟨"511", .zhHant, 4634, 622, "s45", [.«partial»], "f46d0e31f1c7dbe0c1c67033e157eeb955f71e99ed854ee51a1718160f7645a9"⟩,
  ⟨"511", .zhHant, 4634, 630, "s46", [.«partial»], "f46d0e31f1c7dbe0c1c67033e157eeb955f71e99ed854ee51a1718160f7645a9"⟩,
  ⟨"511", .zhHant, 4634, 666, "s47", [.«partial»], "f46d0e31f1c7dbe0c1c67033e157eeb955f71e99ed854ee51a1718160f7645a9"⟩,
  ⟨"511", .zhHant, 4634, 670, "s48", [.«partial»], "f46d0e31f1c7dbe0c1c67033e157eeb955f71e99ed854ee51a1718160f7645a9"⟩,
  ⟨"541B", .en, 5065, 213, "s9", [.transition], "7b2fdb324f99e1589ff99370c39c3bb029af81671a37009fcaef009713cb35ea"⟩,
  ⟨"541B", .zhHant, 5066, 213, "s9", [.transition], "fe401a59edebf5f382eb8015e9304b9f286607900c8920c7daff74ccf8d1df07"⟩,
  ⟨"541I", .en, 5079, 1249, "s81", [.transition], "7b2fdb324f99e1589ff99370c39c3bb029af81671a37009fcaef009713cb35ea"⟩,
  ⟨"541I", .zhHant, 5080, 1251, "s81", [.transition], "fe401a59edebf5f382eb8015e9304b9f286607900c8920c7daff74ccf8d1df07"⟩,
  ⟨"541J", .en, 5081, 867, "s55", [.transition], "7b2fdb324f99e1589ff99370c39c3bb029af81671a37009fcaef009713cb35ea"⟩,
  ⟨"541J", .zhHant, 5082, 867, "s55", [.transition], "fe401a59edebf5f382eb8015e9304b9f286607900c8920c7daff74ccf8d1df07"⟩,
  ⟨"542", .en, 5091, 6, "s3", [.transition], "7b2fdb324f99e1589ff99370c39c3bb029af81671a37009fcaef009713cb35ea"⟩,
  ⟨"542", .en, 5091, 365, "s20U", [.transition], "427f4ba3124d8304c9f9d60730661b3cdf75888eec7d81789a59a8ba20054ffd"⟩,
  ⟨"542", .en, 5091, 1008, "s67", [.transition], "7b2fdb324f99e1589ff99370c39c3bb029af81671a37009fcaef009713cb35ea"⟩,
  ⟨"542", .en, 5091, 1119, "s75", [.transition], "7b2fdb324f99e1589ff99370c39c3bb029af81671a37009fcaef009713cb35ea"⟩,
  ⟨"542", .zhHant, 5092, 6, "s3", [.transition], "fe401a59edebf5f382eb8015e9304b9f286607900c8920c7daff74ccf8d1df07"⟩,
  ⟨"542", .zhHant, 5092, 366, "s20U", [.transition], "1b58b310492b05d1ce12dbd8e54bbc4715840f560d3f776893130bb946d89e07"⟩,
  ⟨"542", .zhHant, 5092, 1009, "s67", [.transition], "fe401a59edebf5f382eb8015e9304b9f286607900c8920c7daff74ccf8d1df07"⟩,
  ⟨"542", .zhHant, 5092, 1120, "s75", [.transition], "fe401a59edebf5f382eb8015e9304b9f286607900c8920c7daff74ccf8d1df07"⟩,
  ⟨"558", .en, 5265, 28, "s6", [.commencement], "ea7c9da0ccb7c71478ad6b7d9629701be78aaa781f161f8eff2aaad2f32ef360"⟩,
  ⟨"558", .en, 5265, 31, "s7", [.commencement], "3567f6305267a58b6d671d809a96a86740b472ea1d31e87912c45536d18fa081"⟩,
  ⟨"558", .en, 5265, 35, "s9", [.commencement], "307a0ef5e1f3bac5f670b196784bd0126992b48cb879d2099a58d792803b0a77"⟩,
  ⟨"558", .zhHant, 5266, 28, "s6", [.commencement], "2b4a8db40158074e0c4073f27f0c9ab849d3ed8de5750f33225c438e34fdb730"⟩,
  ⟨"558", .zhHant, 5266, 31, "s7", [.commencement], "b6b6822290a9452244c9168e31ef9efe3dd33dee0b6f90d9b41c5c5a5b590382"⟩,
  ⟨"558", .zhHant, 5266, 35, "s9", [.commencement], "203f679b81e3393e999ce81f2a39f1acadeb172b688a543591b7d140a1128c8f"⟩,
  ⟨"56", .en, 5307, 86, "s6", [.transition], "7e66e45552e539bfd4ec857ee5c32e2f2e79112e95bd4fdf87e8e9638d2b498d"⟩,
  ⟨"56", .en, 5307, 460, "s49", [.commencement], "090dd28a214f720f31e7ca05a0c4b8812b414378aae5d8acdb09b83080e037a6"⟩,
  ⟨"56", .en, 5307, 471, "s50", [.commencement], "943635210e972f097d5ca88516c541d235ddf94d6c4169a38bd10a32b75e8010"⟩,
  ⟨"56", .zhHant, 5308, 86, "s6", [.transition], "fd967bfcb0d2050c2de51b3bdfb93f0d6e89c248f814b7f2f32a6682be186e7c"⟩,
  ⟨"56", .zhHant, 5308, 460, "s49", [.commencement], "b3fd04cb0fbb97cf4bba0f40d8dbc52bbb9a7600fb1127f3d98abe58d43be09a"⟩,
  ⟨"56", .zhHant, 5308, 471, "s50", [.commencement], "417abf8a7a6baf3e20d825ef093e3588233ff07180c70945af5c9d3e57906a71"⟩,
  ⟨"561", .en, 5317, 398, "s33", [.commencement], "d5c650c67f84cd8ba552b39432630b3e8f2d178500b472ce197b5d42a4300256"⟩,
  ⟨"561", .zhHant, 5318, 398, "s33", [.commencement], "dc06b97d920b7b03a8ec978c9e0cb0d1d323e419a24dde29cf69e872cb50e64c"⟩,
  ⟨"563", .en, 5327, 7, "s2", [.transition], "7b2fdb324f99e1589ff99370c39c3bb029af81671a37009fcaef009713cb35ea"⟩,
  ⟨"563", .en, 5327, 405, "s36", [.transition], "2ab3e78d2f502dc9786a39d082d11064ffee0fa7f8b73bc05c7870b455fac5ba"⟩,
  ⟨"563", .zhHant, 5328, 7, "s2", [.transition], "fe401a59edebf5f382eb8015e9304b9f286607900c8920c7daff74ccf8d1df07"⟩,
  ⟨"563", .zhHant, 5328, 407, "s36", [.transition], "afd623c7279694022b62fec37bd588a007fa5cec8ebc920edb0b74711b36ed72"⟩,
  ⟨"57", .zhHant, 5362, 1452, "s39", [.transition], "5f02b82883dd386b2bdadde0f5260002ad3ff148108ca9d2eac68407fa74faf3"⟩,
  ⟨"571", .en, 5367, 1383, "s101A", [.commencement], "d56fb3c410e898c036c6cc984e4722d6be8857196b499aecdccd026174d719c9"⟩,
  ⟨"571", .zhHant, 5368, 1385, "s101A", [.commencement], "69c272da6af1e6d5d9103a71b5cbcbc325d043b9a11dfa4dff34b3b8c18e4637"⟩,
  ⟨"57C", .en, 5491, 43, "s9", [.transition], "0fcc13bd53a86c1c4fe5c0c4295a174c661899ac5eeddf3a677fa7aac356944a"⟩,
  ⟨"57C", .en, 5491, 83, "s15", [.transition], "0fcc13bd53a86c1c4fe5c0c4295a174c661899ac5eeddf3a677fa7aac356944a"⟩,
  ⟨"57C", .en, 5491, 89, "s16", [.transition], "0fcc13bd53a86c1c4fe5c0c4295a174c661899ac5eeddf3a677fa7aac356944a"⟩,
  ⟨"57C", .zhHant, 5492, 43, "s9", [.transition], "482e02380b2a5dbc28552b99884e8a778c2794a69bd422d39967613807963412"⟩,
  ⟨"57C", .zhHant, 5492, 83, "s15", [.transition], "482e02380b2a5dbc28552b99884e8a778c2794a69bd422d39967613807963412"⟩,
  ⟨"57C", .zhHant, 5492, 89, "s16", [.transition], "482e02380b2a5dbc28552b99884e8a778c2794a69bd422d39967613807963412"⟩,
  ⟨"620", .en, 5829, 50, "s7A", [.commencement], "2b7f0efe80e32d2a4d024d3a07092bb85f0c4df7cfd632c528864f2889f3aabc"⟩,
  ⟨"620", .zhHant, 5830, 51, "s7A", [.commencement], "d62f3517fe95374c2fa34e24d03e50b48aa90e555bde47695204348e8f6b136e"⟩,
  ⟨"622", .en, 5833, 650, "s54", [.commencement], "a7ebb975a32b168ee05822da1bda0d1f8b8597b07e1448407c38a6251a6dbe20"⟩,
  ⟨"622", .zhHant, 5834, 657, "s54", [.commencement], "d5eba29ee96df6e2b55d8399fdc2c04f56f5c53420684cbddd481436193510a7"⟩,
  ⟨"646", .en, 5981, 55, "s3", [.commencement], "84871e9d31869bccb986b122bfc7e7e6d34b74dcba614b38b816b71b952941a0"⟩,
  ⟨"646", .en, 5981, 286, "s28", [.«partial»], "c207832d5251bc8abf0a8a57f471d757fc8741ed69923d1f23d7180e55211ca3"⟩,
  ⟨"646", .zhHant, 5982, 54, "s3", [.commencement], "12776a2cbb1d1775824c881b4e1db08f082ee6e8b3a1a853169955b629135c99"⟩,
  ⟨"646", .zhHant, 5982, 285, "s28", [.«partial»], "b242f2fb2c7052ae93fc9828363d79765a29592305b7e916e0d94f861dc0c585"⟩,
  ⟨"8", .en, 6075, 13, "s3", [.scope], "18b9fb451ff836b475820b0b40c75cc4cb10d32a29271278ea4c9682fadc1377"⟩,
  ⟨"8", .en, 6075, 16, "s4", [.scope], "51d901d46e0c6b69f383509a84134da5d68758c2d103002ceb06b6fb5c975b29"⟩,
  ⟨"8", .en, 6075, 21, "s4A", [.scope], "e90271e96d561024991176b2c19b1a4fa000e2dc298dff8fda7177a4c3675f11"⟩,
  ⟨"8", .zhHant, 6076, 13, "s3", [.scope], "7b4bd4f48bdbf113bbd49ba72ee10df875ab8dc222a8c8bd1b644a5a99cfc92b"⟩,
  ⟨"8", .zhHant, 6076, 16, "s4", [.scope], "c25967c4fa905bb75be91c5ed13f537c7ff9ebcc5bd97405d89ff7c15a981eb2"⟩,
  ⟨"8", .zhHant, 6076, 21, "s4A", [.scope], "6586d273e5e03a581a561b1af0de188588fe5217f617b09d3c6161a90212403f"⟩,
  ⟨"89", .zhHant, 6116, 324, "s19", [.transition], "bd2b09db58521d80285765366a03c2bbeab775d2c4e2500800311f532c5e13d7"⟩,
  ⟨"99", .zhHant, 6182, 174, "s17", [.transition], "bd2b09db58521d80285765366a03c2bbeab775d2c4e2500800311f532c5e13d7"⟩]

def countByLanguage (lang : LanguageSide) : Nat :=
  (rows.filter fun r => r.language == lang).length

def countWithCue (c : CueKind) : Nat :=
  (rows.filter fun r => r.cues.contains c).length

def countByCueCombo (cs : List CueKind) : Nat :=
  (rows.filter fun r => r.cues == cs).length

def forChapter (ch : String) : List CautionRow :=
  rows.filter fun r => r.chapter == ch

def uniqueChapters : List String :=
  (rows.map CautionRow.chapter).eraseDups

def distinctSections : List (String × String) :=
  (rows.map fun r => (r.chapter, r.sectionKey)).eraseDups

def hasLanguage (sec : String × String) (lang : LanguageSide) : Bool :=
  rows.any fun r => r.chapter == sec.1 && r.sectionKey == sec.2 && r.language == lang

def bothLanguagesCount : Nat :=
  (distinctSections.filter fun sec => hasLanguage sec .en && hasLanguage sec .zhHant).length

def enOnlySections : List (String × String) :=
  distinctSections.filter fun sec => hasLanguage sec .en && !hasLanguage sec .zhHant

def zhOnlySections : List (String × String) :=
  distinctSections.filter fun sec => !hasLanguage sec .en && hasLanguage sec .zhHant

def isLowerHexChar (c : Char) : Bool :=
  ('0' ≤ c && c ≤ '9') || ('a' ≤ c && c ≤ 'f')

def isSha256Hex (s : String) : Bool :=
  s.length == 64 && s.toList.all isLowerHexChar

def hasValidEditionParity (r : CautionRow) : Bool :=
  match r.language with
  | .en => r.edition % 2 == 1
  | .zhHant => r.edition % 2 == 0

def evidenceAgrees (a : HKLaw.Qualifications.Annotation) : Bool :=
  let sec := (a.chapter, a.sectionKey)
  match a.evidence with
  | .bothCues => hasLanguage sec .en && hasLanguage sec .zhHant
  | .singleCue => hasLanguage sec .en != hasLanguage sec .zhHant
  | .englishNoteOnly => hasLanguage sec .en && !hasLanguage sec .zhHant

theorem rows_length : rows.length = 246 := by
  decide +kernel

theorem chapter_count : uniqueChapters.length = 68 := by
  decide +kernel

theorem language_counts :
    countByLanguage .en = 122 ∧
    countByLanguage .zhHant = 124 ∧
    countByLanguage .en + countByLanguage .zhHant = rows.length := by
  decide +kernel

theorem cue_combo_counts :
    countByCueCombo [.transition] = 141 ∧
    countByCueCombo [.«partial»] = 58 ∧
    countByCueCombo [.commencement] = 30 ∧
    countByCueCombo [.scope] = 8 ∧
    countByCueCombo [.cessation] = 7 ∧
    countByCueCombo [.scope, .transition] = 2 ∧
    countByCueCombo [.transition] + countByCueCombo [.«partial»] +
      countByCueCombo [.commencement] + countByCueCombo [.scope] +
      countByCueCombo [.cessation] + countByCueCombo [.scope, .transition] = rows.length := by
  decide +kernel

theorem individual_cue_counts :
    countWithCue .cessation = 7 ∧
    countWithCue .commencement = 30 ∧
    countWithCue .«partial» = 58 ∧
    countWithCue .scope = 10 ∧
    countWithCue .transition = 143 := by
  decide +kernel

theorem all_cues_nonempty :
    rows.all (fun r => !r.cues.isEmpty) = true := by
  decide +kernel

private def checkLenHex : Nat → List Char → Bool
  | 0, [] => true
  | n + 1, c :: rest => isLowerHexChar c && checkLenHex n rest
  | _, _ => false

private theorem isSha256Hex_of_checkLenHex :
    ∀ (n : Nat) (cs : List Char), checkLenHex n cs = true →
      (cs.length == n && cs.all isLowerHexChar) = true
  | 0, [], _ => rfl
  | n + 1, c :: rest, h => by
      simp only [checkLenHex, Bool.and_eq_true] at h
      have ih := isSha256Hex_of_checkLenHex n rest h.2
      simp only [Bool.and_eq_true, beq_iff_eq] at ih
      simp only [List.length_cons, List.all_cons, Bool.and_eq_true, beq_iff_eq]
      exact ⟨congrArg (· + 1) ih.1, h.1, ih.2⟩

private theorem isSha256Hex_of_checkLenHex_str (s : String) :
    checkLenHex 64 s.toList = true → isSha256Hex s = true := by
  intro h
  have h' := isSha256Hex_of_checkLenHex 64 s.toList h
  simpa [isSha256Hex, String.length] using h'

private theorem hashes_chunk_0 :
    ((rows.drop 0).take 32).all (fun r => checkLenHex 64 r.notesSha256.toList) = true := by
  decide +kernel
private theorem hashes_chunk_1 :
    ((rows.drop 32).take 32).all (fun r => checkLenHex 64 r.notesSha256.toList) = true := by
  decide +kernel
private theorem hashes_chunk_2 :
    ((rows.drop 64).take 32).all (fun r => checkLenHex 64 r.notesSha256.toList) = true := by
  decide +kernel
private theorem hashes_chunk_3 :
    ((rows.drop 96).take 32).all (fun r => checkLenHex 64 r.notesSha256.toList) = true := by
  decide +kernel
private theorem hashes_chunk_4 :
    ((rows.drop 128).take 32).all (fun r => checkLenHex 64 r.notesSha256.toList) = true := by
  decide +kernel
private theorem hashes_chunk_5 :
    ((rows.drop 160).take 32).all (fun r => checkLenHex 64 r.notesSha256.toList) = true := by
  decide +kernel
private theorem hashes_chunk_6 :
    ((rows.drop 192).take 32).all (fun r => checkLenHex 64 r.notesSha256.toList) = true := by
  decide +kernel
private theorem hashes_chunk_7 :
    ((rows.drop 224).take 32).all (fun r => checkLenHex 64 r.notesSha256.toList) = true := by
  decide +kernel

theorem all_hashes_sha256_hex :
    ∀ r ∈ rows, isSha256Hex r.notesSha256 = true := by
  intro r hr
  obtain ⟨i, hi, rfl⟩ := List.getElem_of_mem hr
  have hlen : rows.length = 246 := rows_length
  have hchunk : ((rows.drop (i / 32 * 32)).take 32).all
      (fun r => checkLenHex 64 r.notesSha256.toList) = true := by
    have hk : i / 32 < 8 := by omega
    match h : i / 32 with
    | 0 => exact hashes_chunk_0
    | 1 => exact hashes_chunk_1
    | 2 => exact hashes_chunk_2
    | 3 => exact hashes_chunk_3
    | 4 => exact hashes_chunk_4
    | 5 => exact hashes_chunk_5
    | 6 => exact hashes_chunk_6
    | 7 => exact hashes_chunk_7
    | n + 8 => omega
  have hmem : rows[i] ∈ (rows.drop (i / 32 * 32)).take 32 := by
    have hj : i % 32 < ((rows.drop (i / 32 * 32)).take 32).length := by
      simp only [List.length_take, List.length_drop]
      omega
    have heq : ((rows.drop (i / 32 * 32)).take 32)[i % 32]'hj = rows[i] := by
      simp only [List.getElem_take, List.getElem_drop]
      congr 1
      omega
    rw [← heq]
    exact List.getElem_mem hj
  exact isSha256Hex_of_checkLenHex_str rows[i].notesSha256 (List.all_eq_true.mp hchunk rows[i] hmem)

theorem all_hashes_len_64 :
    rows.all (fun r => r.notesSha256.length == 64) = true := by
  rw [List.all_eq_true]
  intro r hr
  have h := all_hashes_sha256_hex r hr
  simp only [isSha256Hex, Bool.and_eq_true] at h
  exact h.1

theorem all_hashes_lowercase_hex :
    rows.all (fun r => r.notesSha256.toList.all isLowerHexChar) = true := by
  rw [List.all_eq_true]
  intro r hr
  have h := all_hashes_sha256_hex r hr
  simp only [isSha256Hex, Bool.and_eq_true] at h
  exact h.2

private def natPairLt (a b : Nat × Nat) : Bool :=
  a.1 < b.1 || (a.1 == b.1 && a.2 < b.2)

private theorem natPairLt_irrefl (a : Nat × Nat) : natPairLt a a = false := by
  simp [natPairLt]

private theorem natPairLt_trans {a b c : Nat × Nat} :
    natPairLt a b = true → natPairLt b c = true → natPairLt a c = true := by
  simp only [natPairLt, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq]
  omega

private def isSortedNatPairs : List (Nat × Nat) → Bool
  | [] | [_] => true
  | a :: b :: rest => natPairLt a b && isSortedNatPairs (b :: rest)

private theorem isSortedNatPairs_head_lt :
    ∀ {a b : Nat × Nat} {rest : List (Nat × Nat)},
      natPairLt a b = true → isSortedNatPairs (b :: rest) = true →
      ∀ x ∈ b :: rest, natPairLt a x = true
  | _, b, [], hab, _, x, hx => by
      simp only [List.mem_singleton] at hx
      subst hx
      exact hab
  | _, b, c :: cs, hab, hrest, x, hx => by
      simp only [isSortedNatPairs, Bool.and_eq_true] at hrest
      cases List.mem_cons.mp hx with
      | inl hxb => subst hxb; exact hab
      | inr hxc =>
          exact isSortedNatPairs_head_lt (natPairLt_trans hab hrest.1) hrest.2 x hxc

private theorem nodup_of_isSortedNatPairs :
    ∀ {xs : List (Nat × Nat)}, isSortedNatPairs xs = true → xs.Nodup
  | [], _ => List.nodup_nil
  | [_], _ => List.nodup_cons.mpr ⟨by simp, List.nodup_nil⟩
  | a :: b :: rest, h => by
      simp only [isSortedNatPairs, Bool.and_eq_true] at h
      refine List.nodup_cons.mpr ⟨?_, nodup_of_isSortedNatPairs h.2⟩
      intro ha
      have hlt := isSortedNatPairs_head_lt h.1 h.2 a ha
      rw [natPairLt_irrefl] at hlt
      cases hlt

theorem edition_position_nodup :
    (rows.map fun r => (r.edition, r.position)).Nodup := by
  apply nodup_of_isSortedNatPairs
  decide +kernel

theorem rows_nodup :
    (rows.map fun r => (r.chapter, r.language, r.edition, r.position, r.sectionKey)).Nodup := by
  have hpw : rows.Pairwise (fun a b => (a.edition, a.position) ≠ (b.edition, b.position)) := by
    simpa [List.Nodup, List.pairwise_map] using edition_position_nodup
  have hpw2 : rows.Pairwise (fun a b =>
      (a.chapter, a.language, a.edition, a.position, a.sectionKey) ≠
      (b.chapter, b.language, b.edition, b.position, b.sectionKey)) :=
    hpw.imp (fun hne heq => by
      have h1 := congrArg (fun t => (t.2.2.1, t.2.2.2.1)) heq
      exact hne h1)
  simpa [List.Nodup, List.pairwise_map] using hpw2

private theorem lang_beq_iff {a b : LanguageSide} : (a == b) = true ↔ a = b := by
  cases a <;> cases b <;> decide

private def groupByChapterLang :
    List (String × LanguageSide × String) → List ((String × LanguageSide) × List String)
  | [] => []
  | (ch, lang, sk) :: rest =>
      match groupByChapterLang rest with
      | ((ch', lang'), sks) :: gs =>
          if ch == ch' && lang == lang' then ((ch', lang'), sk :: sks) :: gs
          else ((ch, lang), [sk]) :: ((ch', lang'), sks) :: gs
      | [] => [((ch, lang), [sk])]

private theorem mem_groupByChapterLang :
    ∀ {xs : List (String × LanguageSide × String)} {ch : String} {lang : LanguageSide} {sk : String},
      (ch, lang, sk) ∈ xs →
      ∃ sks, ((ch, lang), sks) ∈ groupByChapterLang xs ∧ sk ∈ sks
  | [], _, _, _, h => by cases h
  | (ch₀, lang₀, sk₀) :: rest, ch, lang, sk, h => by
      cases List.mem_cons.mp h with
      | inl heq =>
          cases heq
          unfold groupByChapterLang
          cases hg : groupByChapterLang rest with
          | nil => exact ⟨[sk₀], List.Mem.head _, List.Mem.head _⟩
          | cons g gs =>
              rcases g with ⟨⟨ch', lang'⟩, sks'⟩
              by_cases hc : (ch₀ == ch' && lang₀ == lang') = true
              · simp only [hc, ite_true]
                simp only [Bool.and_eq_true, beq_iff_eq, lang_beq_iff] at hc
                rcases hc with ⟨rfl, rfl⟩
                exact ⟨sk₀ :: sks', List.Mem.head _, List.Mem.head _⟩
              · simp only [hc, Bool.false_eq_true, ite_false]
                exact ⟨[sk₀], List.Mem.head _, List.Mem.head _⟩
      | inr hmem =>
          obtain ⟨sks, hgs, hsk⟩ := mem_groupByChapterLang hmem
          unfold groupByChapterLang
          cases hg : groupByChapterLang rest with
          | nil => rw [hg] at hgs; cases hgs
          | cons g gs =>
              rcases g with ⟨⟨ch', lang'⟩, sks'⟩
              rw [hg] at hgs
              by_cases hc : (ch₀ == ch' && lang₀ == lang') = true
              · simp only [hc, ite_true]
                cases List.mem_cons.mp hgs with
                | inl heq =>
                    cases heq
                    exact ⟨sk₀ :: sks, List.Mem.head _, List.Mem.tail _ hsk⟩
                | inr htail =>
                    exact ⟨sks, List.Mem.tail _ htail, hsk⟩
              · simp only [hc, Bool.false_eq_true, ite_false]
                exact ⟨sks, List.Mem.tail _ hgs, hsk⟩

private theorem nodup_of_groupByChapterLang :
    ∀ {xs : List (String × LanguageSide × String)},
      ((groupByChapterLang xs).map Prod.fst).Nodup →
      (groupByChapterLang xs).all (fun g => decide g.2.Nodup) = true →
      xs.Nodup
  | [], _, _ => List.nodup_nil
  | (ch, lang, sk) :: rest, hkeys, hsks => by
      have hrest_keys : ((groupByChapterLang rest).map Prod.fst).Nodup := by
        unfold groupByChapterLang at hkeys
        cases hg : groupByChapterLang rest with
        | nil => exact List.nodup_nil
        | cons g gs =>
            rcases g with ⟨⟨ch', lang'⟩, sks'⟩
            rw [hg] at hkeys
            by_cases hc : (ch == ch' && lang == lang') = true
            · simpa [hc] using hkeys
            · simp only [hc, Bool.false_eq_true, ite_false, List.map_cons, List.nodup_cons] at hkeys
              exact List.nodup_cons.mpr hkeys.2
      have hrest_sks : (groupByChapterLang rest).all (fun g => decide g.2.Nodup) = true := by
        unfold groupByChapterLang at hsks
        cases hg : groupByChapterLang rest with
        | nil => rfl
        | cons g gs =>
            rcases g with ⟨⟨ch', lang'⟩, sks'⟩
            rw [hg] at hsks
            by_cases hc : (ch == ch' && lang == lang') = true
            · simp only [hc, ite_true, List.all_cons, Bool.and_eq_true, decide_eq_true_eq,
                List.nodup_cons] at hsks ⊢
              exact ⟨hsks.1.2, hsks.2⟩
            · simp only [hc, Bool.false_eq_true, ite_false, List.all_cons, Bool.and_eq_true] at hsks ⊢
              exact hsks.2
      refine List.nodup_cons.mpr ⟨?_, nodup_of_groupByChapterLang hrest_keys hrest_sks⟩
      intro hmem
      obtain ⟨sks, hgs, hsk_mem⟩ := mem_groupByChapterLang hmem
      unfold groupByChapterLang at hkeys hsks
      cases hg : groupByChapterLang rest with
      | nil => rw [hg] at hgs; cases hgs
      | cons g gs =>
          rcases g with ⟨⟨ch', lang'⟩, sks'⟩
          rw [hg] at hgs hkeys hsks
          by_cases hc : (ch == ch' && lang == lang') = true
          · simp only [hc, ite_true, List.map_cons, List.nodup_cons] at hkeys
            simp only [hc, ite_true, List.all_cons, Bool.and_eq_true, decide_eq_true_eq,
              List.nodup_cons] at hsks
            simp only [Bool.and_eq_true, beq_iff_eq, lang_beq_iff] at hc
            rcases hc with ⟨rfl, rfl⟩
            cases List.mem_cons.mp hgs with
            | inl heq =>
                cases heq
                exact hsks.1.1 hsk_mem
            | inr htail =>
                have hkmem : (ch, lang) ∈ gs.map Prod.fst :=
                  List.mem_map_of_mem (f := Prod.fst) htail
                exact hkeys.1 hkmem
          · simp only [hc, Bool.false_eq_true, ite_false, List.map_cons, List.nodup_cons] at hkeys
            have hkmem : (ch, lang) ∈ (((ch', lang'), sks') :: gs).map Prod.fst :=
              List.mem_map_of_mem (f := Prod.fst) hgs
            exact hkeys.1 hkmem

private def rowKeys : List (String × LanguageSide × String) :=
  rows.map fun r => (r.chapter, r.language, r.sectionKey)

private theorem rowKeys_groups_keys_nodup :
    ((groupByChapterLang rowKeys).map Prod.fst).Nodup := by
  decide +kernel

private theorem rowKeys_groups_sections_nodup :
    (groupByChapterLang rowKeys).all (fun g => decide g.2.Nodup) = true := by
  decide +kernel

theorem chapter_language_section_nodup :
    (rows.map fun r => (r.chapter, r.language, r.sectionKey)).Nodup :=
  nodup_of_groupByChapterLang rowKeys_groups_keys_nodup rowKeys_groups_sections_nodup

theorem all_positions_positive :
    ∀ r ∈ rows, r.position > 0 := by
  have h : rows.all (fun r => decide (r.position > 0)) = true := by decide +kernel
  intro r hr
  exact of_decide_eq_true (List.all_eq_true.mp h r hr)

theorem edition_parity :
    ∀ r ∈ rows, (r.language = .en → r.edition % 2 = 1) ∧
      (r.language = .zhHant → r.edition % 2 = 0) := by
  have h : rows.all hasValidEditionParity = true := by decide +kernel
  intro r hr
  have hp := List.all_eq_true.mp h r hr
  cases hl : r.language
  · simp only [hasValidEditionParity, hl, beq_iff_eq] at hp
    constructor
    · intro _; exact hp
    · intro hc; cases hc
  · simp only [hasValidEditionParity, hl, beq_iff_eq] at hp
    constructor
    · intro hc; cases hc
    · intro _; exact hp

theorem distinct_sections_and_both_languages :
    distinctSections.length = 127 ∧
    bothLanguagesCount = 119 ∧
    enOnlySections.length = 3 ∧
    zhOnlySections.length = 5 ∧
    2 * bothLanguagesCount + enOnlySections.length + zhOnlySections.length = rows.length := by
  decide +kernel

theorem distinct_sections_align_inventory :
    distinctSections = HKLaw.Qualifications.inventory.map (fun a => (a.chapter, a.sectionKey)) := by
  decide +kernel

theorem evidence_agrees_with_languages :
    (∀ a ∈ HKLaw.Qualifications.inventory, evidenceAgrees a = true) ∧
    (HKLaw.Qualifications.inventory.filter (fun a => a.evidence == .bothCues)).length = 119 ∧
    (HKLaw.Qualifications.inventory.filter (fun a => a.evidence == .singleCue)).length = 7 ∧
    (HKLaw.Qualifications.inventory.filter (fun a => a.evidence == .englishNoteOnly)).map
      (fun a => (a.chapter, a.sectionKey)) = [("4", "s21F")] := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · have h : HKLaw.Qualifications.inventory.all evidenceAgrees = true := by decide +kernel
    exact List.all_eq_true.mp h
  · decide +kernel
  · decide +kernel
  · decide +kernel

theorem en_only_and_zh_only_witnesses :
    enOnlySections = [("179", "s20"), ("25", "s23"), ("4", "s21F")] ∧
    zhOnlySections = [("369AM", "s83"), ("485G", "s4"), ("57", "s39"), ("89", "s19"), ("99", "s17")] ∧
    (HKLaw.Qualifications.lookup "179" "s20").map (·.evidence) = some .singleCue ∧
    (HKLaw.Qualifications.lookup "25" "s23").map (·.evidence) = some .singleCue ∧
    (HKLaw.Qualifications.lookup "4" "s21F").map (·.evidence) = some .englishNoteOnly ∧
    (HKLaw.Qualifications.lookup "369AM" "s83").map (·.evidence) = some .singleCue ∧
    (HKLaw.Qualifications.lookup "485G" "s4").map (·.evidence) = some .singleCue ∧
    (HKLaw.Qualifications.lookup "57" "s39").map (·.evidence) = some .singleCue ∧
    (HKLaw.Qualifications.lookup "89" "s19").map (·.evidence) = some .singleCue ∧
    (HKLaw.Qualifications.lookup "99" "s17").map (·.evidence) = some .singleCue := by
  decide +kernel

theorem cues_cannot_determine_qualification_review :
    ¬ ∃ f : List CueKind → HKLaw.Qualifications.Review,
      ∀ r ∈ rows, ∀ a ∈ HKLaw.Qualifications.inventory,
        r.chapter = a.chapter → r.sectionKey = a.sectionKey →
        f r.cues = HKLaw.Qualifications.review a.kind := by
  rintro ⟨f, hf⟩
  have hrow_len : rows.length = 246 := rows_length
  have hinv_len : HKLaw.Qualifications.inventory.length = 127 := HKLaw.Qualifications.reviewed.1
  have hr0 : 0 < rows.length := by rw [hrow_len]; decide
  have hr2 : 2 < rows.length := by rw [hrow_len]; decide
  have ha0 : 0 < HKLaw.Qualifications.inventory.length := by rw [hinv_len]; decide
  have ha1 : 1 < HKLaw.Qualifications.inventory.length := by rw [hinv_len]; decide
  have h1 := hf rows[0] (List.getElem_mem hr0)
                HKLaw.Qualifications.inventory[0] (List.getElem_mem ha0)
                rfl rfl
  have h2 := hf rows[2] (List.getElem_mem hr2)
                HKLaw.Qualifications.inventory[1] (List.getElem_mem ha1)
                rfl rfl
  have hneq :
      HKLaw.Qualifications.review HKLaw.Qualifications.inventory[0].kind ≠
      HKLaw.Qualifications.review HKLaw.Qualifications.inventory[1].kind := by
    simp [show HKLaw.Qualifications.inventory[0].kind = .transition from rfl,
          show HKLaw.Qualifications.inventory[1].kind = .transfer from rfl,
          HKLaw.Qualifications.review]
  exact hneq (h1.symm.trans h2)

end HKLaw.SectionCautions
