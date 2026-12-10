unit Support_DLL;

{$mode delphi}

interface

uses
  Code_Main;

const
  ty_real = 0;
  ty_string = 1;
  dll_cdecl = 0;
  dll_stdcall = 1;

function DLL_Define(dname, fname: string; ctype, anumb: Integer; atype: array of Integer; rtype: Integer): Integer;
function DLL_Call(id, anumb: Integer; arg: array of RValue): RValue;
procedure DLL_Free(dname: string);
procedure DLL_Free_All;

implementation

uses
  SysUtils, dynlibs;

type
  TExternalFunction = record
    dllname: string;
    handle: TLibHandle;
    funcname: string;
    funcptr: Pointer;
    calltype: Integer;
    argnumb: Integer;
    argtype: array[0..16] of Integer;
    restype: Integer;
  end;

  { stdcall 0..4 mixed Real/PChar -> Real/PChar }
  TStd_R = function: Real; stdcall;
  TStd_S = function: PChar; stdcall;

  TStd_R_R = function(a0: Real): Real; stdcall;
  TStd_R_S = function(a0: Real): PChar; stdcall;
  TStd_S_R = function(a0: PChar): Real; stdcall;
  TStd_S_S = function(a0: PChar): PChar; stdcall;

  TStd_RR_R = function(a0, a1: Real): Real; stdcall;
  TStd_RR_S = function(a0, a1: Real): PChar; stdcall;
  TStd_SR_R = function(a0: PChar; a1: Real): Real; stdcall;
  TStd_SR_S = function(a0: PChar; a1: Real): PChar; stdcall;
  TStd_RS_R = function(a0: Real; a1: PChar): Real; stdcall;
  TStd_RS_S = function(a0: Real; a1: PChar): PChar; stdcall;
  TStd_SS_R = function(a0, a1: PChar): Real; stdcall;
  TStd_SS_S = function(a0, a1: PChar): PChar; stdcall;

  TStd_RRR_R = function(a0, a1, a2: Real): Real; stdcall;
  TStd_RRR_S = function(a0, a1, a2: Real): PChar; stdcall;
  TStd_SRR_R = function(a0: PChar; a1, a2: Real): Real; stdcall;
  TStd_SRR_S = function(a0: PChar; a1, a2: Real): PChar; stdcall;
  TStd_RSR_R = function(a0: Real; a1: PChar; a2: Real): Real; stdcall;
  TStd_RSR_S = function(a0: Real; a1: PChar; a2: Real): PChar; stdcall;
  TStd_SSR_R = function(a0, a1: PChar; a2: Real): Real; stdcall;
  TStd_SSR_S = function(a0, a1: PChar; a2: Real): PChar; stdcall;
  TStd_RRS_R = function(a0, a1: Real; a2: PChar): Real; stdcall;
  TStd_RRS_S = function(a0, a1: Real; a2: PChar): PChar; stdcall;
  TStd_SRS_R = function(a0: PChar; a1: Real; a2: PChar): Real; stdcall;
  TStd_SRS_S = function(a0: PChar; a1: Real; a2: PChar): PChar; stdcall;
  TStd_RSS_R = function(a0: Real; a1, a2: PChar): Real; stdcall;
  TStd_RSS_S = function(a0: Real; a1, a2: PChar): PChar; stdcall;
  TStd_SSS_R = function(a0, a1, a2: PChar): Real; stdcall;
  TStd_SSS_S = function(a0, a1, a2: PChar): PChar; stdcall;

  TStd_RRRR_R = function(a0, a1, a2, a3: Real): Real; stdcall;
  TStd_RRRR_S = function(a0, a1, a2, a3: Real): PChar; stdcall;
  TStd_SRRR_R = function(a0: PChar; a1, a2, a3: Real): Real; stdcall;
  TStd_SRRR_S = function(a0: PChar; a1, a2, a3: Real): PChar; stdcall;
  TStd_RSRR_R = function(a0: Real; a1: PChar; a2, a3: Real): Real; stdcall;
  TStd_RSRR_S = function(a0: Real; a1: PChar; a2, a3: Real): PChar; stdcall;
  TStd_SSRR_R = function(a0, a1: PChar; a2, a3: Real): Real; stdcall;
  TStd_SSRR_S = function(a0, a1: PChar; a2, a3: Real): PChar; stdcall;
  TStd_RRSR_R = function(a0, a1: Real; a2: PChar; a3: Real): Real; stdcall;
  TStd_RRSR_S = function(a0, a1: Real; a2: PChar; a3: Real): PChar; stdcall;
  TStd_SRSR_R = function(a0: PChar; a1: Real; a2: PChar; a3: Real): Real; stdcall;
  TStd_SRSR_S = function(a0: PChar; a1: Real; a2: PChar; a3: Real): PChar; stdcall;
  TStd_RSSR_R = function(a0: Real; a1, a2: PChar; a3: Real): Real; stdcall;
  TStd_RSSR_S = function(a0: Real; a1, a2: PChar; a3: Real): PChar; stdcall;
  TStd_SSSR_R = function(a0, a1, a2: PChar; a3: Real): Real; stdcall;
  TStd_SSSR_S = function(a0, a1, a2: PChar; a3: Real): PChar; stdcall;
  TStd_RRRS_R = function(a0, a1, a2: Real; a3: PChar): Real; stdcall;
  TStd_RRRS_S = function(a0, a1, a2: Real; a3: PChar): PChar; stdcall;
  TStd_SRRS_R = function(a0: PChar; a1, a2: Real; a3: PChar): Real; stdcall;
  TStd_SRRS_S = function(a0: PChar; a1, a2: Real; a3: PChar): PChar; stdcall;
  TStd_RSRS_R = function(a0: Real; a1: PChar; a2: Real; a3: PChar): Real; stdcall;
  TStd_RSRS_S = function(a0: Real; a1: PChar; a2: Real; a3: PChar): PChar; stdcall;
  TStd_SSRS_R = function(a0, a1: PChar; a2: Real; a3: PChar): Real; stdcall;
  TStd_SSRS_S = function(a0, a1: PChar; a2: Real; a3: PChar): PChar; stdcall;
  TStd_RRSS_R = function(a0, a1: Real; a2, a3: PChar): Real; stdcall;
  TStd_RRSS_S = function(a0, a1: Real; a2, a3: PChar): PChar; stdcall;
  TStd_SRSS_R = function(a0: PChar; a1: Real; a2, a3: PChar): Real; stdcall;
  TStd_SRSS_S = function(a0: PChar; a1: Real; a2, a3: PChar): PChar; stdcall;
  TStd_RSSS_R = function(a0: Real; a1, a2, a3: PChar): Real; stdcall;
  TStd_RSSS_S = function(a0: Real; a1, a2, a3: PChar): PChar; stdcall;
  TStd_SSSS_R = function(a0, a1, a2, a3: PChar): Real; stdcall;
  TStd_SSSS_S = function(a0, a1, a2, a3: PChar): PChar; stdcall;

  { stdcall 5..16 all-Real -> Real/PChar }
  TStd_R5_R = function(a0, a1, a2, a3, a4: Real): Real; stdcall;
  TStd_R6_R = function(a0, a1, a2, a3, a4, a5: Real): Real; stdcall;
  TStd_R7_R = function(a0, a1, a2, a3, a4, a5, a6: Real): Real; stdcall;
  TStd_R8_R = function(a0, a1, a2, a3, a4, a5, a6, a7: Real): Real; stdcall;
  TStd_R9_R = function(a0, a1, a2, a3, a4, a5, a6, a7, a8: Real): Real; stdcall;
  TStd_R10_R = function(a0, a1, a2, a3, a4, a5, a6, a7, a8, a9: Real): Real; stdcall;
  TStd_R11_R = function(a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10: Real): Real; stdcall;
  TStd_R12_R = function(a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11: Real): Real; stdcall;
  TStd_R13_R = function(a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12: Real): Real; stdcall;
  TStd_R14_R = function(a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13: Real): Real; stdcall;
  TStd_R15_R = function(a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14: Real): Real; stdcall;
  TStd_R16_R = function(a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15: Real): Real; stdcall;

  TStd_R5_S = function(a0, a1, a2, a3, a4: Real): PChar; stdcall;
  TStd_R6_S = function(a0, a1, a2, a3, a4, a5: Real): PChar; stdcall;
  TStd_R7_S = function(a0, a1, a2, a3, a4, a5, a6: Real): PChar; stdcall;
  TStd_R8_S = function(a0, a1, a2, a3, a4, a5, a6, a7: Real): PChar; stdcall;
  TStd_R9_S = function(a0, a1, a2, a3, a4, a5, a6, a7, a8: Real): PChar; stdcall;
  TStd_R10_S = function(a0, a1, a2, a3, a4, a5, a6, a7, a8, a9: Real): PChar; stdcall;
  TStd_R11_S = function(a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10: Real): PChar; stdcall;
  TStd_R12_S = function(a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11: Real): PChar; stdcall;
  TStd_R13_S = function(a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12: Real): PChar; stdcall;
  TStd_R14_S = function(a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13: Real): PChar; stdcall;
  TStd_R15_S = function(a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14: Real): PChar; stdcall;
  TStd_R16_S = function(a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15: Real): PChar; stdcall;

  { cdecl 0..4 mixed Real/PChar -> Real/PChar }
  TCdecl_R = function: Real; cdecl;
  TCdecl_S = function: PChar; cdecl;

  TCdecl_R_R = function(a0: Real): Real; cdecl;
  TCdecl_R_S = function(a0: Real): PChar; cdecl;
  TCdecl_S_R = function(a0: PChar): Real; cdecl;
  TCdecl_S_S = function(a0: PChar): PChar; cdecl;

  TCdecl_RR_R = function(a0, a1: Real): Real; cdecl;
  TCdecl_RR_S = function(a0, a1: Real): PChar; cdecl;
  TCdecl_SR_R = function(a0: PChar; a1: Real): Real; cdecl;
  TCdecl_SR_S = function(a0: PChar; a1: Real): PChar; cdecl;
  TCdecl_RS_R = function(a0: Real; a1: PChar): Real; cdecl;
  TCdecl_RS_S = function(a0: Real; a1: PChar): PChar; cdecl;
  TCdecl_SS_R = function(a0, a1: PChar): Real; cdecl;
  TCdecl_SS_S = function(a0, a1: PChar): PChar; cdecl;

  TCdecl_RRR_R = function(a0, a1, a2: Real): Real; cdecl;
  TCdecl_RRR_S = function(a0, a1, a2: Real): PChar; cdecl;
  TCdecl_SRR_R = function(a0: PChar; a1, a2: Real): Real; cdecl;
  TCdecl_SRR_S = function(a0: PChar; a1, a2: Real): PChar; cdecl;
  TCdecl_RSR_R = function(a0: Real; a1: PChar; a2: Real): Real; cdecl;
  TCdecl_RSR_S = function(a0: Real; a1: PChar; a2: Real): PChar; cdecl;
  TCdecl_SSR_R = function(a0, a1: PChar; a2: Real): Real; cdecl;
  TCdecl_SSR_S = function(a0, a1: PChar; a2: Real): PChar; cdecl;
  TCdecl_RRS_R = function(a0, a1: Real; a2: PChar): Real; cdecl;
  TCdecl_RRS_S = function(a0, a1: Real; a2: PChar): PChar; cdecl;
  TCdecl_SRS_R = function(a0: PChar; a1: Real; a2: PChar): Real; cdecl;
  TCdecl_SRS_S = function(a0: PChar; a1: Real; a2: PChar): PChar; cdecl;
  TCdecl_RSS_R = function(a0: Real; a1, a2: PChar): Real; cdecl;
  TCdecl_RSS_S = function(a0: Real; a1, a2: PChar): PChar; cdecl;
  TCdecl_SSS_R = function(a0, a1, a2: PChar): Real; cdecl;
  TCdecl_SSS_S = function(a0, a1, a2: PChar): PChar; cdecl;

  TCdecl_RRRR_R = function(a0, a1, a2, a3: Real): Real; cdecl;
  TCdecl_RRRR_S = function(a0, a1, a2, a3: Real): PChar; cdecl;
  TCdecl_SRRR_R = function(a0: PChar; a1, a2, a3: Real): Real; cdecl;
  TCdecl_SRRR_S = function(a0: PChar; a1, a2, a3: Real): PChar; cdecl;
  TCdecl_RSRR_R = function(a0: Real; a1: PChar; a2, a3: Real): Real; cdecl;
  TCdecl_RSRR_S = function(a0: Real; a1: PChar; a2, a3: Real): PChar; cdecl;
  TCdecl_SSRR_R = function(a0, a1: PChar; a2, a3: Real): Real; cdecl;
  TCdecl_SSRR_S = function(a0, a1: PChar; a2, a3: Real): PChar; cdecl;
  TCdecl_RRSR_R = function(a0, a1: Real; a2: PChar; a3: Real): Real; cdecl;
  TCdecl_RRSR_S = function(a0, a1: Real; a2: PChar; a3: Real): PChar; cdecl;
  TCdecl_SRSR_R = function(a0: PChar; a1: Real; a2: PChar; a3: Real): Real; cdecl;
  TCdecl_SRSR_S = function(a0: PChar; a1: Real; a2: PChar; a3: Real): PChar; cdecl;
  TCdecl_RSSR_R = function(a0: Real; a1, a2: PChar; a3: Real): Real; cdecl;
  TCdecl_RSSR_S = function(a0: Real; a1, a2: PChar; a3: Real): PChar; cdecl;
  TCdecl_SSSR_R = function(a0, a1, a2: PChar; a3: Real): Real; cdecl;
  TCdecl_SSSR_S = function(a0, a1, a2: PChar; a3: Real): PChar; cdecl;
  TCdecl_RRRS_R = function(a0, a1, a2: Real; a3: PChar): Real; cdecl;
  TCdecl_RRRS_S = function(a0, a1, a2: Real; a3: PChar): PChar; cdecl;
  TCdecl_SRRS_R = function(a0: PChar; a1, a2: Real; a3: PChar): Real; cdecl;
  TCdecl_SRRS_S = function(a0: PChar; a1, a2: Real; a3: PChar): PChar; cdecl;
  TCdecl_RSRS_R = function(a0: Real; a1: PChar; a2: Real; a3: PChar): Real; cdecl;
  TCdecl_RSRS_S = function(a0: Real; a1: PChar; a2: Real; a3: PChar): PChar; cdecl;
  TCdecl_SSRS_R = function(a0, a1: PChar; a2: Real; a3: PChar): Real; cdecl;
  TCdecl_SSRS_S = function(a0, a1: PChar; a2: Real; a3: PChar): PChar; cdecl;
  TCdecl_RRSS_R = function(a0, a1: Real; a2, a3: PChar): Real; cdecl;
  TCdecl_RRSS_S = function(a0, a1: Real; a2, a3: PChar): PChar; cdecl;
  TCdecl_SRSS_R = function(a0: PChar; a1: Real; a2, a3: PChar): Real; cdecl;
  TCdecl_SRSS_S = function(a0: PChar; a1: Real; a2, a3: PChar): PChar; cdecl;
  TCdecl_RSSS_R = function(a0: Real; a1, a2, a3: PChar): Real; cdecl;
  TCdecl_RSSS_S = function(a0: Real; a1, a2, a3: PChar): PChar; cdecl;
  TCdecl_SSSS_R = function(a0, a1, a2, a3: PChar): Real; cdecl;
  TCdecl_SSSS_S = function(a0, a1, a2, a3: PChar): PChar; cdecl;

  { cdecl 5..16 all-Real -> Real/PChar }
  TCdecl_R5_R = function(a0, a1, a2, a3, a4: Real): Real; cdecl;
  TCdecl_R6_R = function(a0, a1, a2, a3, a4, a5: Real): Real; cdecl;
  TCdecl_R7_R = function(a0, a1, a2, a3, a4, a5, a6: Real): Real; cdecl;
  TCdecl_R8_R = function(a0, a1, a2, a3, a4, a5, a6, a7: Real): Real; cdecl;
  TCdecl_R9_R = function(a0, a1, a2, a3, a4, a5, a6, a7, a8: Real): Real; cdecl;
  TCdecl_R10_R = function(a0, a1, a2, a3, a4, a5, a6, a7, a8, a9: Real): Real; cdecl;
  TCdecl_R11_R = function(a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10: Real): Real; cdecl;
  TCdecl_R12_R = function(a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11: Real): Real; cdecl;
  TCdecl_R13_R = function(a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12: Real): Real; cdecl;
  TCdecl_R14_R = function(a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13: Real): Real; cdecl;
  TCdecl_R15_R = function(a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14: Real): Real; cdecl;
  TCdecl_R16_R = function(a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15: Real): Real; cdecl;

  TCdecl_R5_S = function(a0, a1, a2, a3, a4: Real): PChar; cdecl;
  TCdecl_R6_S = function(a0, a1, a2, a3, a4, a5: Real): PChar; cdecl;
  TCdecl_R7_S = function(a0, a1, a2, a3, a4, a5, a6: Real): PChar; cdecl;
  TCdecl_R8_S = function(a0, a1, a2, a3, a4, a5, a6, a7: Real): PChar; cdecl;
  TCdecl_R9_S = function(a0, a1, a2, a3, a4, a5, a6, a7, a8: Real): PChar; cdecl;
  TCdecl_R10_S = function(a0, a1, a2, a3, a4, a5, a6, a7, a8, a9: Real): PChar; cdecl;
  TCdecl_R11_S = function(a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10: Real): PChar; cdecl;
  TCdecl_R12_S = function(a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11: Real): PChar; cdecl;
  TCdecl_R13_S = function(a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12: Real): PChar; cdecl;
  TCdecl_R14_S = function(a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13: Real): PChar; cdecl;
  TCdecl_R15_S = function(a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14: Real): PChar; cdecl;
  TCdecl_R16_S = function(a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15: Real): PChar; cdecl;

