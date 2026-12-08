// Generated from shokado C headers via OPM
package shokado

import "core:c"

when ODIN_OS == .Windows {
	when #exists("lib/windows/shokado.lib") {
		foreign import lib "lib/windows/shokado.lib"
	} else {
		foreign import lib "system:shokado"
	}
} else when ODIN_OS == .Darwin {
	when #exists("lib/darwin/libshokado.a") {
		foreign import lib "lib/darwin/libshokado.a"
	} else {
		foreign import lib "system:shokado"
	}
} else {
	when #exists("lib/libshokado.a") {
		foreign import lib "lib/libshokado.a"
	} else {
		foreign import lib "system:shokado"
	}
}

SKDIROpcode :: enum c.int {
    SKD_IR_NOP = 0,
    SKD_IR_UNDEF = 1,
    SKD_IR_IADD = 2,
    SKD_IR_FADD = 3,
    SKD_IR_ISUB = 4,
    SKD_IR_FSUB = 5,
    SKD_IR_IMUL = 6,
    SKD_IR_FMUL = 7,
    SKD_IR_IDIV = 8,
    SKD_IR_UDIV = 9,
    SKD_IR_FDIV = 10,
    SKD_IR_IREM = 11,
    SKD_IR_UREM = 12,
    SKD_IR_FREM = 13,
    SKD_IR_IADDC = 14,
    SKD_IR_ISUBB = 15,
    SKD_IR_IMULE = 16,
    SKD_IR_UMULE = 17,
    SKD_IR_IADDSAT = 18,
    SKD_IR_UADDSAT = 19,
    SKD_IR_ISUBSAT = 20,
    SKD_IR_USUBSAT = 21,
    SKD_IR_IMADSAT = 22,
    SKD_IR_UMADSAT = 23,
    SKD_IR_IABSDIFF = 24,
    SKD_IR_UABSDIFF = 25,
    SKD_IR_IHADD = 26,
    SKD_IR_UHADD = 27,
    SKD_IR_IRHADD = 28,
    SKD_IR_URHADD = 29,
    SKD_IR_IMULHI = 30,
    SKD_IR_UMULHI = 31,
    SKD_IR_IMADHI = 32,
    SKD_IR_UMADHI = 33,
    SKD_IR_IMUL24 = 34,
    SKD_IR_UMUL24 = 35,
    SKD_IR_IMAD24 = 36,
    SKD_IR_UMAD24 = 37,
    SKD_IR_IMAD = 38,
    SKD_IR_INEG = 39,
    SKD_IR_FNEG = 40,
    SKD_IR_IMIN = 41,
    SKD_IR_UMIN = 42,
    SKD_IR_FMIN = 43,
    SKD_IR_IMAX = 44,
    SKD_IR_UMAX = 45,
    SKD_IR_FMAX = 46,
    SKD_IR_IMIN3 = 47,
    SKD_IR_UMIN3 = 48,
    SKD_IR_FMIN3 = 49,
    SKD_IR_IMAX3 = 50,
    SKD_IR_UMAX3 = 51,
    SKD_IR_FMAX3 = 52,
    SKD_IR_IMED3 = 53,
    SKD_IR_UMED3 = 54,
    SKD_IR_FMED3 = 55,
    SKD_IR_FABS = 56,
    SKD_IR_FSIGN = 57,
    SKD_IR_FFLOOR = 58,
    SKD_IR_FTRUNC = 59,
    SKD_IR_IABS = 60,
    SKD_IR_FCANONICALIZE = 61,
    SKD_IR_FMA = 62,
    SKD_IR_FROUND = 63,
    SKD_IR_FCEIL = 64,
    SKD_IR_FFRACT = 65,
    SKD_IR_ISIGN = 66,
    SKD_IR_FRADIANS = 67,
    SKD_IR_FDEGREES = 68,
    SKD_IR_FSIN = 69,
    SKD_IR_FCOS = 70,
    SKD_IR_FTAN = 71,
    SKD_IR_FASIN = 72,
    SKD_IR_FACOS = 73,
    SKD_IR_FATAN = 74,
    SKD_IR_FSINH = 75,
    SKD_IR_FCOSH = 76,
    SKD_IR_FTANH = 77,
    SKD_IR_FASINH = 78,
    SKD_IR_FACOSH = 79,
    SKD_IR_FATANH = 80,
    SKD_IR_FATAN2 = 81,
    SKD_IR_FSINPI = 82,
    SKD_IR_FCOSPI = 83,
    SKD_IR_FTANPI = 84,
    SKD_IR_FSINCOS = 85,
    SKD_IR_FPOW = 86,
    SKD_IR_FEXP = 87,
    SKD_IR_FLOG = 88,
    SKD_IR_FEXP2 = 89,
    SKD_IR_FLOG2 = 90,
    SKD_IR_FEXP10 = 91,
    SKD_IR_FLOG10 = 92,
    SKD_IR_FSQRT = 93,
    SKD_IR_FRSQRT = 94,
    SKD_IR_FCLAMP = 95,
    SKD_IR_UCLAMP = 96,
    SKD_IR_ICLAMP = 97,
    SKD_IR_FSATURATE = 98,
    SKD_IR_FMIX = 99,
    SKD_IR_FSTEP = 100,
    SKD_IR_FSMOOTHSTEP = 101,
    SKD_IR_FMODF = 102,
    SKD_IR_FFREXP = 103,
    SKD_IR_FLDEXP = 104,
    SKD_IR_FNEXTAFTER = 105,
    SKD_IR_FLENGTH = 106,
    SKD_IR_FDIST = 107,
    SKD_IR_FNORMALIZE = 108,
    SKD_IR_FFACEFORWARD = 109,
    SKD_IR_FREFLECT = 110,
    SKD_IR_FREFRACT = 111,
    SKD_IR_MFDET = 112,
    SKD_IR_MFINV = 113,
    SKD_IR_ILSB = 114,
    SKD_IR_IMSB = 115,
    SKD_IR_UMSB = 116,
    SKD_IR_BCOUNT = 117,
    SKD_IR_BREV = 118,
    SKD_IR_ICLZ = 119,
    SKD_IR_ICTZ = 120,
    SKD_IR_PACKSNORM4X8 = 121,
    SKD_IR_PACKUNORM4X8 = 122,
    SKD_IR_PACKSNORM2X16 = 123,
    SKD_IR_PACKUNORM2X16 = 124,
    SKD_IR_PACKHALF2X16 = 125,
    SKD_IR_UNPACKSNORM4X8 = 126,
    SKD_IR_UNPACKUNORM4X8 = 127,
    SKD_IR_UNPACKSNORM2X16 = 128,
    SKD_IR_UNPACKUNORM2X16 = 129,
    SKD_IR_UNPACKHALF2X16 = 130,
    SKD_IR_PACKUNORM10A2 = 131,
    SKD_IR_PACKSNORM10A2 = 132,
    SKD_IR_PACKUNORM565 = 133,
    SKD_IR_PACKSRGB4X8 = 134,
    SKD_IR_UNPACKUNORM10A2 = 135,
    SKD_IR_UNPACKSNORM10A2 = 136,
    SKD_IR_UNPACKUNORM565 = 137,
    SKD_IR_UNPACKSRGB4X8 = 138,
    SKD_IR_PACK8 = 139,
    SKD_IR_PACKCLAMPU8 = 140,
    SKD_IR_PACKCLAMPS8 = 141,
    SKD_IR_UNPACKU8 = 142,
    SKD_IR_UNPACKS8 = 143,
    SKD_IR_PACKHALF = 144,
    SKD_IR_UNPACKHALF = 145,
    SKD_IR_IPOWI_VIRT = 146,
    SKD_IR_FPOWI_VIRT = 147,
    SKD_IR_IDOT = 148,
    SKD_IR_FDOT = 149,
    SKD_IR_DOT4ADDI8 = 150,
    SKD_IR_DOT4ADDU8 = 151,
    SKD_IR_FDOT2ADD = 152,
    SKD_IR_MSAD = 153,
    SKD_IR_FCROSS = 154,
    SKD_IR_MFMUL = 155,
    SKD_IR_MTRANSPOSE = 156,
    SKD_IR_DPDX = 157,
    SKD_IR_DPDY = 158,
    SKD_IR_DPDXFINE = 159,
    SKD_IR_DPDYFINE = 160,
    SKD_IR_DPDXCOARSE = 161,
    SKD_IR_DPDYCOARSE = 162,
    SKD_IR_FWIDTHFINE = 163,
    SKD_IR_FWIDTHCOARSE = 164,
    SKD_IR_FWIDTH = 165,
    SKD_IR_ISNAN = 166,
    SKD_IR_ISINF = 167,
    SKD_IR_ISFINITE = 168,
    SKD_IR_ISNORMAL = 169,
    SKD_IR_BAND = 170,
    SKD_IR_BOR = 171,
    SKD_IR_BXOR = 172,
    SKD_IR_BNOT = 173,
    SKD_IR_ISHL = 174,
    SKD_IR_ISHR = 175,
    SKD_IR_USHR = 176,
    SKD_IR_IROTATE = 177,
    SKD_IR_BFI = 178,
    SKD_IR_IBFE = 179,
    SKD_IR_UBFE = 180,
    SKD_IR_IEQ = 181,
    SKD_IR_FEQ = 182,
    SKD_IR_BEQ = 183,
    SKD_IR_INE = 184,
    SKD_IR_FNE = 185,
    SKD_IR_BNE = 186,
    SKD_IR_ILT = 187,
    SKD_IR_ULT = 188,
    SKD_IR_FLT = 189,
    SKD_IR_ILEQ = 190,
    SKD_IR_ULEQ = 191,
    SKD_IR_FLEQ = 192,
    SKD_IR_IGT = 193,
    SKD_IR_UGT = 194,
    SKD_IR_FGT = 195,
    SKD_IR_IGEQ = 196,
    SKD_IR_UGEQ = 197,
    SKD_IR_FGEQ = 198,
    SKD_IR_LAND = 199,
    SKD_IR_LOR = 200,
    SKD_IR_LNOT = 201,
    SKD_IR_ANY = 202,
    SKD_IR_ALL = 203,
    SKD_IR_SELECT = 204,
    SKD_IR_CONVERT = 205,
    SKD_IR_BITCAST = 206,
    SKD_IR_CONSTRUCT = 207,
    SKD_IR_EXTRACT = 208,
    SKD_IR_INSERT = 209,
    SKD_IR_SHUFFLE = 210,
    SKD_IR_ALLOCA = 211,
    SKD_IR_GLOBAL = 212,
    SKD_IR_INPUT = 213,
    SKD_IR_ACCESS = 214,
    SKD_IR_LOAD = 215,
    SKD_IR_STORE = 216,
    SKD_IR_IMGLOAD = 217,
    SKD_IR_IMGSTORE = 218,
    SKD_IR_LAYER = 219,
    SKD_IR_SAMPLED = 220,
    SKD_IR_MEMBER_VIRT = 221,
    SKD_IR_RANK_VIRT = 222,
    SKD_IR_SAMPLE = 223,
    SKD_IR_SAMPLELOD = 224,
    SKD_IR_GATHER = 225,
    SKD_IR_QUERYLOD = 226,
    SKD_IR_FILOGB = 227,
    SKD_IR_SPARSESAMPLE = 228,
    SKD_IR_SPARSESAMPLELOD = 229,
    SKD_IR_SPARSEGATHER = 230,
    SKD_IR_SAMPLECMP = 231,
    SKD_IR_SAMPLECMPLOD = 232,
    SKD_IR_GATHERCMP = 233,
    SKD_IR_SPARSESAMPLECMP = 234,
    SKD_IR_SPARSESAMPLECMPLOD = 235,
    SKD_IR_SPARSEGATHERCMP = 236,
    SKD_IR_QUERYSIZE = 237,
    SKD_IR_QUERYLEVELS = 238,
    SKD_IR_QUERYSAMPLES = 239,
    SKD_IR_DEMOTE = 240,
    SKD_IR_BARRIER = 241,
    SKD_IR_FENCE = 242,
    SKD_IR_TEXEL = 243,
    SKD_IR_ATOMICLOAD = 244,
    SKD_IR_ATOMICSTORE = 245,
    SKD_IR_ATOMICXCHG = 246,
    SKD_IR_ATOMICCMPXCHG = 247,
    SKD_IR_ATOMICIADD = 248,
    SKD_IR_ATOMICISUB = 249,
    SKD_IR_ATOMICIMIN = 250,
    SKD_IR_ATOMICUMIN = 251,
    SKD_IR_ATOMICIMAX = 252,
    SKD_IR_ATOMICUMAX = 253,
    SKD_IR_ATOMICBAND = 254,
    SKD_IR_ATOMICBOR = 255,
    SKD_IR_ATOMICBXOR = 256,
    SKD_IR_ATOMICFADD = 257,
    SKD_IR_ATOMICFMIN = 258,
    SKD_IR_ATOMICFMAX = 259,
    SKD_IR_SIMDELECT = 260,
    SKD_IR_SIMDALL = 261,
    SKD_IR_SIMDANY = 262,
    SKD_IR_SIMDIALLEQUAL = 263,
    SKD_IR_SIMDFALLEQUAL = 264,
    SKD_IR_SIMDBALLEQUAL = 265,
    SKD_IR_SIMDBALLOT = 266,
    SKD_IR_SIMDINVERSEBALLOT = 267,
    SKD_IR_SIMDBALLOTBIT = 268,
    SKD_IR_SIMDBALLOTCOUNT = 269,
    SKD_IR_SIMDBALLOTLSB = 270,
    SKD_IR_SIMDBALLOTMSB = 271,
    SKD_IR_SIMDBROADCAST = 272,
    SKD_IR_SIMDBROADCASTFIRST = 273,
    SKD_IR_SIMDSHUFFLE = 274,
    SKD_IR_SIMDSHUFFLEXOR = 275,
    SKD_IR_SIMDSHUFFLEUP = 276,
    SKD_IR_SIMDSHUFFLEDOWN = 277,
    SKD_IR_SIMDROTATE = 278,
    SKD_IR_SIMDIADD = 279,
    SKD_IR_SIMDFADD = 280,
    SKD_IR_SIMDIMUL = 281,
    SKD_IR_SIMDFMUL = 282,
    SKD_IR_SIMDIMIN = 283,
    SKD_IR_SIMDUMIN = 284,
    SKD_IR_SIMDFMIN = 285,
    SKD_IR_SIMDIMAX = 286,
    SKD_IR_SIMDUMAX = 287,
    SKD_IR_SIMDFMAX = 288,
    SKD_IR_SIMDBAND = 289,
    SKD_IR_SIMDBOR = 290,
    SKD_IR_SIMDBXOR = 291,
    SKD_IR_SIMDLAND = 292,
    SKD_IR_SIMDLOR = 293,
    SKD_IR_SIMDBNE = 294,
    SKD_IR_QUADBROADCAST = 295,
    SKD_IR_QUADSWAP = 296,
    SKD_IR_NURI = 297,
    SKD_IR_ISHELPERLANE = 298,
    SKD_IR_SLOT = 299,
    SKD_IR_CALL = 300,
    SKD_IR_PHI = 301,
    SKD_IR_CALL_CONST = 302,
    SKD_IR_PICK_CONST = 303,
    SKD_IR_IF = 304,
    SKD_IR_IF_CONST = 305,
    SKD_IR_LOOP_CONST = 306,
    SKD_IR_IV_CONST = 307,
    SKD_IR_LATCH_CONST = 308,
    SKD_IR_LOOP = 309,
    SKD_IR_YIELD = 310,
    SKD_IR_BR = 311,
    SKD_IR_BREAK = 312,
    SKD_IR_CONTINUE = 313,
    SKD_IR_RETURN = 314,
    SKD_IR_KILL = 315,
    SKD_IR_OPCODE_COUNT = 316,
}