var
  function_number: Integer = 0;
  function_loaded: array of TExternalFunction;

function Call_Real_Std(id: Integer; rarg: array of Real): RValue;
var
  fn: Pointer;
begin
  Result.kind := function_loaded[id].restype;
  fn := function_loaded[id].funcptr;
  if function_loaded[id].restype = VALUE_REAL then
  begin
    case function_loaded[id].argnumb of
      5:  Result.val := TStd_R5_R(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4]);
      6:  Result.val := TStd_R6_R(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5]);
      7:  Result.val := TStd_R7_R(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6]);
      8:  Result.val := TStd_R8_R(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6], rarg[7]);
      9:  Result.val := TStd_R9_R(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6], rarg[7], rarg[8]);
      10: Result.val := TStd_R10_R(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6], rarg[7], rarg[8], rarg[9]);
      11: Result.val := TStd_R11_R(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6], rarg[7], rarg[8], rarg[9], rarg[10]);
      12: Result.val := TStd_R12_R(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6], rarg[7], rarg[8], rarg[9], rarg[10], rarg[11]);
      13: Result.val := TStd_R13_R(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6], rarg[7], rarg[8], rarg[9], rarg[10], rarg[11], rarg[12]);
      14: Result.val := TStd_R14_R(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6], rarg[7], rarg[8], rarg[9], rarg[10], rarg[11], rarg[12], rarg[13]);
      15: Result.val := TStd_R15_R(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6], rarg[7], rarg[8], rarg[9], rarg[10], rarg[11], rarg[12], rarg[13], rarg[14]);
      16: Result.val := TStd_R16_R(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6], rarg[7], rarg[8], rarg[9], rarg[10], rarg[11], rarg[12], rarg[13], rarg[14], rarg[15]);
    end;
  end
  else
  begin
    case function_loaded[id].argnumb of
      5:  Result.str := string(TStd_R5_S(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4]));
      6:  Result.str := string(TStd_R6_S(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5]));
      7:  Result.str := string(TStd_R7_S(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6]));
      8:  Result.str := string(TStd_R8_S(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6], rarg[7]));
      9:  Result.str := string(TStd_R9_S(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6], rarg[7], rarg[8]));
      10: Result.str := string(TStd_R10_S(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6], rarg[7], rarg[8], rarg[9]));
      11: Result.str := string(TStd_R11_S(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6], rarg[7], rarg[8], rarg[9], rarg[10]));
      12: Result.str := string(TStd_R12_S(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6], rarg[7], rarg[8], rarg[9], rarg[10], rarg[11]));
      13: Result.str := string(TStd_R13_S(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6], rarg[7], rarg[8], rarg[9], rarg[10], rarg[11], rarg[12]));
      14: Result.str := string(TStd_R14_S(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6], rarg[7], rarg[8], rarg[9], rarg[10], rarg[11], rarg[12], rarg[13]));
      15: Result.str := string(TStd_R15_S(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6], rarg[7], rarg[8], rarg[9], rarg[10], rarg[11], rarg[12], rarg[13], rarg[14]));
      16: Result.str := string(TStd_R16_S(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6], rarg[7], rarg[8], rarg[9], rarg[10], rarg[11], rarg[12], rarg[13], rarg[14], rarg[15]));
    end;
  end;
end;

function Call_Normal_Std(id: Integer; rarg: array of Real; sarg: array of PChar): RValue;
var
  code: Integer;
  fn: Pointer;
begin
  if function_loaded[id].restype <> VALUE_REAL then
    code := 2
  else
    code := 1;
  if function_loaded[id].argnumb > 0 then
  begin
    if function_loaded[id].argtype[0] <> VALUE_REAL then
      code := code + 20
    else
      code := code + 10;
  end;
  if function_loaded[id].argnumb > 1 then
  begin
    if function_loaded[id].argtype[1] <> VALUE_REAL then
      code := code + 200
    else
      code := code + 100;
  end;
  if function_loaded[id].argnumb > 2 then
  begin
    if function_loaded[id].argtype[2] <> VALUE_REAL then
      code := code + 2000
    else
      code := code + 1000;
  end;
  if function_loaded[id].argnumb > 3 then
  begin
    if function_loaded[id].argtype[3] <> VALUE_REAL then
      code := code + 20000
    else
      code := code + 10000;
  end;

  Result.kind := function_loaded[id].restype;
  fn := function_loaded[id].funcptr;

  case code of
    { 0 arguments }
    1:     Result.val := TStd_R(fn)();
    2:     Result.str := string(TStd_S(fn)());

    { 1 argument }
    11:    Result.val := TStd_R_R(fn)(rarg[0]);
    12:    Result.str := string(TStd_R_S(fn)(rarg[0]));
    21:    Result.val := TStd_S_R(fn)(sarg[0]);
    22:    Result.str := string(TStd_S_S(fn)(sarg[0]));

    { 2 arguments }
    111:   Result.val := TStd_RR_R(fn)(rarg[0], rarg[1]);
    112:   Result.str := string(TStd_RR_S(fn)(rarg[0], rarg[1]));
    121:   Result.val := TStd_SR_R(fn)(sarg[0], rarg[1]);
    122:   Result.str := string(TStd_SR_S(fn)(sarg[0], rarg[1]));
    211:   Result.val := TStd_RS_R(fn)(rarg[0], sarg[1]);
    212:   Result.str := string(TStd_RS_S(fn)(rarg[0], sarg[1]));
    221:   Result.val := TStd_SS_R(fn)(sarg[0], sarg[1]);
    222:   Result.str := string(TStd_SS_S(fn)(sarg[0], sarg[1]));

    { 3 arguments }
    1111:  Result.val := TStd_RRR_R(fn)(rarg[0], rarg[1], rarg[2]);
    1112:  Result.str := string(TStd_RRR_S(fn)(rarg[0], rarg[1], rarg[2]));
    1121:  Result.val := TStd_SRR_R(fn)(sarg[0], rarg[1], rarg[2]);
    1122:  Result.str := string(TStd_SRR_S(fn)(sarg[0], rarg[1], rarg[2]));
    1211:  Result.val := TStd_RSR_R(fn)(rarg[0], sarg[1], rarg[2]);
    1212:  Result.str := string(TStd_RSR_S(fn)(rarg[0], sarg[1], rarg[2]));
    1221:  Result.val := TStd_SSR_R(fn)(sarg[0], sarg[1], rarg[2]);
    1222:  Result.str := string(TStd_SSR_S(fn)(sarg[0], sarg[1], rarg[2]));
    2111:  Result.val := TStd_RRS_R(fn)(rarg[0], rarg[1], sarg[2]);
    2112:  Result.str := string(TStd_RRS_S(fn)(rarg[0], rarg[1], sarg[2]));
    2121:  Result.val := TStd_SRS_R(fn)(sarg[0], rarg[1], sarg[2]);
    2122:  Result.str := string(TStd_SRS_S(fn)(sarg[0], rarg[1], sarg[2]));
    2211:  Result.val := TStd_RSS_R(fn)(rarg[0], sarg[1], sarg[2]);
    2212:  Result.str := string(TStd_RSS_S(fn)(rarg[0], sarg[1], sarg[2]));
    2221:  Result.val := TStd_SSS_R(fn)(sarg[0], sarg[1], sarg[2]);
    2222:  Result.str := string(TStd_SSS_S(fn)(sarg[0], sarg[1], sarg[2]));

    { 4 arguments }
    11111: Result.val := TStd_RRRR_R(fn)(rarg[0], rarg[1], rarg[2], rarg[3]);
    11112: Result.str := string(TStd_RRRR_S(fn)(rarg[0], rarg[1], rarg[2], rarg[3]));
    11121: Result.val := TStd_SRRR_R(fn)(sarg[0], rarg[1], rarg[2], rarg[3]);
    11122: Result.str := string(TStd_SRRR_S(fn)(sarg[0], rarg[1], rarg[2], rarg[3]));
    11211: Result.val := TStd_RSRR_R(fn)(rarg[0], sarg[1], rarg[2], rarg[3]);
    11212: Result.str := string(TStd_RSRR_S(fn)(rarg[0], sarg[1], rarg[2], rarg[3]));
    11221: Result.val := TStd_SSRR_R(fn)(sarg[0], sarg[1], rarg[2], rarg[3]);
    11222: Result.str := string(TStd_SSRR_S(fn)(sarg[0], sarg[1], rarg[2], rarg[3]));
    12111: Result.val := TStd_RRSR_R(fn)(rarg[0], rarg[1], sarg[2], rarg[3]);
    12112: Result.str := string(TStd_RRSR_S(fn)(rarg[0], rarg[1], sarg[2], rarg[3]));
    12121: Result.val := TStd_SRSR_R(fn)(sarg[0], rarg[1], sarg[2], rarg[3]);
    12122: Result.str := string(TStd_SRSR_S(fn)(sarg[0], rarg[1], sarg[2], rarg[3]));
    12211: Result.val := TStd_RSSR_R(fn)(rarg[0], sarg[1], sarg[2], rarg[3]);
    12212: Result.str := string(TStd_RSSR_S(fn)(rarg[0], sarg[1], sarg[2], rarg[3]));
    12221: Result.val := TStd_SSSR_R(fn)(sarg[0], sarg[1], sarg[2], rarg[3]);
    12222: Result.str := string(TStd_SSSR_S(fn)(sarg[0], sarg[1], sarg[2], rarg[3]));
    21111: Result.val := TStd_RRRS_R(fn)(rarg[0], rarg[1], rarg[2], sarg[3]);
    21112: Result.str := string(TStd_RRRS_S(fn)(rarg[0], rarg[1], rarg[2], sarg[3]));
    21121: Result.val := TStd_SRRS_R(fn)(sarg[0], rarg[1], rarg[2], sarg[3]);
    21122: Result.str := string(TStd_SRRS_S(fn)(sarg[0], rarg[1], rarg[2], sarg[3]));
    21211: Result.val := TStd_RSRS_R(fn)(rarg[0], sarg[1], rarg[2], sarg[3]);
    21212: Result.str := string(TStd_RSRS_S(fn)(rarg[0], sarg[1], rarg[2], sarg[3]));
    21221: Result.val := TStd_SSRS_R(fn)(sarg[0], sarg[1], rarg[2], sarg[3]);
    21222: Result.str := string(TStd_SSRS_S(fn)(sarg[0], sarg[1], rarg[2], sarg[3]));
    22111: Result.val := TStd_RRSS_R(fn)(rarg[0], rarg[1], sarg[2], sarg[3]);
    22112: Result.str := string(TStd_RRSS_S(fn)(rarg[0], rarg[1], sarg[2], sarg[3]));
    22121: Result.val := TStd_SRSS_R(fn)(sarg[0], rarg[1], sarg[2], sarg[3]);
    22122: Result.str := string(TStd_SRSS_S(fn)(sarg[0], rarg[1], sarg[2], sarg[3]));
    22211: Result.val := TStd_RSSS_R(fn)(rarg[0], sarg[1], sarg[2], sarg[3]);
    22212: Result.str := string(TStd_RSSS_S(fn)(rarg[0], sarg[1], sarg[2], sarg[3]));
    22221: Result.val := TStd_SSSS_R(fn)(sarg[0], sarg[1], sarg[2], sarg[3]);
    22222: Result.str := string(TStd_SSSS_S(fn)(sarg[0], sarg[1], sarg[2], sarg[3]));
  end;