SKDIRIntrinsic :: enum c.int {
    SKD_IR_INTRINSIC_NONE = 0,
    SKD_IR_INTRINSIC_SIZE_OF = 1,
    SKD_IR_INTRINSIC_ALIGN_OF = 2,
    SKD_IR_INTRINSIC_COUNT_OF = 3,
    SKD_IR_INTRINSIC_COUNT = 4,
}

SKDIREffect :: enum c.int {
    SKD_IR_EFFECT_PURE = 0,
    SKD_IR_EFFECT_CONVERGENT = 1,
    SKD_IR_EFFECT_IMPURE = 2,
    SKD_IR_EFFECT_DERIVATIVE = 3,
}

SKDIRPhase :: enum c.int {
    SKD_IR_PHASE_REAL = 0,
    SKD_IR_PHASE_CONST = 1,
    SKD_IR_PHASE_VIRT = 2,
}

SKDIRDemand :: enum c.int {
    SKD_IR_DEMAND_ALL = 0,
    SKD_IR_DEMAND_PASS = 1,
    SKD_IR_DEMAND_SELECT = 2,
    SKD_IR_DEMAND_INDEX = 3,
    SKD_IR_DEMAND_BAND = 4,
    SKD_IR_DEMAND_BOR = 5,
    SKD_IR_DEMAND_BXOR = 6,
    SKD_IR_DEMAND_LOW = 7,
    SKD_IR_DEMAND_IMUL = 8,
    SKD_IR_DEMAND_ISHL = 9,
    SKD_IR_DEMAND_USHR = 10,
    SKD_IR_DEMAND_ISHR = 11,
    SKD_IR_DEMAND_IROTATE = 12,
    SKD_IR_DEMAND_BREV = 13,
    SKD_IR_DEMAND_BFI = 14,
    SKD_IR_DEMAND_IBFE = 15,
    SKD_IR_DEMAND_UBFE = 16,
    SKD_IR_DEMAND_ILT = 17,
    SKD_IR_DEMAND_ILEQ = 18,
    SKD_IR_DEMAND_ULT = 19,
    SKD_IR_DEMAND_ULEQ = 20,
    SKD_IR_DEMAND_BITCAST = 21,
    SKD_IR_DEMAND_CONVERT = 22,
    SKD_IR_DEMAND_CANON = 23,
}