end;

function Call_Real(id: Integer; rarg: array of Real): RValue;
var
  fn: Pointer;
begin
  Result.kind := function_loaded[id].restype;
  fn := function_loaded[id].funcptr;
  if function_loaded[id].restype = VALUE_REAL then
  begin
    case function_loaded[id].argnumb of
      5:  Result.val := TCdecl_R5_R(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4]);
      6:  Result.val := TCdecl_R6_R(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5]);
      7:  Result.val := TCdecl_R7_R(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6]);
      8:  Result.val := TCdecl_R8_R(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6], rarg[7]);
      9:  Result.val := TCdecl_R9_R(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6], rarg[7], rarg[8]);
      10: Result.val := TCdecl_R10_R(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6], rarg[7], rarg[8], rarg[9]);
      11: Result.val := TCdecl_R11_R(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6], rarg[7], rarg[8], rarg[9], rarg[10]);
      12: Result.val := TCdecl_R12_R(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6], rarg[7], rarg[8], rarg[9], rarg[10], rarg[11]);
      13: Result.val := TCdecl_R13_R(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6], rarg[7], rarg[8], rarg[9], rarg[10], rarg[11], rarg[12]);
      14: Result.val := TCdecl_R14_R(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6], rarg[7], rarg[8], rarg[9], rarg[10], rarg[11], rarg[12], rarg[13]);
      15: Result.val := TCdecl_R15_R(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6], rarg[7], rarg[8], rarg[9], rarg[10], rarg[11], rarg[12], rarg[13], rarg[14]);
      16: Result.val := TCdecl_R16_R(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6], rarg[7], rarg[8], rarg[9], rarg[10], rarg[11], rarg[12], rarg[13], rarg[14], rarg[15]);
    end;
  end
  else
  begin
    case function_loaded[id].argnumb of
      5:  Result.str := string(TCdecl_R5_S(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4]));
      6:  Result.str := string(TCdecl_R6_S(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5]));
      7:  Result.str := string(TCdecl_R7_S(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6]));
      8:  Result.str := string(TCdecl_R8_S(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6], rarg[7]));
      9:  Result.str := string(TCdecl_R9_S(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6], rarg[7], rarg[8]));
      10: Result.str := string(TCdecl_R10_S(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6], rarg[7], rarg[8], rarg[9]));
      11: Result.str := string(TCdecl_R11_S(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6], rarg[7], rarg[8], rarg[9], rarg[10]));
      12: Result.str := string(TCdecl_R12_S(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6], rarg[7], rarg[8], rarg[9], rarg[10], rarg[11]));
      13: Result.str := string(TCdecl_R13_S(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6], rarg[7], rarg[8], rarg[9], rarg[10], rarg[11], rarg[12]));
      14: Result.str := string(TCdecl_R14_S(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6], rarg[7], rarg[8], rarg[9], rarg[10], rarg[11], rarg[12], rarg[13]));
      15: Result.str := string(TCdecl_R15_S(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6], rarg[7], rarg[8], rarg[9], rarg[10], rarg[11], rarg[12], rarg[13], rarg[14]));
      16: Result.str := string(TCdecl_R16_S(fn)(rarg[0], rarg[1], rarg[2], rarg[3], rarg[4], rarg[5], rarg[6], rarg[7], rarg[8], rarg[9], rarg[10], rarg[11], rarg[12], rarg[13], rarg[14], rarg[15]));
    end;
  end;
end;

function Call_Normal(id: Integer; rarg: array of Real; sarg: array of PChar): RValue;
var
  code: Integer;
  fn: Pointer;
begin
  if function_loaded[id].restype <> VALUE_REAL then
    code := 2
  else
    code := 1;
  if function_loaded[id].argnumb > 0 then
  begin
    if function_loaded[id].argtype[0] <> VALUE_REAL then
      code := code + 20
    else
      code := code + 10;
  end;
  if function_loaded[id].argnumb > 1 then
  begin
    if function_loaded[id].argtype[1] <> VALUE_REAL then
      code := code + 200
    else
      code := code + 100;
  end;
  if function_loaded[id].argnumb > 2 then
  begin
    if function_loaded[id].argtype[2] <> VALUE_REAL then
      code := code + 2000
    else
      code := code + 1000;
  end;
  if function_loaded[id].argnumb > 3 then
  begin
    if function_loaded[id].argtype[3] <> VALUE_REAL then
      code := code + 20000
    else
      code := code + 10000;
  end;

  Result.kind := function_loaded[id].restype;
  fn := function_loaded[id].funcptr;

  case code of
    { 0 arguments }
    1:     Result.val := TCdecl_R(fn)();
    2:     Result.str := string(TCdecl_S(fn)());

    { 1 argument }
    11:    Result.val := TCdecl_R_R(fn)(rarg[0]);
    12:    Result.str := string(TCdecl_R_S(fn)(rarg[0]));
    21:    Result.val := TCdecl_S_R(fn)(sarg[0]);
    22:    Result.str := string(TCdecl_S_S(fn)(sarg[0]));

    { 2 arguments }
    111:   Result.val := TCdecl_RR_R(fn)(rarg[0], rarg[1]);
    112:   Result.str := string(TCdecl_RR_S(fn)(rarg[0], rarg[1]));
    121:   Result.val := TCdecl_SR_R(fn)(sarg[0], rarg[1]);
    122:   Result.str := string(TCdecl_SR_S(fn)(sarg[0], rarg[1]));
    211:   Result.val := TCdecl_RS_R(fn)(rarg[0], sarg[1]);
    212:   Result.str := string(TCdecl_RS_S(fn)(rarg[0], sarg[1]));
    221:   Result.val := TCdecl_SS_R(fn)(sarg[0], sarg[1]);
    222:   Result.str := string(TCdecl_SS_S(fn)(sarg[0], sarg[1]));

    { 3 arguments }
    1111:  Result.val := TCdecl_RRR_R(fn)(rarg[0], rarg[1], rarg[2]);
    1112:  Result.str := string(TCdecl_RRR_S(fn)(rarg[0], rarg[1], rarg[2]));
    1121:  Result.val := TCdecl_SRR_R(fn)(sarg[0], rarg[1], rarg[2]);
    1122:  Result.str := string(TCdecl_SRR_S(fn)(sarg[0], rarg[1], rarg[2]));
    1211:  Result.val := TCdecl_RSR_R(fn)(rarg[0], sarg[1], rarg[2]);
    1212:  Result.str := string(TCdecl_RSR_S(fn)(rarg[0], sarg[1], rarg[2]));
    1221:  Result.val := TCdecl_SSR_R(fn)(sarg[0], sarg[1], rarg[2]);
    1222:  Result.str := string(TCdecl_SSR_S(fn)(sarg[0], sarg[1], rarg[2]));
    2111:  Result.val := TCdecl_RRS_R(fn)(rarg[0], rarg[1], sarg[2]);
    2112:  Result.str := string(TCdecl_RRS_S(fn)(rarg[0], rarg[1], sarg[2]));
    2121:  Result.val := TCdecl_SRS_R(fn)(sarg[0], rarg[1], sarg[2]);
    2122:  Result.str := string(TCdecl_SRS_S(fn)(sarg[0], rarg[1], sarg[2]));
    2211:  Result.val := TCdecl_RSS_R(fn)(rarg[0], sarg[1], sarg[2]);
    2212:  Result.str := string(TCdecl_RSS_S(fn)(rarg[0], sarg[1], sarg[2]));
    2221:  Result.val := TCdecl_SSS_R(fn)(sarg[0], sarg[1], sarg[2]);
    2222:  Result.str := string(TCdecl_SSS_S(fn)(sarg[0], sarg[1], sarg[2]));

    { 4 arguments }
    11111: Result.val := TCdecl_RRRR_R(fn)(rarg[0], rarg[1], rarg[2], rarg[3]);
    11112: Result.str := string(TCdecl_RRRR_S(fn)(rarg[0], rarg[1], rarg[2], rarg[3]));
    11121: Result.val := TCdecl_SRRR_R(fn)(sarg[0], rarg[1], rarg[2], rarg[3]);
    11122: Result.str := string(TCdecl_SRRR_S(fn)(sarg[0], rarg[1], rarg[2], rarg[3]));
    11211: Result.val := TCdecl_RSRR_R(fn)(rarg[0], sarg[1], rarg[2], rarg[3]);
    11212: Result.str := string(TCdecl_RSRR_S(fn)(rarg[0], sarg[1], rarg[2], rarg[3]));
    11221: Result.val := TCdecl_SSRR_R(fn)(sarg[0], sarg[1], rarg[2], rarg[3]);
    11222: Result.str := string(TCdecl_SSRR_S(fn)(sarg[0], sarg[1], rarg[2], rarg[3]));
    12111: Result.val := TCdecl_RRSR_R(fn)(rarg[0], rarg[1], sarg[2], rarg[3]);
    12112: Result.str := string(TCdecl_RRSR_S(fn)(rarg[0], rarg[1], sarg[2], rarg[3]));
    12121: Result.val := TCdecl_SRSR_R(fn)(sarg[0], rarg[1], sarg[2], rarg[3]);
    12122: Result.str := string(TCdecl_SRSR_S(fn)(sarg[0], rarg[1], sarg[2], rarg[3]));
    12211: Result.val := TCdecl_RSSR_R(fn)(rarg[0], sarg[1], sarg[2], rarg[3]);
    12212: Result.str := string(TCdecl_RSSR_S(fn)(rarg[0], sarg[1], sarg[2], rarg[3]));
    12221: Result.val := TCdecl_SSSR_R(fn)(sarg[0], sarg[1], sarg[2], rarg[3]);
    12222: Result.str := string(TCdecl_SSSR_S(fn)(sarg[0], sarg[1], sarg[2], rarg[3]));
    21111: Result.val := TCdecl_RRRS_R(fn)(rarg[0], rarg[1], rarg[2], sarg[3]);
    21112: Result.str := string(TCdecl_RRRS_S(fn)(rarg[0], rarg[1], rarg[2], sarg[3]));
    21121: Result.val := TCdecl_SRRS_R(fn)(sarg[0], rarg[1], rarg[2], sarg[3]);
    21122: Result.str := string(TCdecl_SRRS_S(fn)(sarg[0], rarg[1], rarg[2], sarg[3]));
    21211: Result.val := TCdecl_RSRS_R(fn)(rarg[0], sarg[1], rarg[2], sarg[3]);
    21212: Result.str := string(TCdecl_RSRS_S(fn)(rarg[0], sarg[1], rarg[2], sarg[3]));
    21221: Result.val := TCdecl_SSRS_R(fn)(sarg[0], sarg[1], rarg[2], sarg[3]);
    21222: Result.str := string(TCdecl_SSRS_S(fn)(sarg[0], sarg[1], rarg[2], sarg[3]));
    22111: Result.val := TCdecl_RRSS_R(fn)(rarg[0], rarg[1], sarg[2], sarg[3]);
    22112: Result.str := string(TCdecl_RRSS_S(fn)(rarg[0], rarg[1], sarg[2], sarg[3]));
    22121: Result.val := TCdecl_SRSS_R(fn)(sarg[0], rarg[1], sarg[2], sarg[3]);
    22122: Result.str := string(TCdecl_SRSS_S(fn)(sarg[0], rarg[1], sarg[2], sarg[3]));
    22211: Result.val := TCdecl_RSSS_R(fn)(rarg[0], sarg[1], sarg[2], sarg[3]);
    22212: Result.str := string(TCdecl_RSSS_S(fn)(rarg[0], sarg[1], sarg[2], sarg[3]));
    22221: Result.val := TCdecl_SSSS_R(fn)(sarg[0], sarg[1], sarg[2], sarg[3]);
    22222: Result.str := string(TCdecl_SSSS_S(fn)(sarg[0], sarg[1], sarg[2], sarg[3]));
  end;