SKDIRTyping :: enum c.int {
    SKD_IR_TYPING_ANY = 0,
    SKD_IR_TYPING_CONTROL = 1,
    SKD_IR_TYPING_SAME = 2,
    SKD_IR_TYPING_SAME_W32 = 3,
    SKD_IR_TYPING_SAME_MATRIX = 4,
    SKD_IR_TYPING_SAME_SPLAT = 5,
    SKD_IR_TYPING_BFE = 6,
    SKD_IR_TYPING_BFI = 7,
    SKD_IR_TYPING_COMPARE = 8,
    SKD_IR_TYPING_CLASSIFY = 9,
    SKD_IR_TYPING_NURI = 10,
    SKD_IR_TYPING_INDUCTION = 11,
    SKD_IR_TYPING_LATCH = 12,
    SKD_IR_TYPING_POWER = 13,
    SKD_IR_TYPING_DOT = 14,
    SKD_IR_TYPING_CROSS = 15,
    SKD_IR_TYPING_PRODUCT = 16,
    SKD_IR_TYPING_TRANSPOSE = 17,
    SKD_IR_TYPING_MEMBER = 18,
    SKD_IR_TYPING_RANK = 19,
    SKD_IR_TYPING_REDUCE = 20,
    SKD_IR_TYPING_SELECT = 21,
    SKD_IR_TYPING_CONVERT = 22,
    SKD_IR_TYPING_BITCAST = 23,
    SKD_IR_TYPING_CONSTRUCT = 24,
    SKD_IR_TYPING_EXTRACT = 25,
    SKD_IR_TYPING_INSERT = 26,
    SKD_IR_TYPING_SHUFFLE = 27,
    SKD_IR_TYPING_ALLOCA = 28,
    SKD_IR_TYPING_GLOBAL = 29,
    SKD_IR_TYPING_ACCESS = 30,
    SKD_IR_TYPING_LOAD = 31,
    SKD_IR_TYPING_STORE = 32,
    SKD_IR_TYPING_TEXEL = 33,
    SKD_IR_TYPING_IMGLOAD = 34,
    SKD_IR_TYPING_IMGSTORE = 35,
    SKD_IR_TYPING_INPUT = 36,
    SKD_IR_TYPING_LAYER = 37,
    SKD_IR_TYPING_SAMPLED = 38,
    SKD_IR_TYPING_SLOT = 39,
    SKD_IR_TYPING_SAMPLE = 40,
    SKD_IR_TYPING_QUERYLOD = 41,
    SKD_IR_TYPING_QUERY = 42,
    SKD_IR_TYPING_CALL = 43,
    SKD_IR_TYPING_CALL_CONST = 44,
    SKD_IR_TYPING_PICK = 45,
    SKD_IR_TYPING_ABSDIFF = 46,
    SKD_IR_TYPING_DETERMINANT = 47,
    SKD_IR_TYPING_INVERSE = 48,
    SKD_IR_TYPING_ILOGB = 49,
    SKD_IR_TYPING_LDEXP = 50,
    SKD_IR_TYPING_LENGTH = 51,
    SKD_IR_TYPING_DISTANCE = 52,
    SKD_IR_TYPING_REFRACT = 53,
    SKD_IR_TYPING_PACK2 = 54,
    SKD_IR_TYPING_PACK3 = 55,
    SKD_IR_TYPING_PACK4 = 56,
    SKD_IR_TYPING_UNPACK2 = 57,
    SKD_IR_TYPING_UNPACK3 = 58,
    SKD_IR_TYPING_UNPACK4 = 59,
    SKD_IR_TYPING_PACKHALF = 60,
    SKD_IR_TYPING_UNPACKHALF = 61,
    SKD_IR_TYPING_DOT4ADD = 62,
    SKD_IR_TYPING_DOT2ADD = 63,
    SKD_IR_TYPING_FREXP = 64,
    SKD_IR_TYPING_ELECT = 65,
    SKD_IR_TYPING_ALLEQUAL = 66,
    SKD_IR_TYPING_BALLOT = 67,
    SKD_IR_TYPING_BALLOTBIT = 68,
    SKD_IR_TYPING_BALLOTCOUNT = 69,
    SKD_IR_TYPING_BROADCASTFIRST = 70,
    SKD_IR_TYPING_BROADCAST = 71,
    SKD_IR_TYPING_RETURN = 72,
    SKD_IR_TYPING_PHI = 73,
    SKD_IR_TYPING_BRANCH = 74,
    SKD_IR_TYPING_ATOMIC = 75,
    SKD_IR_TYPING_COUNT = 76,
}

SKDIRArgKind :: enum c.int {
    SKD_IR_ARG_VALUE = 0,
    SKD_IR_ARG_FIELD = 1,
    SKD_IR_ARG_MASK = 2,
    SKD_IR_ARG_TYPE = 3,
}

SKDIRScope :: enum c.int {
    SKD_IR_SCOPE_DISPATCH = 0,
    SKD_IR_SCOPE_WORKGROUP = 1,
    SKD_IR_SCOPE_SIMDGROUP = 2,
    SKD_IR_SCOPE_THREAD = 3,
}

SKDIRFastBit :: enum c.int {
    SKD_IR_FAST_BIT_ALLOWREASSOC = 0,
    SKD_IR_FAST_BIT_ALLOWCONTRACT = 1,
    SKD_IR_FAST_BIT_ALLOWTRANSFORM = 2,
    SKD_IR_FAST_BIT_NONANS = 3,
    SKD_IR_FAST_BIT_NOINFS = 4,
    SKD_IR_FAST_BIT_NOSIGNEDZERO = 5,
    SKD_IR_FAST_COUNT = 6,
}

SKDIRFast :: enum c.int {
    SKD_IR_FAST_ALLOWREASSOC = 1,
    SKD_IR_FAST_ALLOWCONTRACT = 2,
    SKD_IR_FAST_ALLOWTRANSFORM = 4,
    SKD_IR_FAST_NONANS = 8,
    SKD_IR_FAST_NOINFS = 16,
    SKD_IR_FAST_NOSIGNEDZERO = 32,
    SKD_IR_FAST_NONE = 0,
}

SKDIRSample :: enum c.int {
    SKD_IR_SAMPLE_COMPARED = 0,
    SKD_IR_SAMPLE_FETCHED = 1,
}

SKDIRStage :: enum c.int {
    SKD_IR_STAGE_NONE = 0,
    SKD_IR_STAGE_VERTEX = 1,
    SKD_IR_STAGE_FRAGMENT = 2,
    SKD_IR_STAGE_COMPUTE = 3,
    SKD_IR_STAGE_COUNT = 4,
}

SKDIRContext :: enum c.int {
    SKD_IR_CONTEXT_VERTEXID = 0,
    SKD_IR_CONTEXT_INSTANCEID = 1,
    SKD_IR_CONTEXT_BASEVERTEX = 2,
    SKD_IR_CONTEXT_BASEINSTANCE = 3,
    SKD_IR_CONTEXT_DRAWVERTEXID = 4,
    SKD_IR_CONTEXT_DRAWINSTANCEID = 5,
    SKD_IR_CONTEXT_FRAGCOORD = 6,
    SKD_IR_CONTEXT_FRONTFACING = 7,
    SKD_IR_CONTEXT_POINTCOORD = 8,
    SKD_IR_CONTEXT_PRIMITIVEID = 9,
    SKD_IR_CONTEXT_VIEWPORTID = 10,
    SKD_IR_CONTEXT_SAMPLEID = 11,
    SKD_IR_CONTEXT_SAMPLEMASK = 12,
    SKD_IR_CONTEXT_DISPATCHTHREADID = 13,
    SKD_IR_CONTEXT_WORKGROUPTHREADID = 14,
    SKD_IR_CONTEXT_WORKGROUPTHREADINDEX = 15,
    SKD_IR_CONTEXT_WORKGROUPID = 16,
    SKD_IR_CONTEXT_WORKGROUPCOUNT = 17,
    SKD_IR_CONTEXT_WORKGROUPSIZE = 18,
    SKD_IR_CONTEXT_LANEID = 19,
    SKD_IR_CONTEXT_SIMDGROUPSIZE = 20,
    SKD_IR_CONTEXT_SIMDGROUPID = 21,
    SKD_IR_CONTEXT_SIMDGROUPCOUNT = 22,
    SKD_IR_CONTEXT_SIMDGROUPEQMASK = 23,
    SKD_IR_CONTEXT_SIMDGROUPGEMASK = 24,
    SKD_IR_CONTEXT_SIMDGROUPGTMASK = 25,
    SKD_IR_CONTEXT_SIMDGROUPLEMASK = 26,
    SKD_IR_CONTEXT_SIMDGROUPLTMASK = 27,
    SKD_IR_CONTEXT_COUNT = 28,
}

SKDIRBuiltin :: enum c.int {
    SKD_IR_BUILTIN_POSITION = 0,
    SKD_IR_BUILTIN_POINTSIZE = 1,
    SKD_IR_BUILTIN_CLIPDISTANCE = 2,
    SKD_IR_BUILTIN_CULLDISTANCE = 3,
    SKD_IR_BUILTIN_VIEWPORTID = 4,
    SKD_IR_BUILTIN_LAYER = 5,
    SKD_IR_BUILTIN_DEPTH = 6,
    SKD_IR_BUILTIN_SAMPLEMASK = 7,
    SKD_IR_BUILTIN_COUNT = 8,
}

SKDIRBind :: enum c.int {
    SKD_IR_BIND_NONE = 0,
    SKD_IR_BIND_ATTRIBUTE = 1,
    SKD_IR_BIND_LOCATION = 2,
    SKD_IR_BIND_COLOR = 3,
    SKD_IR_BIND_STORAGE = 4,
    SKD_IR_BIND_CONSTANT = 5,
    SKD_IR_BIND_IMAGE = 6,
    SKD_IR_BIND_TEXTURE = 7,
    SKD_IR_BIND_SAMPLER = 8,
    SKD_IR_BIND_IMMEDIATE = 9,
    SKD_IR_BIND_BUILTIN = 10,
    SKD_IR_BIND_HEAP = 11,
    SKD_IR_BIND_CONTEXT = 12,
    SKD_IR_BIND_COUNT = 13,
}

SKDIRSet :: enum c.int {
    SKD_IR_SET_BUFFERS = 0,
    SKD_IR_SET_TEXTURES = 1,
    SKD_IR_SET_SAMPLERS = 2,
    SKD_IR_SET_IMMEDIATES = 3,
    SKD_IR_SET_NONE = 4,
}

SKDIRHandle :: enum c.int {
    SKD_IR_HANDLE_NONE = 0,
    SKD_IR_HANDLE_BOUND = 1,
    SKD_IR_HANDLE_IMPLICIT = 2,
    SKD_IR_HANDLE_EXPLICIT = 3,
    SKD_IR_HANDLE_MIXED = 4,
}

SKDIRInterpolate :: enum c.int {
    SKD_IR_INTERPOLATE_SMOOTH = 0,
    SKD_IR_INTERPOLATE_FLAT = 1,
    SKD_IR_INTERPOLATE_NO_PERSPECTIVE = 2,
    SKD_IR_INTERPOLATE_COUNT = 3,
}

SKDIRSampling :: enum c.int {
    SKD_IR_SAMPLING_CENTER = 0,
    SKD_IR_SAMPLING_CENTROID = 1,
    SKD_IR_SAMPLING_SAMPLE = 2,
    SKD_IR_SAMPLING_COUNT = 3,
}

SKDIRSemantics :: enum c.int {
    SKD_IR_SEMANTICS_ACQUIRE = 2,
    SKD_IR_SEMANTICS_RELEASE = 4,
    SKD_IR_SEMANTICS_ACQUIRE_RELEASE = 8,
    SKD_IR_SEMANTICS_STORAGE = 64,
    SKD_IR_SEMANTICS_WORKGROUP = 256,
    SKD_IR_SEMANTICS_IMAGE = 2048,
    SKD_IR_SEMANTICS_ACQUIRES = 10,
    SKD_IR_SEMANTICS_RELEASES = 12,
    SKD_IR_SEMANTICS_ORDERS = 14,
    SKD_IR_SEMANTICS_MEMORY = 2368,
}

SKDIRWord :: enum c.int {
    SKD_IR_WORD_VALUE = 0,
    SKD_IR_WORD_LITERAL = 1,
    SKD_IR_WORD_BLOCK = 2,
    SKD_IR_WORD_TARGET = 3,
    SKD_IR_WORD_EDGE = 4,
    SKD_IR_WORD_OPERATOR = 5,
    SKD_IR_WORD_IMAGE = 6,
    SKD_IR_WORD_GLOBAL = 7,
    SKD_IR_WORD_FUNCTION = 8,
    SKD_IR_WORD_CALLEE = 9,
    SKD_IR_WORD_NAMED = 10,
    SKD_IR_WORD_CONTEXT = 11,
    SKD_IR_WORD_EXECUTION = 12,
    SKD_IR_WORD_SCOPE = 13,
    SKD_IR_WORD_SCAN = 14,
    SKD_IR_WORD_DIRECTION = 15,
    SKD_IR_WORD_CLUSTER = 16,
    SKD_IR_WORD_ORDER = 17,
    SKD_IR_WORD_LOAD_ORDER = 18,
    SKD_IR_WORD_STORE_ORDER = 19,
    SKD_IR_WORD_FENCE_ORDER = 20,
    SKD_IR_WORD_COUNT = 21,
}

SKDIRScan :: enum c.int {
    SKD_IR_SCAN_REDUCE = 0,
    SKD_IR_SCAN_INCLUSIVE = 1,
    SKD_IR_SCAN_EXCLUSIVE = 2,
}

SKDIRDirection :: enum c.int {
    SKD_IR_DIRECTION_HORIZONTAL = 0,
    SKD_IR_DIRECTION_VERTICAL = 1,
    SKD_IR_DIRECTION_DIAGONAL = 2,
}

SKDIRMode :: enum c.int {
    SKD_IR_MODE_EARLY_DEPTH = 0,
    SKD_IR_MODE_DEPTH_GREATER = 1,
    SKD_IR_MODE_DEPTH_LESS = 2,
}

SKDIRDepth :: enum c.int {
    SKD_IR_DEPTH_ANY = 0,
    SKD_IR_DEPTH_GREATER = 1,
    SKD_IR_DEPTH_LESS = 2,
    SKD_IR_DEPTH_COUNT = 3,
}

SKDIRInline :: enum c.int {
    SKD_IR_INLINE_AUTO = 0,
    SKD_IR_INLINE_NEVER = 1,
    SKD_IR_INLINE_ALWAYS = 2,
    SKD_IR_INLINE_COUNT = 3,
}

SKDIRLinkage :: enum c.int {
    SKD_IR_LINKAGE_INTERNAL = 0,
    SKD_IR_LINKAGE_EXPORT = 1,
    SKD_IR_LINKAGE_IMPORT = 2,
}

SKDIRStorage :: enum c.int {
    SKD_IR_STORAGE_CONSTANT = 0,
    SKD_IR_STORAGE_WORKGROUP = 1,
    SKD_IR_STORAGE_BOUND = 2,
}

SKDIRFormat :: enum c.int {
    SKD_IR_FORMAT_NONE = 0,
    SKD_IR_FORMAT_RGBA_F32 = 1,
    SKD_IR_FORMAT_RGBA_F16 = 2,
    SKD_IR_FORMAT_R_F32 = 3,
    SKD_IR_FORMAT_RGBA_UNORM8 = 4,
    SKD_IR_FORMAT_RGBA_SNORM8 = 5,
    SKD_IR_FORMAT_RG_F32 = 6,
    SKD_IR_FORMAT_RG_F16 = 7,
    SKD_IR_FORMAT_R11G11B10 = 8,
    SKD_IR_FORMAT_R_F16 = 9,
    SKD_IR_FORMAT_RGBA_UNORM16 = 10,
    SKD_IR_FORMAT_RGB10A2 = 11,
    SKD_IR_FORMAT_RG_UNORM16 = 12,
    SKD_IR_FORMAT_RG_UNORM8 = 13,
    SKD_IR_FORMAT_R_UNORM16 = 14,
    SKD_IR_FORMAT_R_UNORM8 = 15,
    SKD_IR_FORMAT_RGBA_SNORM16 = 16,
    SKD_IR_FORMAT_RG_SNORM16 = 17,
    SKD_IR_FORMAT_RG_SNORM8 = 18,
    SKD_IR_FORMAT_R_SNORM16 = 19,
    SKD_IR_FORMAT_R_SNORM8 = 20,
    SKD_IR_FORMAT_RGBA_I32 = 21,
    SKD_IR_FORMAT_RGBA_I16 = 22,
    SKD_IR_FORMAT_RGBA_I8 = 23,
    SKD_IR_FORMAT_R_I32 = 24,
    SKD_IR_FORMAT_RG_I32 = 25,
    SKD_IR_FORMAT_RG_I16 = 26,
    SKD_IR_FORMAT_RG_I8 = 27,
    SKD_IR_FORMAT_R_I16 = 28,
    SKD_IR_FORMAT_R_I8 = 29,
    SKD_IR_FORMAT_RGBA_U32 = 30,
    SKD_IR_FORMAT_RGBA_U16 = 31,
    SKD_IR_FORMAT_RGBA_U8 = 32,
    SKD_IR_FORMAT_R_U32 = 33,
    SKD_IR_FORMAT_RGB10A2UI = 34,
    SKD_IR_FORMAT_RG_U32 = 35,
    SKD_IR_FORMAT_RG_U16 = 36,
    SKD_IR_FORMAT_RG_U8 = 37,
    SKD_IR_FORMAT_R_U16 = 38,
    SKD_IR_FORMAT_R_U8 = 39,
    SKD_IR_FORMAT_COUNT = 40,
}

SKDIRFormatAPI :: enum c.int {
    SKD_IR_FORMAT_GLSL = 0,
    SKD_IR_FORMAT_ES = 1,
    SKD_IR_FORMAT_SPIRV = 2,
    SKD_IR_FORMAT_AIR = 3,
    SKD_IR_FORMAT_DXIL = 4,
    SKD_IR_FORMAT_NO_ES = 29,
    SKD_IR_FORMAT_ALL = 31,
}

SKDIRImageOperand :: enum c.int {
    SKD_IR_IMAGE_BIAS = 1,
    SKD_IR_IMAGE_LEVEL = 2,
    SKD_IR_IMAGE_GRAD = 4,
    SKD_IR_IMAGE_OFFSET = 8,
    SKD_IR_IMAGE_OFFSETS = 32,
    SKD_IR_IMAGE_CLAMP = 128,
}

SKDIRSymbolKind :: enum c.int {
    SKD_IR_SYMBOL_FUNCTION = 0,
    SKD_IR_SYMBOL_TEMPLATE = 1,
    SKD_IR_SYMBOL_GLOBAL = 2,
    SKD_IR_SYMBOL_ALIAS = 3,
    SKD_IR_SYMBOL_COUNT = 4,
}

SKDIRPassEffect :: enum c.int {
    SKD_IR_PASS_EFFECT_CONVERGENT = 1,
    SKD_IR_PASS_EFFECT_IMPURE = 2,
    SKD_IR_PASS_EFFECT_READS = 3,
    SKD_IR_PASS_EFFECT_DEMOTES = 4,
    SKD_IR_PASS_EFFECT_WRITES = 5,
    SKD_IR_PASS_EFFECT_KILLS = 6,
    SKD_IR_PASS_EFFECT_HELPER = 7,
    SKD_IR_PASS_EFFECT_GROUP_ID = 8,
    SKD_IR_PASS_EFFECT_GROUP_COUNT = 9,
}

SKDIRSummaryFlag :: enum c.int {
    SKD_IR_SUMMARY_CONST_OPS = 1,
    SKD_IR_SUMMARY_RETURNS = 2,
}

SKDIRImms :: distinct SKDLanes

SKDIRVisit :: #type proc "c" (arg0: rawptr, arg1: ^SKDIRInst) -> SKDBool

SKDIRLocateFn :: #type proc "c" (arg0: rawptr, arg1: SKDLocation) -> SKDDiagnostic