end;

function DLL_Define(dname, fname: string; ctype, anumb: Integer; atype: array of Integer; rtype: Integer): Integer;
var
  i, idx: Integer;
  h: TLibHandle;
begin
  Result := -1;
  if (anumb < 0) or (anumb > 16) then
    Exit;
  if anumb > 4 then
  begin
    for i := 0 to anumb - 1 do
      if atype[i] <> ty_real then
        Exit;
  end;

  {$IFDEF DARWIN}
  dname := ExtractFilePath(dname) + 'lib' + ChangeFileExt(ExtractFileName(dname), '.dylib');
  {$ENDIF}

  h := NilHandle;
  for i := 0 to function_number - 1 do
    if CompareText(dname, function_loaded[i].dllname) = 0 then
      h := function_loaded[i].handle;

  if h = NilHandle then
    h := LoadLibrary(dname);
  if h = NilHandle then
  begin
    Result := -1;
    Exit;
  end;

  if Length(function_loaded) <= function_number then
    SetLength(function_loaded, function_number + 5);

  idx := function_number;
  function_loaded[idx].handle := h;
  function_loaded[idx].dllname := dname;
  function_loaded[idx].funcname := fname;
  function_loaded[idx].funcptr := GetProcedureAddress(h, fname);
  if function_loaded[idx].funcptr = nil then
  begin
    Result := -1;
    Exit;
  end;

  Inc(function_number);
  function_loaded[idx].calltype := ctype;
  function_loaded[idx].argnumb := anumb;
  for i := 0 to anumb - 1 do
    function_loaded[idx].argtype[i] := atype[i];
  function_loaded[idx].restype := rtype;
  Result := idx;