SKDIRValue :: distinct SKDUint32

SKDIRTypeOf :: #type proc "c" (arg0: rawptr, arg1: SKDIRValue) -> ^SKDType

SKDIRRemapFn :: #type proc "c" (arg0: rawptr, arg1: SKDIRSymbolKind, arg2: SKDUint32) -> SKDUint32

SKDIRFlowTransfer :: #type proc "c" (arg0: ^SKDIRFlow, arg1: SKDUint32)

SKDIROperandType :: struct {
    type: ^SKDType,
    value: SKDUint64,
    literal: SKDBool,
}

SKDIRInstTypes :: struct {
    operands: ^SKDIROperandType,
    results: ^^SKDType,
    named: ^SKDType,
    opcode: SKDUint32,
    count: SKDLength,
    n_results: SKDLength,
}

SKDIRArgOperand :: struct {
    kind: SKDIRArgKind,
    param: SKDUint32,
    field: SKDUint32,
    mask: SKDUint32,
}

SKDIROpcodeRow :: struct {
    name: SKDString,
    commutes: SKDBool,
    effect: SKDUint8,
    op: SKDOperator,
    results: SKDUint8,
    least: SKDUint8,
    most: SKDUint8,
    typing: SKDUint8,
    kinds: SKDUint8,
    fixed: SKDUint8,
    phase: SKDIRPhase,
    demand: SKDUint8,
    dense: SKDUint16,
    uncompared: SKDUint16,
    scope: SKDIRScope,
    stages: SKDUint8,
    image: SKDUint8,
    decided: SKDUint8,
}

SKDIRContextRow :: struct {
    name: SKDString,
    type: SKDString,
    stages: SKDUint8,
}

SKDIRBuiltinRow :: struct {
    name: SKDString,
    type: SKDString,
    length: SKDUint32,
    stages: SKDUint8,
}

SKDIRBindRow :: struct {
    name: SKDString,
    inputs: SKDUint8,
    outputs: SKDUint8,
    set: SKDIRSet,
    space: SKDSpace,
    layout: SKDLayoutRule,
}

SKDIRFormatRow :: struct {
    name: SKDString,
    kind: SKDScalarKind,
    extended: SKDBool,
    apis: SKDUint8,
}

SKDIRImageOperandRow :: struct {
    bit: SKDUint32,
    operands: SKDUint32,
    kinds: SKDUint32,
    lanes: SKDUint32,
    elements: SKDUint32,
    dimensions: SKDUint32,
    constant: SKDBool,
}

SKDIRInst :: struct {
    word: SKDUint32,
}

SKDIRSlot :: struct {
    inst: ^SKDIRInst,
    location: SKDLocation,
}

SKDIRBlock :: struct {
    insts: SKDIRInsts,
    continues: SKDUint32,
    breaks: SKDUint32,
    fast: SKDUint8,
}

SKDIRValueInfo :: struct {
    type: ^SKDType,
    def: ^SKDIRInst,
}

SKDIRLiteral :: struct {
    type: ^SKDType,
    imm: SKDUint64,
}

SKDIROperand :: struct {
    word: SKDUint32,
    high: SKDUint32,
    literal: SKDBool,
    wide: SKDBool,
}

SKDIRBinding :: struct {
    number: SKDUint32,
    kind: SKDUint8,
    interpolate: SKDUint8,
    sampling: SKDUint8,
    flags: SKDUint8,
}

SKDIRBindCounts :: struct {
    constants: SKDUint64,
    textures: SKDUint64,
    samplers: SKDUint64,
    immediates: SKDUint64,
}

SKDIRImmediate :: struct {
    offset: SKDUint64,
    type: ^SKDType,
}

SKDIRCallee :: struct {
    template_id: SKDUint64,
    type: ^SKDType,
}

SKDIRSymbol :: struct {
    name: SKDString,
    type: ^SKDType,
    linkage: SKDIRLinkage,
    overload: SKDUint32,
    file: SKDUint32,
}

SKDIRSymbolTable :: struct {
    by_name: SKDTable,
    next: [4]^SKDUint32,
    buffers: [4]rawptr,
    lengths: [4]SKDLength,
}

SKDIRSummary :: struct {
    opcodes: [5]SKDUint64,
    names: ^SKDUint32,
    calls: SKDLength,
    count: SKDLength,
    capacity: SKDLength,
    insts: SKDLength,
    units: SKDLength,
    effects: SKDUint16,
    flags: SKDUint8,
    stale: SKDBool,
    epoch: SKDUint32,
}

SKDIRFunction :: struct {
    symbol: SKDIRSymbol,
    values: SKDIRValueInfos,
    args: SKDIRValues,
    blocks: SKDIRBlocks,
    inputs: SKDIRBindings,
    outputs: SKDIRBindings,
    callees: SKDIRCallees,
    instance: ^SKDType,
    template_id: SKDUint32,
    workgroup: [3]SKDUint32,
    workgroup_limit: SKDUint32,
    opcode: SKDUint16,
    intrinsic: SKDUint8,
    stage: SKDUint8,
    scope: SKDUint8,
    stages: SKDUint8,
    modes: SKDUint8,
    inlining: SKDUint8,
    method: SKDUint8,
    untrusted: SKDUint8,
}

SKDIRGlobal :: struct {
    symbol: SKDIRSymbol,
    storage: SKDIRStorage,
    binding: SKDIRBinding,
    data: SKDIRImms,
}

SKDIRAlias :: struct {
    symbol: SKDIRSymbol,
}

SKDIRFile :: struct {
    name: SKDString,
    path: SKDString,
    hash: SKDDigest,
}

SKDIRModule :: struct {
    arena: SKDArena,
    name: SKDString,
    imports: SKDIRNames,
    aliases: SKDIRAliases,
    files: SKDIRFiles,
    functions: SKDIRFunctions,
    templates: SKDIRFunctions,
    globals: SKDIRGlobals,
    named: SKDTypes,
    naming: SKDTable,
    capacity: SKDLength,
    types: SKDTypeTable,
    symbols: SKDIRSymbolTable,
    summaries: SKDIRSummaries,
    epoch: SKDUint32,
}

SKDIRInsertion :: struct {
    callees: ^SKDIRCallee,
    loops: SKDTable,
    frames: ^SKDIRFrame,
    insts: ^SKDIRSlot,
    allocas: ^SKDIRSlot,
    blocks: ^^SKDIRBlock,
    values: ^SKDIRValueInfo,
    function: ^SKDIRFunction,
    location: SKDLocation,
}

SKDIRBuilder :: struct {
    module: ^SKDIRModule,
    allocator: ^SKDAllocator,
    ctx: ^SKDContext,
    functions: ^^SKDIRFunction,
    templates: ^^SKDIRFunction,
    globals: ^^SKDIRGlobal,
    aliases: ^SKDIRAlias,
    insertion: SKDIRInsertion,
    status: SKDStatus,
    none_block: SKDIRBlock,
    none_function: SKDIRFunction,
    none_global: SKDIRGlobal,
    none: [257]SKDUint32,
}

SKDIRUse :: struct {
    number: SKDUint32,
    next: SKDUint32,
}

SKDIRFlow :: struct {
    fn: ^SKDIRFunction,
    ctx: ^SKDContext,
    scratch: ^SKDArena,
    heads: ^SKDUint32,
    uses: ^SKDIRUse,
    insts: ^^SKDIRInst,
    pending: ^SKDUint32,
    queued: SKDBitset,
    transfer: SKDIRFlowTransfer,
    udata: rawptr,
}

SKDIRSpread :: struct {
    module: ^SKDIRModule,
    values: ^SKDBitset,
    flow: SKDIRFlow,
}

SKDIRFeature :: struct {
    name: SKDString,
    payload: SKDBytes,
}

SKDIREditor :: struct {
    module: ^SKDIRModule,
    ctx: ^SKDContext,
    function: ^SKDIRFunction,
    values: SKDLength,
    capacity: SKDLength,
    infos: ^SKDIRValueInfo,
    edits: ^SKDIREdit,
    status: SKDStatus,
    rewritten: SKDBool,
    none_info: SKDIRValueInfo,
    none_block: SKDIRBlock,
    none: [257]SKDUint32,
}

SKDIRCopy :: struct {
    ctx: ^SKDContext,
    from: ^SKDIRModule,
    into: ^SKDIRModule,
    types: ^SKDTypeCloner,
    prefix: SKDString,
    remap: SKDIRRemap,
}

@(default_calling_convention = "c")
foreign lib {
    skd_ir_is_sampled :: proc(interpolate: SKDIRInterpolate) -> SKDBool ---
    skd_ir_opcodes_add :: proc(set: ^SKDUint64, first: SKDUint32, last: SKDUint32) ---
    skd_ir_opcodes_has :: proc(set: ^SKDUint64, opcode: SKDUint32) -> SKDBool ---
    skd_ir_opcodes_meet :: proc(set: ^SKDUint64, other: ^SKDUint64) -> SKDBool ---
    skd_ir_opcode_has_result :: proc(opcode: SKDUint32) -> SKDBool ---
    skd_ir_masks :: proc(word: SKDUint32) -> SKDLength ---
    skd_ir_head :: proc(word: SKDUint32) -> SKDLength ---
    skd_ir_opcode :: proc(inst: ^SKDIRInst) -> SKDIROpcode ---
    skd_ir_names_function :: proc(opcode: SKDUint32) -> SKDBool ---
    skd_ir_flags :: proc(inst: ^SKDIRInst) -> SKDUint32 ---
    skd_ir_operands :: proc(inst: ^SKDIRInst) -> SKDIRValues ---
    skd_ir_is_literal_at :: proc(inst: ^SKDIRInst, index: SKDLength) -> SKDBool ---
    skd_ir_result :: proc(inst: ^SKDIRInst) -> SKDIRValue ---
    skd_ir_index :: proc(inst: ^SKDIRInst, index: SKDLength) -> SKDUint32 ---
    skd_ir_rank :: proc(inst: ^SKDIRInst, index: SKDLength) -> SKDLength ---
    skd_ir_global_is_unset :: proc(global: ^SKDIRGlobal) -> SKDBool ---
    skd_ir_is_none :: proc(operand: SKDIROperand) -> SKDBool ---
    skd_ir_value :: proc(value: SKDIRValue) -> SKDIROperand ---
    skd_ir_literal :: proc(word: SKDUint32) -> SKDIROperand ---
    skd_ir_operand :: proc(inst: ^SKDIRInst, index: SKDLength) -> SKDIROperand ---
    skd_ir_operand_equal :: proc(a: SKDIROperand, b: SKDIROperand) -> SKDBool ---
    skd_ir_inst_nop :: proc(inst: ^SKDIRInst) ---
    skd_ir_opcode_blocks :: proc(opcode: SKDIROpcode) -> SKDUint32 ---
    skd_ir_is_if :: proc(opcode: SKDUint32) -> SKDBool ---
    skd_ir_body :: proc(function: ^SKDIRFunction) -> ^SKDIRBlock ---
    skd_ir_block_of :: proc(inst: ^SKDIRInst, index: SKDLength) -> SKDUint32 ---
    skd_ir_block :: proc(function: ^SKDIRFunction, inst: ^SKDIRInst, index: SKDLength) -> ^SKDIRBlock ---
    skd_ir_count_run :: proc(block: ^SKDIRBlock, from: SKDLength, opcode: SKDIROpcode) -> SKDLength ---
    skd_ir_count_phis :: proc(block: ^SKDIRBlock, from: SKDLength) -> SKDLength ---
    skd_ir_count_allocas :: proc(block: ^SKDIRBlock) -> SKDLength ---
    skd_ir_block_tail :: proc(block: ^SKDIRBlock) -> ^SKDIRInst ---
    skd_ir_next :: proc(fn: ^SKDIRFunction, block: ^SKDIRBlock) -> ^SKDIRBlock ---
    skd_ir_block_yields :: proc(fn: ^SKDIRFunction, block: ^SKDIRBlock) -> SKDBool ---
    skd_ir_value_type :: proc(fn: ^SKDIRFunction, value: SKDIRValue) -> ^SKDType ---
    skd_ir_value_def :: proc(fn: ^SKDIRFunction, value: SKDIRValue) -> ^SKDIRInst ---
    skd_ir_bind_index :: proc(binding: SKDIRBinding) -> SKDUint8 ---
    skd_ir_bind_invariant :: proc(binding: SKDIRBinding) -> SKDBool ---
    skd_ir_bind_format :: proc(binding: SKDIRBinding) -> SKDIRFormat ---
    skd_ir_format_is_atomic :: proc(format: SKDIRFormat) -> SKDBool ---
    skd_ir_format_atomic :: proc(kind: SKDScalarKind) -> SKDIRFormat ---
    skd_ir_bind_register :: proc(counts: SKDIRBindCounts, binding: SKDIRBinding) -> SKDUint64 ---
    skd_ir_bind_slot :: proc(counts: SKDIRBindCounts, binding: SKDIRBinding) -> SKDUint64 ---
    skd_ir_bind_is_handle :: proc(kind: SKDIRBind) -> SKDBool ---
    skd_ir_dense :: proc(opcode: SKDIROpcode) -> SKDIROpcode ---
    skd_ir_uncompared :: proc(opcode: SKDIROpcode) -> SKDIROpcode ---
    skd_ir_effect :: proc(inst: ^SKDIRInst) -> SKDUint32 ---
    skd_ir_depth :: proc(fn: ^SKDIRFunction) -> SKDIRDepth ---
    skd_ir_depth_mode :: proc(depth: SKDIRDepth) -> SKDUint8 ---
    skd_ir_pick :: proc(op: SKDUint32, kind: SKDScalarKind, operands: SKDUint32) -> SKDIROpcode ---
    skd_ir_word :: proc(opcode: SKDUint32, operand: SKDLength) -> SKDIRWord ---
    skd_ir_word_fits :: proc(word: SKDIRWord, value: SKDUint32) -> SKDBool ---
    skd_ir_word_problem :: proc(word: SKDIRWord) -> SKDString ---
    skd_ir_is_fixed :: proc(opcode: SKDUint32, operand: SKDLength) -> SKDBool ---
    skd_ir_check_typing :: proc(types: ^SKDIRInstTypes) -> SKDBool ---
    skd_ir_is_declarable :: proc(opcode: SKDUint32) -> SKDBool ---
    skd_ir_takes_matrices :: proc(opcode: SKDUint32) -> SKDBool ---
    skd_ir_names_type :: proc(opcode: SKDUint32) -> SKDBool ---
    skd_ir_is_masked :: proc(opcode: SKDUint32) -> SKDBool ---
    skd_ir_arg_operands :: proc(callee: ^SKDType, opcode: SKDUint32, operands: ^SKDIRArgOperand) -> SKDLength ---
    skd_ir_arg_operand_type :: proc(callee: ^SKDType, operand: SKDIRArgOperand) -> ^SKDType ---
    skd_ir_fits_opcode :: proc(callee: ^SKDType, opcode: SKDUint32) -> SKDBool ---
    skd_ir_is_atomic :: proc(opcode: SKDUint32) -> SKDBool ---
    skd_ir_is_scan :: proc(opcode: SKDUint32) -> SKDBool ---
    skd_ir_find_invalid_operand :: proc(opcode: SKDUint32, operands: SKDIRValues) -> SKDLength ---
    skd_ir_identity :: proc(opcode: SKDUint32, scalar: SKDScalarType) -> SKDUint64 ---
    skd_ir_image_mask :: proc(opcode: SKDUint32) -> SKDLength ---
    skd_ir_image_layout :: proc(opcode: SKDUint32, bits: SKDUint32, positions: ^SKDLength) -> SKDLength ---
    skd_ir_image_operand :: proc(inst: ^SKDIRInst, bit: SKDIRImageOperand) -> SKDLength ---
    skd_ir_inst_size :: proc(inst: ^SKDIRInst) -> SKDLength ---
    skd_ir_is_constant :: proc(function: ^SKDIRFunction, inst: ^SKDIRInst, index: SKDLength) -> SKDBool ---
    skd_ir_operand_def :: proc(function: ^SKDIRFunction, inst: ^SKDIRInst, index: SKDLength) -> ^SKDIRInst ---
    skd_ir_result_count :: proc(module: ^SKDIRModule, function: ^SKDIRFunction, inst: ^SKDIRInst) -> SKDUint32 ---
    skd_ir_stage_name :: proc(stage: SKDIRStage) -> SKDString ---
    skd_ir_scope_name :: proc(scope: SKDIRScope) -> SKDString ---
    skd_ir_intrinsic_name :: proc(intrinsic: SKDIRIntrinsic) -> SKDString ---
    skd_ir_intrinsic_value :: proc(intrinsic: SKDIRIntrinsic, type: ^SKDType) -> SKDUint64 ---
    skd_ir_stage_find :: proc(name: SKDString, stage: ^SKDIRStage) -> SKDBool ---
    skd_ir_context_row :: proc(_context: SKDIRContext) -> ^SKDIRContextRow ---
    skd_ir_builtin_row :: proc(builtin: SKDIRBuiltin) -> ^SKDIRBuiltinRow ---
    skd_ir_bind_row :: proc(kind: SKDIRBind) -> ^SKDIRBindRow ---
    skd_ir_format_row :: proc(format: SKDIRFormat) -> ^SKDIRFormatRow ---
    skd_ir_format_fits :: proc(format: SKDIRFormat, type: ^SKDType) -> SKDBool ---
    skd_ir_context_fits :: proc(_context: SKDIRContext, type: ^SKDType) -> SKDBool ---
    skd_ir_builtin_fits :: proc(builtin: SKDIRBuiltin, type: ^SKDType) -> SKDBool ---
    skd_ir_bind_is_buffer :: proc(kind: SKDIRBind) -> SKDBool ---
    skd_ir_bind_takes :: proc(kind: SKDIRBind, type: ^SKDType) -> SKDBool ---
    skd_ir_global_space :: proc(global: ^SKDIRGlobal) -> SKDSpace ---
    skd_ir_bind_counts :: proc(module: ^SKDIRModule) -> SKDIRBindCounts ---
    skd_ir_merge_immediates :: proc(ctx: ^SKDContext, items: rawptr, count: SKDLength, stride: SKDLength, kept: ^SKDLength) -> SKDLength ---
    skd_ir_immediates :: proc(module: ^SKDIRModule, ctx: ^SKDContext, members: ^^SKDIRImmediate) -> SKDBool ---
    skd_ir_immediate_member :: proc(members: ^SKDIRImmediate, offset: SKDUint64) -> SKDLength ---
    skd_ir_reach :: proc(module: ^SKDIRModule, functions: ^SKDBitset, globals: ^SKDBitset, ctx: ^SKDContext) ---
    skd_ir_handles :: proc(module: ^SKDIRModule, fn: ^SKDIRFunction, kinds: ^SKDUint8, ctx: ^SKDContext) ---
    skd_ir_trace :: proc(function: ^SKDIRFunction, value: SKDIRValue, through: ^SKDIROpcode, count: SKDLength) -> SKDIRValue ---
    skd_ir_invariant_values :: proc(fn: ^SKDIRFunction, ctx: ^SKDContext) -> SKDBitset ---
    skd_ir_is_invariant :: proc(invariant: ^SKDBitset, value: SKDIRValue) -> SKDBool ---
    skd_ir_handle_root :: proc(fn: ^SKDIRFunction, pointer: SKDIRValue) -> SKDIRValue ---
    skd_ir_image_source :: proc(fn: ^SKDIRFunction, image: SKDIRValue) -> ^SKDIRInst ---
    skd_ir_mark_sample :: proc(fn: ^SKDIRFunction, inst: ^SKDIRInst, marks: ^SKDUint8) ---
    skd_ir_bind_allowed :: proc(kind: SKDIRBind, builtin: SKDIRBuiltin, stage: SKDIRStage, output: SKDBool) -> SKDBool ---
    skd_ir_bind_occupy :: proc(ctx: ^SKDContext, slots: ^SKDTable, kind: SKDIRBind, number: SKDUint32, type: ^SKDType, index: SKDUint32, other: ^SKDUint32) -> SKDBool ---
    skd_ir_builtin_find :: proc(name: SKDString, builtin: ^SKDIRBuiltin) -> SKDBool ---
    skd_ir_bind_find :: proc(name: SKDString, kind: ^SKDIRBind, builtin: ^SKDIRBuiltin) -> SKDBool ---
    skd_ir_encode :: proc(inst: ^SKDIRInst, opcode: SKDUint32, flags: SKDUint32, result: SKDIRValue, operands: ^SKDIROperand, count: SKDUint32) ---
    skd_ir_inst_new :: proc(ctx: ^SKDContext, allocator: ^SKDAllocator, opcode: SKDUint32, flags: SKDUint32, result: SKDIRValue, operands: ^SKDIROperand, count: SKDUint32, inst: ^^SKDIRInst) -> SKDBool ---
    skd_ir_rebuild :: proc(module: ^SKDIRModule, ctx: ^SKDContext, function: ^SKDIRFunction, slot: ^SKDIRSlot, opcode: SKDIROpcode, operands: ^SKDIROperand, count: SKDUint32) ---
    skd_ir_store_operand :: proc(inst: ^SKDIRInst, index: SKDLength, operand: SKDIROperand) ---
    skd_ir_falls_through :: proc(function: ^SKDIRFunction, inst: ^SKDIRInst) -> SKDBool ---
    skd_ir_summary :: proc(module: ^SKDIRModule, fn: ^SKDIRFunction, ctx: ^SKDContext) -> ^SKDIRSummary ---
    skd_ir_edited :: proc(module: ^SKDIRModule, fn: ^SKDIRFunction) ---
    skd_ir_renumbered :: proc(module: ^SKDIRModule) ---
    skd_ir_find_unset :: proc(module: ^SKDIRModule, fn: ^SKDIRFunction, ctx: ^SKDContext) -> ^SKDIRGlobal ---
    skd_ir_find_nonuniform :: proc(module: ^SKDIRModule, fn: ^SKDIRFunction, values: ^SKDBitset, ctx: ^SKDContext) ---
    skd_ir_flow_init :: proc(flow: ^SKDIRFlow, fn: ^SKDIRFunction, transfer: SKDIRFlowTransfer, udata: rawptr, ctx: ^SKDContext) ---
    skd_ir_flow_fini :: proc(flow: ^SKDIRFlow) ---
    skd_ir_flow_push :: proc(flow: ^SKDIRFlow, number: SKDUint32) ---
    skd_ir_flow_push_all :: proc(flow: ^SKDIRFlow) ---
    skd_ir_flow_changed :: proc(flow: ^SKDIRFlow, value: SKDIRValue) ---
    skd_ir_flow_run :: proc(flow: ^SKDIRFlow) ---
    skd_ir_flow_inst :: proc(flow: ^SKDIRFlow, number: SKDUint32) -> ^SKDIRInst ---
    skd_ir_flow_count :: proc(flow: ^SKDIRFlow) -> SKDLength ---
    skd_ir_spread_init :: proc(spread: ^SKDIRSpread, module: ^SKDIRModule, fn: ^SKDIRFunction, values: ^SKDBitset, ctx: ^SKDContext) ---
    skd_ir_spread_mark :: proc(spread: ^SKDIRSpread, value: SKDIRValue) ---
    skd_ir_find_symbol :: proc(module: ^SKDIRModule, ctx: ^SKDContext, name: SKDString, kind: SKDIRSymbolKind, cursor: ^SKDLength, id: ^SKDUint32) -> SKDBool ---
    skd_ir_visit :: proc(function: ^SKDIRFunction, block: ^SKDIRBlock, visit: SKDIRVisit, udata: rawptr) -> SKDBool ---
    skd_ir_fast_imply :: proc(fast: SKDUint32) -> SKDUint32 ---
    skd_ir_block_fast :: proc(block: ^SKDIRBlock) -> SKDUint32 ---
    skd_ir_fast_name :: proc(bit: SKDIRFastBit) -> SKDString ---
    skd_ir_inst_erase :: proc(module: ^SKDIRModule, function: ^SKDIRFunction, inst: ^SKDIRInst) ---
    skd_ir_block_erase :: proc(module: ^SKDIRModule, function: ^SKDIRFunction, block: ^SKDIRBlock) ---
    skd_ir_module_init :: proc(module: ^SKDIRModule, ctx: ^SKDContext) ---
    skd_ir_module_reset :: proc(module: ^SKDIRModule, ctx: ^SKDContext) ---
    skd_ir_module_fini :: proc(module: ^SKDIRModule) ---
    skd_ir_module_clone :: proc(clone: ^SKDIRModule, module: ^SKDIRModule, ctx: ^SKDContext) -> SKDStatus ---
    skd_ir_module_extract :: proc(piece: ^SKDIRModule, module: ^SKDIRModule, functions: SKDWords, n_bodies: SKDLength, ctx: ^SKDContext) -> SKDStatus ---
    skd_ir_strip :: proc(module: ^SKDIRModule) ---
    skd_ir_operand_type :: proc(module: ^SKDIRModule, function: ^SKDIRFunction, inst: ^SKDIRInst, operand: SKDLength) -> ^SKDType ---
    skd_ir_callee_type :: proc(module: ^SKDIRModule, function: ^SKDIRFunction, inst: ^SKDIRInst) -> ^SKDType ---
    skd_ir_is_passed :: proc(callee: ^SKDType, param: SKDLength) -> SKDBool ---
    skd_ir_call_operands :: proc(opcode: SKDUint32, callee: ^SKDType) -> SKDLength ---
    skd_ir_operand_want :: proc(module: ^SKDIRModule, function: ^SKDIRFunction, inst: ^SKDIRInst, operand: SKDLength) -> ^SKDType ---
    skd_ir_operand_literal :: proc(module: ^SKDIRModule, function: ^SKDIRFunction, inst: ^SKDIRInst, index: SKDLength) -> SKDIRLiteral ---
    skd_ir_narrow :: proc(module: ^SKDIRModule, function: ^SKDIRFunction, inst: ^SKDIRInst, operands: ^SKDIROperand) -> SKDBool ---
    skd_ir_literal_of :: proc(type: ^SKDType, imm: SKDUint64) -> SKDIROperand ---
    skd_ir_literal_imm :: proc(type: ^SKDType, operand: SKDIROperand) -> SKDUint64 ---
    skd_ir_is_canonical :: proc(type: ^SKDType, imm: SKDUint64) -> SKDBool ---
    skd_ir_name_type :: proc(module: ^SKDIRModule, ctx: ^SKDContext, type: ^SKDType, index: ^SKDUint32) -> SKDBool ---
    skd_ir_add_globals :: proc(module: ^SKDIRModule, ctx: ^SKDContext, added: ^SKDIRGlobal, count: SKDLength) -> SKDBool ---
    skd_ir_builder_init :: proc(builder: ^SKDIRBuilder, module: ^SKDIRModule, ctx: ^SKDContext) ---
    skd_ir_builder_finish :: proc(builder: ^SKDIRBuilder) -> SKDStatus ---
    skd_ir_builder_fini :: proc(builder: ^SKDIRBuilder) ---
    skd_ir_builder_locate :: proc(builder: ^SKDIRBuilder, location: SKDLocation) -> SKDLocation ---
    skd_ir_builder_global :: proc(builder: ^SKDIRBuilder, index: SKDUint32) -> ^SKDIRGlobal ---
    skd_ir_builder_value_type :: proc(builder: ^SKDIRBuilder, value: SKDIRValue) -> ^SKDType ---
    skd_ir_builder_def :: proc(builder: ^SKDIRBuilder, value: SKDIRValue) -> ^SKDIRInst ---
    skd_ir_builder_block :: proc(builder: ^SKDIRBuilder, block: SKDUint32) -> ^SKDIRBlock ---
    skd_ir_builder_current :: proc(builder: ^SKDIRBuilder) -> ^SKDIRBlock ---
    skd_ir_builder_backup_insertion :: proc(builder: ^SKDIRBuilder, insertion: ^SKDIRInsertion) ---
    skd_ir_builder_restore_insertion :: proc(builder: ^SKDIRBuilder, insertion: ^SKDIRInsertion) ---
    skd_ir_global_declare :: proc(builder: ^SKDIRBuilder, name: SKDString, type: ^SKDType, storage: SKDIRStorage, linkage: SKDIRLinkage) -> ^SKDIRGlobal ---
    skd_ir_constant_define :: proc(builder: ^SKDIRBuilder, name: SKDString, type: ^SKDType, values: ^SKDUint64, count: SKDLength) -> ^SKDIRGlobal ---
    skd_ir_global_bind :: proc(builder: ^SKDIRBuilder, name: SKDString, type: ^SKDType, binding: SKDIRBinding) -> ^SKDIRGlobal ---
    skd_ir_alias_add :: proc(builder: ^SKDIRBuilder, name: SKDString, type: ^SKDType, file: SKDUint32) ---
    skd_ir_global_add :: proc(builder: ^SKDIRBuilder, from: ^SKDIRGlobal, name: SKDString, type: ^SKDType) -> ^SKDIRGlobal ---
    skd_ir_function_add :: proc(builder: ^SKDIRBuilder, from: ^SKDIRFunction, name: SKDString, type: ^SKDType, generic: SKDBool) -> ^SKDIRFunction ---
    skd_ir_function_declare :: proc(builder: ^SKDIRBuilder, name: SKDString, type: ^SKDType, generic: SKDBool) -> ^SKDIRFunction ---
    skd_ir_function_begin :: proc(builder: ^SKDIRBuilder, name: SKDString, type: ^SKDType, linkage: SKDIRLinkage, generic: SKDBool) -> ^SKDIRFunction ---
    skd_ir_function_resume :: proc(builder: ^SKDIRBuilder, function: ^SKDIRFunction) -> SKDBool ---
    skd_ir_function_end :: proc(builder: ^SKDIRBuilder) -> SKDBool ---
    skd_ir_block_begin :: proc(builder: ^SKDIRBuilder, block: SKDUint32) -> SKDBool ---
    skd_ir_block_end :: proc(builder: ^SKDIRBuilder) -> SKDBool ---
    skd_ir_build :: proc(builder: ^SKDIRBuilder, opcode: SKDIROpcode, operands: ^SKDIROperand, count: SKDUint32, types: ^^SKDType, results: SKDUint32) -> ^SKDIRInst ---
    skd_ir_build_value :: proc(builder: ^SKDIRBuilder, opcode: SKDIROpcode, type: ^SKDType, operands: ^SKDIROperand, count: SKDUint32) -> SKDIROperand ---
    skd_ir_build_unary :: proc(builder: ^SKDIRBuilder, opcode: SKDIROpcode, type: ^SKDType, a: SKDIROperand) -> SKDIROperand ---
    skd_ir_build_binary :: proc(builder: ^SKDIRBuilder, opcode: SKDIROpcode, type: ^SKDType, a: SKDIROperand, b: SKDIROperand) -> SKDIROperand ---
    skd_ir_build_ternary :: proc(builder: ^SKDIRBuilder, opcode: SKDIROpcode, type: ^SKDType, a: SKDIROperand, b: SKDIROperand, c: SKDIROperand) -> SKDIROperand ---
    skd_ir_build_typed :: proc(builder: ^SKDIRBuilder, opcode: SKDIROpcode, type: ^SKDType, named: ^SKDType, operands: ^SKDIROperand, count: SKDUint32) -> SKDIROperand ---
    skd_ir_build_literal :: proc(builder: ^SKDIRBuilder, type: ^SKDType, imm: SKDUint64) -> SKDIROperand ---
    skd_ir_build_stored_address :: proc(builder: ^SKDIRBuilder, type: ^SKDType, values: ^SKDUint64, at: ^SKDLength) -> SKDIROperand ---
    skd_ir_build_folded :: proc(builder: ^SKDIRBuilder, type: ^SKDType, values: ^SKDUint64, at: ^SKDLength) -> SKDIROperand ---
    skd_ir_build_b32 :: proc(builder: ^SKDIRBuilder, number: SKDBool) -> SKDIROperand ---
    skd_ir_build_b8 :: proc(builder: ^SKDIRBuilder, number: SKDBool) -> SKDIROperand ---
    skd_ir_build_b16 :: proc(builder: ^SKDIRBuilder, number: SKDBool) -> SKDIROperand ---
    skd_ir_build_i8 :: proc(builder: ^SKDIRBuilder, number: SKDSint8) -> SKDIROperand ---
    skd_ir_build_i16 :: proc(builder: ^SKDIRBuilder, number: SKDSint16) -> SKDIROperand ---
    skd_ir_build_i32 :: proc(builder: ^SKDIRBuilder, number: SKDSint32) -> SKDIROperand ---
    skd_ir_build_i64 :: proc(builder: ^SKDIRBuilder, number: SKDSint64) -> SKDIROperand ---
    skd_ir_build_u8 :: proc(builder: ^SKDIRBuilder, number: SKDUint8) -> SKDIROperand ---
    skd_ir_build_u16 :: proc(builder: ^SKDIRBuilder, number: SKDUint16) -> SKDIROperand ---
    skd_ir_build_u32 :: proc(builder: ^SKDIRBuilder, number: SKDUint32) -> SKDIROperand ---
    skd_ir_build_u64 :: proc(builder: ^SKDIRBuilder, number: SKDUint64) -> SKDIROperand ---
    skd_ir_build_f16 :: proc(builder: ^SKDIRBuilder, number: SKDFloat32) -> SKDIROperand ---
    skd_ir_build_f32 :: proc(builder: ^SKDIRBuilder, number: SKDFloat32) -> SKDIROperand ---
    skd_ir_build_number :: proc(builder: ^SKDIRBuilder, type: ^SKDType, number: SKDSint64) -> SKDIROperand ---
    skd_ir_build_convert :: proc(builder: ^SKDIRBuilder, value: SKDIROperand, from: ^SKDType, to: ^SKDType) -> SKDIROperand ---
    skd_ir_build_template_call :: proc(builder: ^SKDIRBuilder, template_id: SKDUint32, callee: ^SKDType, operands: ^SKDIROperand, count: SKDUint32, types: ^^SKDType, results: SKDUint32) -> ^SKDIRInst ---
    skd_ir_build_nested :: proc(builder: ^SKDIRBuilder, opcode: SKDIROpcode, condition: SKDIROperand, scope: SKDIRScope) -> SKDUint32 ---
    skd_ir_build_if :: proc(builder: ^SKDIRBuilder, condition: SKDIROperand, scope: SKDIRScope) -> SKDUint32 ---
    skd_ir_build_if_const :: proc(builder: ^SKDIRBuilder, condition: SKDIROperand) -> SKDUint32 ---
    skd_ir_build_loop_const :: proc(builder: ^SKDIRBuilder) -> SKDUint32 ---
    skd_ir_build_loop :: proc(builder: ^SKDIRBuilder, scope: SKDIRScope) -> SKDUint32 ---
    skd_ir_build_branch :: proc(builder: ^SKDIRBuilder, fast: SKDUint8) -> SKDUint32 ---
    skd_ir_build_terminator :: proc(builder: ^SKDIRBuilder, opcode: SKDIROpcode, operands: ^SKDIROperand, count: SKDUint32) ---
    skd_ir_build_edge :: proc(builder: ^SKDIRBuilder, opcode: SKDIROpcode, edge: SKDUint32) ---
    skd_ir_print :: proc(stream: ^SKDStream, module: ^SKDIRModule) ---
    skd_ir_editor_init :: proc(editor: ^SKDIREditor, module: ^SKDIRModule, ctx: ^SKDContext) ---
    skd_ir_editor_fini :: proc(editor: ^SKDIREditor) ---
    skd_ir_edit_begin :: proc(editor: ^SKDIREditor, function: ^SKDIRFunction) ---
    skd_ir_edit_end :: proc(editor: ^SKDIREditor) ---
    skd_ir_edit_info :: proc(editor: ^SKDIREditor, value: SKDIRValue) -> ^SKDIRValueInfo ---
    skd_ir_edit_type :: proc(editor: ^SKDIREditor, value: SKDIRValue) -> ^SKDType ---
    skd_ir_edit_operand_type :: proc(editor: ^SKDIREditor, inst: ^SKDIRInst, index: SKDLength) -> ^SKDType ---
    skd_ir_edit_reserve :: proc(editor: ^SKDIREditor, count: SKDLength) -> SKDIRValue ---
    skd_ir_edit_define :: proc(editor: ^SKDIREditor, value: SKDIRValue, type: ^SKDType, inst: ^SKDIRInst) ---
    skd_ir_edit_block :: proc(editor: ^SKDIREditor, slots: ^SKDIRSlot, count: SKDLength, index: ^SKDUint32) -> ^SKDIRBlock ---
    skd_ir_edit_new :: proc(editor: ^SKDIREditor, opcode: SKDUint32, flags: SKDUint32, result: SKDIRValue, operands: ^SKDIROperand, count: SKDUint32) -> ^SKDIRInst ---
    skd_ir_edit_build :: proc(editor: ^SKDIREditor, block: ^SKDIRBlock, index: SKDLength, opcode: SKDIROpcode, types: ^^SKDType, results: SKDUint32, operands: ^SKDIROperand, count: SKDUint32, values: ^SKDIRValue) ---
    skd_ir_edit_insert :: proc(editor: ^SKDIREditor, block: ^SKDIRBlock, index: SKDLength, opcode: SKDIROpcode, type: ^SKDType, operands: ^SKDIROperand, count: SKDUint32) -> SKDIRValue ---
    skd_ir_compact :: proc(ctx: ^SKDContext, function: ^SKDIRFunction, scratch: ^SKDAllocator) ---
    skd_ir_copy_make :: proc(ctx: ^SKDContext, from: ^SKDIRModule, into: ^SKDIRModule, types: ^SKDTypeCloner) -> SKDIRCopy ---
    skd_ir_copy_body :: proc(copy: ^SKDIRCopy, fn: ^SKDIRFunction, source: ^SKDIRFunction) ---
    skd_ir_widen :: proc(module: ^SKDIRModule, ctx: ^SKDContext) ---
}