end;

function DLL_Call(id, anumb: Integer; arg: array of RValue): RValue;
var
  rarg: array[0..16] of Real;
  sarg: array[0..16] of PChar;
  i: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if (id < 0) or (id >= function_number) then
    Exit;
  if function_loaded[id].argnumb <> anumb then
    Exit;
  if function_loaded[id].handle = NilHandle then
    Exit;

  for i := 0 to High(rarg) do
  begin
    rarg[i] := 0.0;
    sarg[i] := '';
  end;

  for i := 0 to anumb - 1 do
  begin
    if i <= High(arg) then
    begin
      rarg[i] := arg[i].val;
      sarg[i] := PChar(arg[i].str);
    end
    else
    begin
      rarg[i] := 0.0;
      sarg[i] := '';
    end;
  end;

  if function_loaded[id].calltype = dll_stdcall then
  begin
    if anumb <= 4 then
      Result := Call_Normal_Std(id, rarg, sarg)
    else
      Result := Call_Real_Std(id, rarg);
  end
  else
  begin
    if anumb <= 4 then
      Result := Call_Normal(id, rarg, sarg)
    else
      Result := Call_Real(id, rarg);
  end;
end;

procedure DLL_Free(dname: string);
var
  freed: Boolean;
  i: Integer;
begin
  freed := False;
  for i := 0 to function_number - 1 do
  begin
    if (CompareText(dname, function_loaded[i].dllname) = 0) and
       (function_loaded[i].handle <> NilHandle) then
    begin
      if not freed then
        UnloadLibrary(function_loaded[i].handle);
      freed := True;
      function_loaded[i].handle := NilHandle;
    end;
  end;
end;

procedure DLL_Free_All;
var
  i: Integer;
begin
  for i := 0 to function_number - 1 do
    if function_loaded[i].handle <> NilHandle then
      DLL_Free(function_loaded[i].dllname);
end;

finalization
  DLL_Free_All;

end.
