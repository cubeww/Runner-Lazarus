unit Support_Message;

{$mode delphi}

interface

uses
  Windows, Graphics;

var
  Splash_Caption: string = '';
  Splash_Fullscreen: Boolean = False;
  Splash_Border: Boolean = True;
  Splash_Top: Boolean = False;
  Splash_Color: TColor = clBlack;
  Splash_Main: Boolean = True;
  Splash_Scale: Real = -1.0;
  Splash_Cursor: Boolean = True;
  Splash_Interrupt: Boolean = True;
  Splash_StopKey: Boolean = True;
  Splash_StopMouse: Boolean = True;
  Splash_CloseButton: Boolean = True;
  Splash_Adapt: Boolean = False;
  Splash_X: Integer = -1;
  Splash_Y: Integer = -1;
  Splash_Width: Integer = 640;
  Splash_Height: Integer = 480;

procedure Message_Caption(str: string);
procedure Message_Border(border: Boolean);
procedure Message_Alpha(alpha: Real);
procedure Message_Background(bmp: TBitmap; transp: Boolean);
procedure Message_Buttons(bmp1, bmp2, bmp3: TBitmap; transp: Boolean);
procedure Message_TextFont(f: TFont);
procedure Message_ButtonFont(f: TFont);
procedure Message_InputFont(f: TFont);
procedure Message_TextCharset(tp, charset: Integer);
function Message_GetTextFont: TFont;
procedure Message_InputColor(col: TColor);
procedure Message_MouseColor(col: TColor);
procedure Message_Position(x, y: Integer);
procedure Message_FixedSize(w, h: Integer);
procedure Message_CalculatePositions(but1, but2, but3: string);
function Message_ShowMessage(str, but1, but2, but3: string): Integer;
function Message_ShowInput(str, def: string): string;

function Splash_IsVisible: Boolean;
procedure Splash_KeyUp(Key: Word);
procedure Splash_Close;
function Splash_ShowVideo(const fname: string; loop: Boolean): Boolean;
function Splash_ShowImage(const fname: string; delay: Integer): Boolean;
function Splash_ShowText(const fname: string; delay: Integer): Boolean;
function Splash_ShowWeb(const url: string; delay: Integer): Boolean;

implementation

uses
  Messages, MMSystem, ShellAPI, SysUtils, Classes, Types, Math,
  Forms, Controls, StdCtrls, ExtCtrls, Buttons,
  Graphics_Window, Run_Main;

const
  EM_STREAMIN      = WM_USER + 73;
  EM_SETBKGNDCOLOR = WM_USER + 67;
  SF_TEXT          = $0001;
  SF_RTF           = $0002;
  ES_MULTILINE     = $0004;
  ES_AUTOVSCROLL   = $0040;
  ES_READONLY      = $0800;

  { Default GameMaker 8.1 TMessageForm background (320x140 JPEG) and 3-state button strip (240x25 PNG) }
  MSG_DEFAULT_BG_JPG: array[0..2573] of Byte = (
    $FF, $D8, $FF, $E0, $00, $10, $4A, $46, $49, $46, $00, $01, $02, $01, $00, $48,
    $00, $48, $00, $00, $FF, $C0, $00, $11, $08, $00, $8C, $01, $40, $03, $01, $22,
    $00, $02, $11, $01, $03, $11, $01, $FF, $DB, $00, $84, $00, $05, $03, $03, $04,
    $03, $03, $05, $04, $04, $04, $05, $05, $05, $06, $07, $0D, $08, $07, $07, $07,
    $07, $10, $0B, $0C, $09, $0D, $13, $10, $14, $13, $12, $10, $12, $12, $15, $17,
    $1E, $19, $15, $16, $1C, $16, $12, $12, $1A, $23, $1A, $1C, $1F, $20, $21, $22,
    $21, $14, $19, $25, $27, $24, $20, $27, $1E, $21, $21, $20, $01, $05, $05, $05,
    $07, $06, $07, $0F, $08, $08, $0F, $20, $15, $12, $15, $15, $20, $20, $20, $20,
    $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20,
    $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20,
    $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $FF, $C4, $01,
    $A2, $00, $00, $01, $05, $01, $01, $01, $01, $01, $01, $00, $00, $00, $00, $00,
    $00, $00, $00, $01, $02, $03, $04, $05, $06, $07, $08, $09, $0A, $0B, $10, $00,
    $02, $01, $03, $03, $02, $04, $03, $05, $05, $04, $04, $00, $00, $01, $7D, $01,
    $02, $03, $00, $04, $11, $05, $12, $21, $31, $41, $06, $13, $51, $61, $07, $22,
    $71, $14, $32, $81, $91, $A1, $08, $23, $42, $B1, $C1, $15, $52, $D1, $F0, $24,
    $33, $62, $72, $82, $09, $0A, $16, $17, $18, $19, $1A, $25, $26, $27, $28, $29,
    $2A, $34, $35, $36, $37, $38, $39, $3A, $43, $44, $45, $46, $47, $48, $49, $4A,
    $53, $54, $55, $56, $57, $58, $59, $5A, $63, $64, $65, $66, $67, $68, $69, $6A,
    $73, $74, $75, $76, $77, $78, $79, $7A, $83, $84, $85, $86, $87, $88, $89, $8A,
    $92, $93, $94, $95, $96, $97, $98, $99, $9A, $A2, $A3, $A4, $A5, $A6, $A7, $A8,
    $A9, $AA, $B2, $B3, $B4, $B5, $B6, $B7, $B8, $B9, $BA, $C2, $C3, $C4, $C5, $C6,
    $C7, $C8, $C9, $CA, $D2, $D3, $D4, $D5, $D6, $D7, $D8, $D9, $DA, $E1, $E2, $E3,
    $E4, $E5, $E6, $E7, $E8, $E9, $EA, $F1, $F2, $F3, $F4, $F5, $F6, $F7, $F8, $F9,
    $FA, $01, $00, $03, $01, $01, $01, $01, $01, $01, $01, $01, $01, $00, $00, $00,
    $00, $00, $00, $01, $02, $03, $04, $05, $06, $07, $08, $09, $0A, $0B, $11, $00,
    $02, $01, $02, $04, $04, $03, $04, $07, $05, $04, $04, $00, $01, $02, $77, $00,
    $01, $02, $03, $11, $04, $05, $21, $31, $06, $12, $41, $51, $07, $61, $71, $13,
    $22, $32, $81, $08, $14, $42, $91, $A1, $B1, $C1, $09, $23, $33, $52, $F0, $15,
    $62, $72, $D1, $0A, $16, $24, $34, $E1, $25, $F1, $17, $18, $19, $1A, $26, $27,
    $28, $29, $2A, $35, $36, $37, $38, $39, $3A, $43, $44, $45, $46, $47, $48, $49,
    $4A, $53, $54, $55, $56, $57, $58, $59, $5A, $63, $64, $65, $66, $67, $68, $69,
    $6A, $73, $74, $75, $76, $77, $78, $79, $7A, $82, $83, $84, $85, $86, $87, $88,
    $89, $8A, $92, $93, $94, $95, $96, $97, $98, $99, $9A, $A2, $A3, $A4, $A5, $A6,
    $A7, $A8, $A9, $AA, $B2, $B3, $B4, $B5, $B6, $B7, $B8, $B9, $BA, $C2, $C3, $C4,
    $C5, $C6, $C7, $C8, $C9, $CA, $D2, $D3, $D4, $D5, $D6, $D7, $D8, $D9, $DA, $E2,
    $E3, $E4, $E5, $E6, $E7, $E8, $E9, $EA, $F2, $F3, $F4, $F5, $F6, $F7, $F8, $F9,
    $FA, $FF, $DA, $00, $0C, $03, $01, $00, $02, $11, $03, $11, $00, $3F, $00, $F0,
    $2F, $03, $78, $4F, $4E, $D6, $B4, $08, $EE, $6E, $50, $99, $32, $41, $23, $BD,
    $6E, $FF, $00, $C2, $BC, $D1, $FF, $00, $E7, $9B, $7E, $95, $0F, $C3, $0F, $F9,
    $15, $A2, $FF, $00, $78, $D7, $53, $40, $1C, $E7, $FC, $2B, $CD, $1F, $FE, $79,
    $B7, $E9, $47, $FC, $2B, $CD, $1F, $FE, $79, $B7, $E9, $5D, $1D, $14, $01, $CE,
    $7F, $C2, $BC, $D1, $FF, $00, $E7, $9B, $7E, $94, $7F, $C2, $BC, $D1, $FF, $00,
    $E7, $9B, $7E, $95, $D1, $D1, $40, $1C, $E7, $FC, $2B, $CD, $1F, $FE, $79, $B7,
    $E9, $47, $FC, $2B, $CD, $1F, $FE, $79, $B7, $E9, $5D, $1D, $14, $01, $CE, $7F,
    $C2, $BC, $D1, $FF, $00, $E7, $9B, $7E, $94, $7F, $C2, $BC, $D1, $FF, $00, $E7,
    $9B, $7E, $95, $D1, $D1, $40, $1C, $E7, $FC, $2B, $CD, $1F, $FE, $79, $B7, $E9,
    $47, $FC, $2B, $CD, $1F, $FE, $79, $B7, $E9, $5D, $1D, $14, $01, $CE, $7F, $C2,
    $BC, $D1, $FF, $00, $E7, $9B, $7E, $94, $7F, $C2, $BC, $D1, $FF, $00, $E7, $9B,
    $7E, $95, $D1, $D1, $40, $1C, $E7, $FC, $2B, $CD, $1F, $FE, $79, $B7, $E9, $47,
    $FC, $2B, $CD, $1F, $FE, $79, $B7, $E9, $5D, $1D, $14, $01, $CE, $7F, $C2, $BC,
    $D1, $FF, $00, $E7, $9B, $7E, $94, $7F, $C2, $BC, $D1, $FF, $00, $E7, $9B, $7E,
    $95, $D1, $D1, $40, $1C, $E7, $FC, $2B, $CD, $1F, $FE, $79, $B7, $E9, $47, $FC,
    $2B, $CD, $1F, $FE, $79, $B7, $E9, $5D, $1D, $14, $01, $CE, $7F, $C2, $BC, $D1,
    $FF, $00, $E7, $9B, $7E, $94, $7F, $C2, $BC, $D1, $FF, $00, $E7, $9B, $7E, $95,
    $D1, $D1, $40, $1C, $E7, $FC, $2B, $CD, $1F, $FE, $79, $B7, $E9, $47, $FC, $2B,
    $CD, $1F, $FE, $79, $B7, $E9, $5D, $1D, $14, $01, $CE, $7F, $C2, $BC, $D1, $FF,
    $00, $E7, $9B, $7E, $94, $7F, $C2, $BC, $D1, $FF, $00, $E7, $9B, $7E, $95, $D1,
    $D1, $40, $1C, $E7, $FC, $2B, $CD, $1F, $FE, $79, $B7, $E9, $47, $FC, $2B, $CD,
    $1F, $FE, $79, $B7, $E9, $5D, $1D, $14, $01, $CE, $7F, $C2, $BC, $D1, $FF, $00,
    $E7, $9B, $7E, $94, $7F, $C2, $BC, $D1, $FF, $00, $E7, $9B, $7E, $95, $D1, $D1,
    $40, $1C, $E7, $FC, $2B, $CD, $1F, $FE, $79, $B7, $E9, $47, $FC, $2B, $CD, $1F,
    $FE, $79, $B7, $E9, $5D, $1D, $14, $01, $CE, $7F, $C2, $BC, $D1, $FF, $00, $E7,
    $9B, $7E, $94, $7F, $C2, $BC, $D1, $FF, $00, $E7, $9B, $7E, $95, $D1, $D1, $40,
    $1C, $E7, $FC, $2B, $CD, $1F, $FE, $79, $B7, $E9, $47, $FC, $2B, $CD, $1F, $FE,
    $79, $B7, $E9, $5D, $1D, $14, $01, $CE, $7F, $C2, $BC, $D1, $FF, $00, $E7, $9B,
    $7E, $94, $7F, $C2, $BC, $D1, $FF, $00, $E7, $9B, $7E, $95, $D1, $D1, $40, $1C,
    $E7, $FC, $2B, $CD, $1F, $FE, $79, $B7, $E9, $5B, $7E, $10, $F8, $6B, $A1, $1B,
    $8B, $CB, $C7, $85, $9D, $EC, $ED, $FC, $E8, $94, $91, $8D, $DB, $D5, $79, $FC,
    $18, $FE, $38, $AB, $15, $BD, $E1, $1F, $F5, $1A, $C7, $FD, $78, $FF, $00, $ED,
    $58, $E8, $03, $CE, $3E, $18, $7F, $C8, $AD, $17, $FB, $C6, $BA, $9A, $E5, $BE,
    $18, $7F, $C8, $AD, $17, $FB, $C6, $BA, $9A, $00, $28, $A2, $8A, $00, $28, $A2,
    $8A, $00, $28, $A2, $8A, $00, $28, $A2, $8A, $00, $28, $A2, $8A, $00, $28, $A2,
    $8A, $00, $28, $A2, $8A, $00, $28, $A2, $8A, $00, $28, $A2, $8A, $00, $28, $A2,
    $8A, $00, $28, $A2, $8A, $00, $28, $A2, $8A, $00, $28, $A2, $8A, $00, $28, $A2,
    $8A, $00, $28, $A2, $8A, $00, $28, $A2, $8A, $00, $28, $A2, $8A, $00, $28, $A2,
    $8A, $00, $2B, $7B, $C2, $3F, $EA, $35, $8F, $FA, $F1, $FF, $00, $DA, $B1, $D6,
    $0D, $6F, $78, $47, $FD, $46, $B1, $FF, $00, $5E, $3F, $FB, $56, $3A, $00, $F3,
    $8F, $86, $1F, $F2, $2B, $45, $FE, $F1, $AE, $A6, $B9, $6F, $86, $1F, $F2, $2B,
    $45, $FE, $F1, $AE, $A6, $80, $0A, $28, $A2, $80, $0A, $28, $A2, $80, $0A, $28,
    $A2, $80, $0A, $28, $A2, $80, $0A, $28, $A2, $80, $0A, $28, $A2, $80, $0A, $28,
    $A2, $80, $0A, $28, $A2, $80, $0A, $28, $A2, $80, $0A, $28, $A2, $80, $0A, $28,
    $A2, $80, $0A, $28, $A2, $80, $0A, $28, $A2, $80, $0A, $28, $A2, $80, $0A, $28,
    $A2, $80, $0A, $28, $A2, $80, $0A, $28, $A2, $80, $0A, $28, $A2, $80, $0A, $DE,
    $F0, $8F, $FA, $8D, $63, $FE, $BC, $7F, $F6, $AC, $75, $83, $5B, $DE, $11, $FF,
    $00, $51, $AC, $7F, $D7, $8F, $FE, $D5, $8E, $80, $3C, $E3, $E1, $87, $FC, $8A,
    $D1, $7F, $BC, $6B, $A9, $AE, $5B, $E1, $87, $FC, $8A, $D1, $7F, $BC, $6B, $A9,
    $A0, $02, $8A, $28, $A0, $02, $8A, $28, $A0, $02, $8A, $28, $A0, $02, $8A, $28,
    $A0, $02, $8A, $28, $A0, $02, $8A, $28, $A0, $02, $8A, $28, $A0, $02, $8A, $28,
    $A0, $02, $8A, $28, $A0, $02, $8A, $28, $A0, $02, $8A, $28, $A0, $02, $8A, $28,
    $A0, $02, $8A, $28, $A0, $02, $8A, $28, $A0, $02, $8A, $28, $A0, $02, $8A, $28,
    $A0, $02, $8A, $28, $A0, $02, $8A, $28, $A0, $02, $B7, $BC, $23, $FE, $A3, $58,
    $FF, $00, $AF, $1F, $FD, $AB, $1D, $60, $D6, $F7, $84, $7F, $D4, $6B, $1F, $F5,
    $E3, $FF, $00, $B5, $63, $A0, $0F, $38, $F8, $61, $FF, $00, $22, $B4, $5F, $EF,
    $1A, $EA, $6B, $96, $F8, $61, $FF, $00, $22, $B4, $5F, $EF, $1A, $EA, $68, $00,
    $A2, $8A, $28, $00, $A2, $8A, $28, $00, $A2, $8A, $28, $00, $A2, $8A, $28, $00,
    $A2, $8A, $28, $00, $A2, $8A, $28, $00, $A2, $8A, $28, $00, $A2, $8A, $28, $00,
    $A2, $8A, $28, $00, $A2, $8A, $28, $00, $A2, $8A, $28, $00, $A2, $8A, $28, $00,
    $A2, $8A, $28, $00, $A2, $8A, $28, $00, $A2, $8A, $28, $00, $A2, $8A, $28, $00,
    $A2, $8A, $28, $00, $A2, $8A, $28, $00, $AD, $EF, $08, $FF, $00, $A8, $D6, $3F,
    $EB, $C7, $FF, $00, $6A, $C7, $58, $35, $BD, $E1, $1F, $F5, $1A, $C7, $FD, $78,
    $FF, $00, $ED, $58, $E8, $03, $CE, $3E, $18, $7F, $C8, $AD, $17, $FB, $C6, $BA,
    $9A, $E5, $BE, $18, $7F, $C8, $AD, $17, $FB, $C6, $BA, $9A, $00, $28, $A2, $8A,
    $00, $28, $A2, $8A, $00, $28, $A2, $8A, $00, $28, $A2, $8A, $00, $28, $A2, $8A,
    $00, $28, $A2, $8A, $00, $28, $A2, $8A, $00, $28, $A2, $8A, $00, $28, $A2, $8A,
    $00, $28, $A2, $8A, $00, $28, $A2, $8A, $00, $28, $A2, $8A, $00, $28, $A2, $8A,
    $00, $28, $A2, $8A, $00, $28, $A2, $8A, $00, $28, $A2, $8A, $00, $28, $A2, $8A,
    $00, $28, $A2, $8A, $00, $2B, $7B, $C2, $3F, $EA, $35, $8F, $FA, $F1, $FF, $00,
    $DA, $B1, $D6, $0D, $6F, $78, $47, $FD, $46, $B1, $FF, $00, $5E, $3F, $FB, $56,
    $3A, $00, $F3, $8F, $86, $1F, $F2, $2B, $45, $FE, $F1, $AE, $A6, $B9, $6F, $86,
    $1F, $F2, $2B, $45, $FE, $F1, $AE, $A6, $80, $0A, $28, $A2, $80, $0A, $28, $A2,
    $80, $0A, $28, $A2, $80, $0A, $28, $A2, $80, $0A, $28, $A2, $80, $0A, $28, $A2,
    $80, $0A, $28, $A2, $80, $0A, $28, $A2, $80, $0A, $28, $A2, $80, $0A, $28, $A2,
    $80, $0A, $28, $A2, $80, $0A, $28, $A2, $80, $0A, $28, $A2, $80, $0A, $28, $A2,
    $80, $0A, $28, $A2, $80, $0A, $28, $A2, $80, $0A, $28, $A2, $80, $0A, $28, $A2,
    $80, $0A, $DE, $F0, $8F, $FA, $8D, $63, $FE, $BC, $7F, $F6, $AC, $75, $83, $5B,
    $DE, $11, $FF, $00, $51, $AC, $7F, $D7, $8F, $FE, $D5, $8E, $80, $3C, $E3, $E1,
    $87, $FC, $8A, $D1, $7F, $BC, $6B, $A9, $AE, $5B, $E1, $87, $FC, $8A, $D1, $7F,
    $BC, $6B, $A9, $A0, $02, $8A, $28, $A0, $02, $8A, $28, $A0, $02, $8A, $28, $A0,
    $02, $8A, $28, $A0, $02, $8A, $28, $A0, $02, $8A, $28, $A0, $02, $8A, $28, $A0,
    $02, $8A, $28, $A0, $02, $8A, $28, $A0, $02, $8A, $28, $A0, $02, $8A, $28, $A0,
    $02, $8A, $28, $A0, $02, $8A, $28, $A0, $02, $8A, $28, $A0, $02, $8A, $28, $A0,
    $02, $8A, $28, $A0, $02, $8A, $28, $A0, $02, $8A, $28, $A0, $02, $B7, $BC, $23,
    $FE, $A3, $58, $FF, $00, $AF, $1F, $FD, $AB, $1D, $60, $D6, $F7, $84, $7F, $D4,
    $6B, $1F, $F5, $E3, $FF, $00, $B5, $63, $A0, $0F, $38, $F8, $61, $FF, $00, $22,
    $B4, $5F, $EF, $1A, $EA, $6A, $97, $83, $E1, $4D, $0B, $41, $82, $DA, $CD, $10,
    $21, $1B, $89, $78, $D5, $C9, $3F, $52, $3F, $4A, $D7, $FE, $D4, $B9, $FF, $00,
    $A6, $1F, $F7, $E1, $3F, $C2, $80, $2A, $D1, $56, $BF, $B5, $2E, $7F, $E9, $87,
    $FD, $F8, $4F, $F0, $A3, $FB, $52, $E7, $FE, $98, $7F, $DF, $84, $FF, $00, $0A,
    $00, $AB, $45, $5A, $FE, $D4, $B9, $FF, $00, $A6, $1F, $F7, $E1, $3F, $C2, $8F,
    $ED, $4B, $9F, $FA, $61, $FF, $00, $7E, $13, $FC, $28, $02, $AD, $15, $6B, $FB,
    $52, $E7, $FE, $98, $7F, $DF, $84, $FF, $00, $0A, $3F, $B5, $2E, $7F, $E9, $87,
    $FD, $F8, $4F, $F0, $A0, $0A, $B4, $55, $AF, $ED, $4B, $9F, $FA, $61, $FF, $00,
    $7E, $13, $FC, $28, $FE, $D4, $B9, $FF, $00, $A6, $1F, $F7, $E1, $3F, $C2, $80,
    $2A, $D1, $56, $BF, $B5, $2E, $7F, $E9, $87, $FD, $F8, $4F, $F0, $A3, $FB, $52,
    $E7, $FE, $98, $7F, $DF, $84, $FF, $00, $0A, $00, $AB, $45, $5A, $FE, $D4, $B9,
    $FF, $00, $A6, $1F, $F7, $E1, $3F, $C2, $8F, $ED, $4B, $9F, $FA, $61, $FF, $00,
    $7E, $13, $FC, $28, $02, $AD, $15, $6B, $FB, $52, $E7, $FE, $98, $7F, $DF, $84,
    $FF, $00, $0A, $3F, $B5, $2E, $7F, $E9, $87, $FD, $F8, $4F, $F0, $A0, $0A, $B4,
    $55, $AF, $ED, $4B, $9F, $FA, $61, $FF, $00, $7E, $13, $FC, $28, $FE, $D4, $B9,
    $FF, $00, $A6, $1F, $F7, $E1, $3F, $C2, $80, $2A, $D1, $56, $BF, $B5, $2E, $7F,
    $E9, $87, $FD, $F8, $4F, $F0, $A3, $FB, $52, $E7, $FE, $98, $7F, $DF, $84, $FF,
    $00, $0A, $00, $AB, $45, $5A, $FE, $D4, $B9, $FF, $00, $A6, $1F, $F7, $E1, $3F,
    $C2, $8F, $ED, $4B, $9F, $FA, $61, $FF, $00, $7E, $13, $FC, $28, $02, $AD, $15,
    $6B, $FB, $52, $E7, $FE, $98, $7F, $DF, $84, $FF, $00, $0A, $3F, $B5, $2E, $7F,
    $E9, $87, $FD, $F8, $4F, $F0, $A0, $0A, $B4, $55, $AF, $ED, $4B, $9F, $FA, $61,
    $FF, $00, $7E, $13, $FC, $28, $FE, $D4, $B9, $FF, $00, $A6, $1F, $F7, $E1, $3F,
    $C2, $80, $2A, $D1, $56, $BF, $B5, $2E, $7F, $E9, $87, $FD, $F8, $4F, $F0, $A3,
    $FB, $52, $E7, $FE, $98, $7F, $DF, $84, $FF, $00, $0A, $00, $AB, $45, $5A, $FE,
    $D4, $B9, $FF, $00, $A6, $1F, $F7, $E1, $3F, $C2, $8F, $ED, $4B, $9F, $FA, $61,
    $FF, $00, $7E, $13, $FC, $28, $02, $AD, $15, $6B, $FB, $52, $E7, $FE, $98, $7F,
    $DF, $84, $FF, $00, $0A, $3F, $B5, $2E, $7F, $E9, $87, $FD, $F8, $4F, $F0, $A0,
    $0A, $B4, $55, $AF, $ED, $4B, $9F, $FA, $61, $FF, $00, $7E, $13, $FC, $28, $FE,
    $D4, $B9, $FF, $00, $A6, $1F, $F7, $E1, $3F, $C2, $80, $2A, $D1, $56, $BF, $B5,
    $2E, $7F, $E9, $87, $FD, $F8, $4F, $F0, $A3, $FB, $52, $E7, $FE, $98, $7F, $DF,
    $84, $FF, $00, $0A, $00, $AB, $45, $5A, $FE, $D4, $B9, $FF, $00, $A6, $1F, $F7,
    $E1, $3F, $C2, $8F, $ED, $4B, $9F, $FA, $61, $FF, $00, $7E, $13, $FC, $28, $02,
    $AD, $6F, $78, $47, $FD, $46, $B1, $FF, $00, $5E, $3F, $FB, $56, $3A, $CB, $FE,
    $D4, $B9, $FF, $00, $A6, $1F, $F7, $E1, $3F, $C2, $B5, $BC, $27, $AA, $DC, $4D,
    $AC, $C3, $A7, $C8, $21, $36, $F7, $E4, $5B, $4E, $A2, $14, $04, $A9, $60, $72,
    $08, $19, $04, $10, $08, $23, $D3, $07, $20, $90, $40, $3F, $FF, $D9
  );

  MSG_DEFAULT_BTNS_PNG: array[0..292] of Byte = (
    $89, $50, $4E, $47, $0D, $0A, $1A, $0A, $00, $00, $00, $0D, $49, $48, $44, $52,
    $00, $00, $00, $F0, $00, $00, $00, $19, $08, $02, $00, $00, $00, $80, $7C, $34,
    $8F, $00, $00, $00, $EC, $49, $44, $41, $54, $78, $DA, $ED, $DB, $B1, $09, $83,
    $40, $14, $87, $F1, $67, $10, $D1, $CE, $94, $29, $AE, $11, $04, $11, $AE, $71,
    $04, $CB, $5B, $21, $43, $B8, $46, $A6, $B1, $74, $0C, $EB, $03, $C1, $C6, $C2,
    $52, $47, $48, $61, $08, $22, $19, $20, $DC, $FB, $7E, $95, $ED, $9F, $F7, $81,
    $D5, $45, $5D, $D7, $89, $26, $75, $DF, $AB, $DA, $6B, $AD, $55, $B5, $37, $16,
    $11, $EF, $BD, $86, $A9, $49, $92, $78, $EF, $6B, $91, $6D, $59, $94, $5C, $77,
    $10, $79, $59, $BB, $8D, $A3, $8A, $B5, $59, $36, $AC, $6B, $7C, $7C, $CF, $F3,
    $1C, $FC, $DE, $A2, $28, $CE, $97, $0E, $9E, $3B, $97, $BD, $EF, $4A, $F6, $C6,
    $3F, $EF, $1D, $9E, $AA, $AA, $2E, $3F, $22, $17, $F4, $75, $EF, $C6, $5C, $7E,
    $44, $2E, $CF, $43, $DE, $DB, $34, $C7, $8F, $E8, $26, $40, $40, $08, $1A, $04,
    $0D, $10, $34, $40, $D0, $00, $41, $83, $A0, $01, $82, $06, $08, $1A, $20, $68,
    $80, $A0, $41, $D0, $00, $41, $03, $04, $0D, $10, $34, $40, $D0, $20, $68, $80,
    $A0, $01, $F9, $8F, $47, $B2, $22, $E2, $9C, $53, $35, $FB, $69, $8C, $AE, $BD,
    $6D, $AB, $2B, $68, $25, $0F, $BF, $BF, $F4, $3C, $FC, $FE, $EC, $55, $F2, $F0,
    $5B, $24, $2A, $CB, $52, $D5, $69, $1F, $D3, $A4, $6A, $AF, $4D, $53, $55, $7B,
    $DF, $74, $81, $2F, $DE, $6A, $97, $66, $B0, $00, $00, $00, $00, $49, $45, $4E,
    $44, $AE, $42, $60, $82
  );

type
  TEditStreamCallback = function(dwCookie: DWORD_PTR; pbBuff: PByte; cb: LONG; var pcb: LONG): DWORD; stdcall;

  TEditStream = record
    dwCookie: DWORD_PTR;
    dwError: DWORD;
    pfnCallback: TEditStreamCallback;
  end;

  TRtfCtx = record
    Data: PByte;
    Size: Integer;
    Pos: Integer;
  end;
  PRtfCtx = ^TRtfCtx;

  { Custom 3-state image button matching gm81.exe TMyButton (0x5B5744) }
  TMyButton = class(TGraphicControl)
  private
    FImages: array[0..2] of TBitmap;
    FHasImages: Boolean;
    FTransp: Boolean;
    FHovered: Boolean;
    FPressed: Boolean;
    FMouseColor: TColor;
    FHotKey: Char;
  protected
    procedure Paint; override;
    procedure MouseEnter; override;
    procedure MouseLeave; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure SetImages(bmp1, bmp2, bmp3: TBitmap; transp: Boolean);
    procedure SetButtonText(const s: string);
    property MouseColor: TColor read FMouseColor write FMouseColor;
    property HotKey: Char read FHotKey;
  end;

  TMessageForm = class(TForm)
  public
    BackImg: TImage;
    MsgLabel: TLabel;
    InputEdit: TEdit;
    Btns: array[1..3] of TMyButton;
    FixedX, FixedY: Integer;
    FixedW, FixedH: Integer;
    ResultBtn: Integer;
    procedure ButtonClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormKeyPress(Sender: TObject; var Key: Char);
    procedure InputEditKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure LoadDefaultAssets;
    procedure CalculatePositions;
    constructor CreateMsg;
  end;

  TSplashForm = class(TForm)
  private
    FHostPanel: TPanel;
    FVideoPanel: TPanel;
    FImg: TImage;
    FMemo: TMemo;
    FRichWnd: HWND;
    FCloseBtn: TSpeedButton;
    FCloseTimer: TTimer;
    FRewindTimer: TTimer;
    FMciOpen: Boolean;
    FVideoLoop: Boolean;
    FPrevMainColor: TColor;
    FEmbeddedInMain: Boolean;
    procedure CloseSplashInternal;
    procedure SetupSplashCommon;
    procedure DestroyRichEdit;
  public
    procedure OnCloseBtnClick(Sender: TObject);
    procedure OnCloseTimer(Sender: TObject);
    procedure OnRewindTimer(Sender: TObject);
    procedure OnSplashMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure OnSplashKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure OnSplashClose(Sender: TObject; var CloseAction: TCloseAction);
    constructor CreateSplash;
    destructor Destroy; override;
  end;

var
  MsgForm: TMessageForm = nil;
  SplashForm: TSplashForm = nil;
  SplashActive: Boolean = False;
  SplashRichLib: HMODULE = 0;
  SplashRichClass: WideString = '';

function SplashRtfCallback(dwCookie: DWORD_PTR; pbBuff: PByte; cb: LONG; var pcb: LONG): DWORD; stdcall;
var
  ctx: PRtfCtx;
  avail: Integer;
begin
  ctx := PRtfCtx(dwCookie);
  avail := ctx^.Size - ctx^.Pos;
  if avail <= 0 then
  begin
    pcb := 0;
    Result := 0;
    Exit;
  end;
  if cb < avail then
    avail := cb;
  Move((ctx^.Data + ctx^.Pos)^, pbBuff^, avail);
  Inc(ctx^.Pos, avail);
  pcb := avail;
  Result := 0;
end;

procedure EnsureSplashRichEdit;
begin
  if SplashRichLib <> 0 then
    Exit;
  SplashRichLib := LoadLibraryW('msftedit.dll');
  if SplashRichLib <> 0 then
  begin
    SplashRichClass := 'RICHEDIT50W';
    Exit;
  end;
  SplashRichLib := LoadLibraryW('riched20.dll');
  if SplashRichLib <> 0 then
    SplashRichClass := 'RichEdit20W';
end;

function EnsureMsgForm: TMessageForm;
begin
  if MsgForm = nil then
    MsgForm := TMessageForm.CreateMsg;
  Result := MsgForm;
end;

function EnsureSplashForm: TSplashForm;
begin
  if SplashForm = nil then
    SplashForm := TSplashForm.CreateSplash;
  Result := SplashForm;
end;

{ TMyButton }

constructor TMyButton.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Width := 80;
  Height := 25;
  FHasImages := False;
  FTransp := False;
  FHovered := False;
  FPressed := False;
  FHotKey := #0;
  Font.Name := 'MS Sans Serif';
  Font.Size := 8;
  Font.Color := clWhite;
  Font.Style := [fsBold];
  FMouseColor := clWhite;
end;

destructor TMyButton.Destroy;
var
  i: Integer;
begin
  for i := 0 to 2 do
    FreeAndNil(FImages[i]);
  inherited Destroy;
end;

procedure TMyButton.SetImages(bmp1, bmp2, bmp3: TBitmap; transp: Boolean);
begin
  FreeAndNil(FImages[0]);
  FreeAndNil(FImages[1]);
  FreeAndNil(FImages[2]);
  FHasImages := False;
  FTransp := transp;
  if bmp1 = nil then
    Exit;

  FImages[0] := TBitmap.Create;
  FImages[0].Assign(bmp1);
  FImages[1] := TBitmap.Create;
  if bmp2 <> nil then
    FImages[1].Assign(bmp2)
  else
    FImages[1].Assign(bmp1);
  FImages[2] := TBitmap.Create;
  if bmp3 <> nil then
    FImages[2].Assign(bmp3)
  else
    FImages[2].Assign(FImages[1]);

  if (FImages[0].Width > 0) and (FImages[0].Height > 0) then
  begin
    Width := FImages[0].Width;
    Height := FImages[0].Height;
    if transp then
    begin
      FImages[0].Transparent := True;
      FImages[0].TransparentColor := FImages[0].Canvas.Pixels[0, FImages[0].Height - 1];
      FImages[1].Transparent := True;
      FImages[1].TransparentColor := FImages[1].Canvas.Pixels[0, FImages[1].Height - 1];
      FImages[2].Transparent := True;
      FImages[2].TransparentColor := FImages[2].Canvas.Pixels[0, FImages[2].Height - 1];
    end;
    FHasImages := True;
  end;
  Invalidate;
end;

procedure TMyButton.SetButtonText(const s: string);
var
  i: Integer;
begin
  FHotKey := #0;
  for i := 1 to Length(s) - 1 do
    if s[i] = '&' then
      FHotKey := UpCase(s[i + 1]);
  Caption := s;
  Invalidate;
end;

procedure TMyButton.MouseEnter;
begin
  inherited MouseEnter;
  FHovered := True;
  Invalidate;
end;

procedure TMyButton.MouseLeave;
begin
  inherited MouseLeave;
  FHovered := False;
  Invalidate;
end;

procedure TMyButton.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseDown(Button, Shift, X, Y);
  FPressed := True;
  Invalidate;
end;

procedure TMyButton.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseUp(Button, Shift, X, Y);
  FPressed := False;
  Invalidate;
end;

procedure TMyButton.Paint;
var
  rc: TRect;
  bmp: TBitmap;
  ws: WideString;
begin
  if not Visible then
    Exit;

  rc := ClientRect;
  if FHasImages then
  begin
    if FPressed and FHovered then
      bmp := FImages[2]
    else if FHovered then
      bmp := FImages[1]
    else
      bmp := FImages[0];
    if bmp <> nil then
      Canvas.Draw(0, 0, bmp);
  end
  else
  begin
    if FPressed and FHovered then
      Canvas.Brush.Color := clBtnShadow
    else if FHovered then
      Canvas.Brush.Color := cl3DLight
    else
      Canvas.Brush.Color := clBtnFace;
    Canvas.FillRect(rc);
    if FPressed and FHovered then
      DrawEdge(Canvas.Handle, rc, EDGE_SUNKEN, BF_RECT)
    else
      DrawEdge(Canvas.Handle, rc, EDGE_RAISED, BF_RECT);
  end;

  Canvas.Font.Assign(Font);
  if FHovered then
    Canvas.Font.Color := FMouseColor;
  Canvas.Brush.Style := bsClear;

  ws := UTF8Decode(Caption);
  DrawTextW(Canvas.Handle, PWideChar(ws), Length(ws), rc,
    DT_CENTER or DT_VCENTER or DT_SINGLELINE);
end;

{ TMessageForm }

procedure TMessageForm.LoadDefaultAssets;
var
  ms: TMemoryStream;
  jpg: TJPEGImage;
  png: TPortableNetworkGraphic;
  stripBmp: TBitmap;
  b0, b1, b2: TBitmap;
  i: Integer;
begin
  { Load authentic gm81.exe 320x140 beveled gray background }
  ms := TMemoryStream.Create;
  jpg := TJPEGImage.Create;
  try
    ms.WriteBuffer(MSG_DEFAULT_BG_JPG[0], SizeOf(MSG_DEFAULT_BG_JPG));
    ms.Position := 0;
    jpg.LoadFromStream(ms);
    BackImg.Picture.Bitmap.Assign(jpg);
    BackImg.Visible := True;
    BackImg.SendToBack;
  finally
    jpg.Free;
    ms.Free;
  end;

  { Load authentic gm81.exe 3-state 80x25 button bitmaps (gray / dark red / red) }
  ms := TMemoryStream.Create;
  png := TPortableNetworkGraphic.Create;
  stripBmp := TBitmap.Create;
  b0 := TBitmap.Create;
  b1 := TBitmap.Create;
  b2 := TBitmap.Create;
  try
    ms.WriteBuffer(MSG_DEFAULT_BTNS_PNG[0], SizeOf(MSG_DEFAULT_BTNS_PNG));
    ms.Position := 0;
    png.LoadFromStream(ms);
    stripBmp.Assign(png);

    b0.SetSize(80, 25);
    b0.Canvas.CopyRect(Rect(0, 0, 80, 25), stripBmp.Canvas, Rect(0, 0, 80, 25));
    b1.SetSize(80, 25);
    b1.Canvas.CopyRect(Rect(0, 0, 80, 25), stripBmp.Canvas, Rect(80, 0, 160, 25));
    b2.SetSize(80, 25);
    b2.Canvas.CopyRect(Rect(0, 0, 80, 25), stripBmp.Canvas, Rect(160, 0, 240, 25));

    for i := 1 to 3 do
      Btns[i].SetImages(b0, b1, b2, False);
  finally
    b2.Free;
    b1.Free;
    b0.Free;
    stripBmp.Free;
    png.Free;
    ms.Free;
  end;
end;

constructor TMessageForm.CreateMsg;
var
  i: Integer;
begin
  inherited CreateNew(nil, 0);
  { Matches gm81.exe TMESSAGEFORM.dfm: borderless by default }
  BorderStyle := bsNone;
  Position := poDesigned;
  FormStyle := fsStayOnTop;
  Color := clBtnFace;
  KeyPreview := True;
  Caption := '';
  FixedX := -1;
  FixedY := -1;
  FixedW := -1;
  FixedH := -1;
  ResultBtn := 0;

  OnKeyDown := FormKeyDown;
  OnKeyPress := FormKeyPress;

  BackImg := TImage.Create(Self);
  BackImg.Parent := Self;
  BackImg.Align := alClient;
  BackImg.Stretch := True;
  BackImg.Visible := True;

  MsgLabel := TLabel.Create(Self);
  MsgLabel.Parent := Self;
  MsgLabel.Left := 24;
  MsgLabel.Top := 16;
  MsgLabel.Width := 272;
  MsgLabel.AutoSize := True;
  MsgLabel.WordWrap := True;
  MsgLabel.Transparent := True;
  MsgLabel.Font.Name := 'MS Sans Serif';
  MsgLabel.Font.Size := 8;
  MsgLabel.Font.Color := clWhite;

  InputEdit := TEdit.Create(Self);
  InputEdit.Parent := Self;
  InputEdit.Left := 24;
  InputEdit.Top := 64;
  InputEdit.Width := 272;
  InputEdit.Height := 21;
  InputEdit.Visible := False;
  InputEdit.Color := TColor($003C3C3C);
  InputEdit.Font.Name := 'MS Sans Serif';
  InputEdit.Font.Size := 8;
  InputEdit.Font.Color := clWhite;
  InputEdit.OnKeyDown := InputEditKeyDown;

  for i := 1 to 3 do
  begin
    Btns[i] := TMyButton.Create(Self);
    Btns[i].Parent := Self;
    Btns[i].Tag := i;
    Btns[i].OnClick := ButtonClick;
    Btns[i].Visible := False;
  end;

  LoadDefaultAssets;
end;

procedure TMessageForm.ButtonClick(Sender: TObject);
begin
  ResultBtn := (Sender as TComponent).Tag;
  Close;
end;

procedure TMessageForm.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
  begin
    if InputEdit.Visible then
    begin
      ResultBtn := 0;
      Close;
    end
    else if Btns[3].Visible then
    begin
      ResultBtn := 3;
      Close;
    end
    else if Btns[2].Visible and (not Btns[1].Visible) then
    begin
      ResultBtn := 2;
      Close;
    end
    else
    begin
      ResultBtn := 0;
      Close;
    end;
  end
  else if Key = VK_RETURN then
  begin
    if InputEdit.Visible then
    begin
      ResultBtn := 1;
      Close;
    end
    else if Btns[2].Visible then
    begin
      ResultBtn := 2;
      Close;
    end
    else if Btns[1].Visible then
    begin
      ResultBtn := 1;
      Close;
    end
    else if Btns[3].Visible then
    begin
      ResultBtn := 3;
      Close;
    end;
  end
  else if (ssAlt in Shift) and (Key <> 0) then
  begin
    if Btns[1].Visible and (Btns[1].HotKey = UpCase(Chr(Key and $FF))) then
    begin
      ResultBtn := 1;
      Close;
    end
    else if Btns[2].Visible and (Btns[2].HotKey = UpCase(Chr(Key and $FF))) then
    begin
      ResultBtn := 2;
      Close;
    end
    else if Btns[3].Visible and (Btns[3].HotKey = UpCase(Chr(Key and $FF))) then
    begin
      ResultBtn := 3;
      Close;
    end;
  end;
end;

procedure TMessageForm.FormKeyPress(Sender: TObject; var Key: Char);
var
  i: Integer;
  ch: Char;
begin
  if InputEdit.Visible then
    Exit;
  ch := UpCase(Key);
  if ch <> #0 then
  begin
    for i := 1 to 3 do
    begin
      if Btns[i].Visible and (Btns[i].HotKey = ch) then
      begin
        ResultBtn := i;
        Close;
        Exit;
      end;
    end;
  end;
end;

procedure TMessageForm.InputEditKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    ResultBtn := 1;
    Close;
  end
  else if Key = VK_ESCAPE then
  begin
    ResultBtn := 0;
    Close;
  end;
end;

procedure TMessageForm.CalculatePositions;
var
  w, h, lblH: Integer;
  rc: TRect;
  ws: WideString;
begin
  if FixedW > 0 then
    w := FixedW
  else if BackImg.Visible and (BackImg.Picture.Width > 0) then
    w := BackImg.Picture.Width
  else
    w := 320;
  if w < 160 then
    w := 160;
  ClientWidth := w;

  MsgLabel.Left := 24;
  MsgLabel.Top := 16;
  MsgLabel.AutoSize := False;
  MsgLabel.Width := ClientWidth - 48;

  // Measure wrapped label height using GDI DrawTextW
  Canvas.Font.Assign(MsgLabel.Font);
  rc := Rect(0, 0, MsgLabel.Width, 0);
  ws := UTF8Decode(MsgLabel.Caption);
  if Length(ws) = 0 then
    lblH := 16
  else
  begin
    DrawTextW(Canvas.Handle, PWideChar(ws), Length(ws), rc, DT_CALCRECT or DT_WORDBREAK or DT_NOPREFIX);
    lblH := rc.Bottom - rc.Top + 4;
  end;
  if lblH < 16 then
    lblH := 16;
  MsgLabel.Height := lblH;

  if FixedH > 0 then
    h := FixedH
  else
  begin
    h := MsgLabel.Height + Btns[1].Height + 48;
    if InputEdit.Visible then
      h := h + InputEdit.Height + 16;
  end;
  ClientHeight := h;
  BackImg.SendToBack;

  Btns[1].Left := 24;
  Btns[1].Top := ClientHeight - 16 - Btns[1].Height;

  Btns[2].Left := (ClientWidth - Btns[2].Width) div 2;
  Btns[2].Top := ClientHeight - 16 - Btns[2].Height;

  Btns[3].Left := ClientWidth - Btns[3].Width - 24;
  Btns[3].Top := ClientHeight - 16 - Btns[3].Height;

  InputEdit.Left := 24;
  InputEdit.Width := ClientWidth - 48;
  InputEdit.Top := Btns[1].Top - InputEdit.Height - 16;

  if FixedX >= 0 then
    Left := FixedX
  else
    Left := (Screen.Width - Width) div 2;

  if FixedY >= 0 then
    Top := FixedY
  else
    Top := (Screen.Height - Height) div 2;
end;

{ Message API (matches gm81.exe 0x5B5DB0..0x5B62D0) }

procedure Message_Caption(str: string);
begin
  EnsureMsgForm.Caption := str;
end;

procedure Message_Border(border: Boolean);
begin
  if border then
    EnsureMsgForm.BorderStyle := bsDialog
  else
    EnsureMsgForm.BorderStyle := bsNone;
end;

procedure Message_Alpha(alpha: Real);
var
  a: Integer;
  f: TMessageForm;
begin
  f := EnsureMsgForm;
  a := Round(alpha * 255.0);
  if a < 0 then a := 0;
  if a > 255 then a := 255;
  f.AlphaBlendValue := Byte(a);
  f.AlphaBlend := (a < 255);
end;

procedure SetFormLayeredColorKey(frm: TForm; enable: Boolean; col: TColor);
var
  exStyle: LONG;
begin
  if frm = nil then Exit;
  frm.HandleNeeded;
  exStyle := GetWindowLong(frm.Handle, GWL_EXSTYLE);
  if enable then
  begin
    SetWindowLong(frm.Handle, GWL_EXSTYLE, exStyle or WS_EX_LAYERED);
    SetLayeredWindowAttributes(frm.Handle, ColorToRGB(col), frm.AlphaBlendValue, LWA_COLORKEY or LWA_ALPHA);
  end
  else if frm.AlphaBlend then
  begin
    SetWindowLong(frm.Handle, GWL_EXSTYLE, exStyle or WS_EX_LAYERED);
    SetLayeredWindowAttributes(frm.Handle, 0, frm.AlphaBlendValue, LWA_ALPHA);
  end
  else
    SetWindowLong(frm.Handle, GWL_EXSTYLE, exStyle and (not WS_EX_LAYERED));
end;

procedure Message_Background(bmp: TBitmap; transp: Boolean);
var
  f: TMessageForm;
begin
  f := EnsureMsgForm;
  if bmp <> nil then
  begin
    f.BackImg.Picture.Bitmap.Assign(bmp);
    f.BackImg.Visible := True;
    f.BackImg.SendToBack;
    if transp and (bmp.Width > 0) and (bmp.Height > 0) then
      SetFormLayeredColorKey(f, True, bmp.Canvas.Pixels[0, bmp.Height - 1])
    else
      SetFormLayeredColorKey(f, False, 0);
  end;
end;

procedure Message_Buttons(bmp1, bmp2, bmp3: TBitmap; transp: Boolean);
var
  f: TMessageForm;
  i: Integer;
begin
  f := EnsureMsgForm;
  for i := 1 to 3 do
    f.Btns[i].SetImages(bmp1, bmp2, bmp3, transp);
end;

procedure Message_TextFont(f: TFont);
begin
  if f <> nil then
    EnsureMsgForm.MsgLabel.Font.Assign(f);
end;

procedure Message_ButtonFont(f: TFont);
var
  mf: TMessageForm;
  i: Integer;
begin
  if f <> nil then
  begin
    mf := EnsureMsgForm;
    for i := 1 to 3 do
      mf.Btns[i].Font.Assign(f);
  end;
end;

procedure Message_InputFont(f: TFont);
begin
  if f <> nil then
    EnsureMsgForm.InputEdit.Font.Assign(f);
end;

procedure Message_TextCharset(tp, charset: Integer);
var
  mf: TMessageForm;
  i: Integer;
begin
  mf := EnsureMsgForm;
  case tp of
    0: mf.MsgLabel.Font.CharSet := TFontCharSet(charset);
    1:
      for i := 1 to 3 do
        mf.Btns[i].Font.CharSet := TFontCharSet(charset);
    2: mf.InputEdit.Font.CharSet := TFontCharSet(charset);
  end;
end;

function Message_GetTextFont: TFont;
begin
  Result := EnsureMsgForm.MsgLabel.Font;
end;

procedure Message_InputColor(col: TColor);
begin
  EnsureMsgForm.InputEdit.Color := col;
end;

procedure Message_MouseColor(col: TColor);
var
  mf: TMessageForm;
  i: Integer;
begin
  mf := EnsureMsgForm;
  for i := 1 to 3 do
    mf.Btns[i].MouseColor := col;
end;

procedure Message_Position(x, y: Integer);
var
  mf: TMessageForm;
begin
  mf := EnsureMsgForm;
  mf.FixedX := x;
  mf.FixedY := y;
end;

procedure Message_FixedSize(w, h: Integer);
var
  mf: TMessageForm;
begin
  mf := EnsureMsgForm;
  mf.FixedW := w;
  mf.FixedH := h;
end;

procedure Message_CalculatePositions(but1, but2, but3: string);
var
  mf: TMessageForm;
begin
  mf := EnsureMsgForm;
  mf.Btns[1].Visible := but1 <> '';
  mf.Btns[1].SetButtonText(but1);
  mf.Btns[2].Visible := but2 <> '';
  mf.Btns[2].SetButtonText(but2);
  mf.Btns[3].Visible := but3 <> '';
  mf.Btns[3].SetButtonText(but3);
  mf.CalculatePositions;
end;

function Message_ShowMessage(str, but1, but2, but3: string): Integer;
var
  mf: TMessageForm;
begin
  mf := EnsureMsgForm;
  mf.MsgLabel.Caption := StringReplace(str, #13, LineEnding, [rfReplaceAll]);
  mf.InputEdit.Visible := False;
  Message_CalculatePositions(but1, but2, but3);
  mf.ResultBtn := 0;
  mf.ShowModal;
  Result := mf.ResultBtn;
end;

function Message_ShowInput(str, def: string): string;
var
  mf: TMessageForm;
begin
  mf := EnsureMsgForm;
  mf.MsgLabel.Caption := StringReplace(str, #13, LineEnding, [rfReplaceAll]);
  mf.InputEdit.Text := def;
  mf.InputEdit.Visible := True;
  Message_CalculatePositions('', 'OK', '');
  mf.ResultBtn := 0;
  mf.ActiveControl := mf.InputEdit;
  mf.ShowModal;
  if mf.ResultBtn <> 0 then
    Result := mf.InputEdit.Text
  else
    Result := def;
end;

{ TSplashForm (matches gm81.exe 0x5F57A4..0x5F6490) }

constructor TSplashForm.CreateSplash;
begin
  inherited CreateNew(nil, 0);
  BorderStyle := bsSingle;
  Position := poScreenCenter;
  Width := 640;
  Height := 480;
  Color := clBlack;
  KeyPreview := True;
  FMciOpen := False;
  FVideoLoop := False;
  FEmbeddedInMain := False;
  FRichWnd := 0;

  OnKeyDown := OnSplashKeyDown;
  OnMouseDown := OnSplashMouseDown;
  OnClose := OnSplashClose;

  FHostPanel := TPanel.Create(Self);
  FHostPanel.Parent := Self;
  FHostPanel.BevelOuter := bvNone;
  FHostPanel.Color := clBlack;
  FHostPanel.Left := 0;
  FHostPanel.Top := 0;
  FHostPanel.Width := ClientWidth;
  FHostPanel.Height := ClientHeight;
  FHostPanel.OnMouseDown := OnSplashMouseDown;

  FVideoPanel := TPanel.Create(Self);
  FVideoPanel.Parent := FHostPanel;
  FVideoPanel.BevelOuter := bvNone;
  FVideoPanel.Color := clBlack;
  FVideoPanel.Visible := False;
  FVideoPanel.OnMouseDown := OnSplashMouseDown;

  FImg := TImage.Create(Self);
  FImg.Parent := FHostPanel;
  FImg.Visible := False;
  FImg.OnMouseDown := OnSplashMouseDown;

  FMemo := TMemo.Create(Self);
  FMemo.Parent := FHostPanel;
  FMemo.Visible := False;
  FMemo.ReadOnly := True;
  FMemo.ScrollBars := ssVertical;
  FMemo.WordWrap := True;
  FMemo.OnMouseDown := OnSplashMouseDown;

  FCloseBtn := TSpeedButton.Create(Self);
  FCloseBtn.Parent := FHostPanel;
  FCloseBtn.Caption := 'X';
  FCloseBtn.Width := 22;
  FCloseBtn.Height := 22;
  FCloseBtn.OnClick := OnCloseBtnClick;

  FCloseTimer := TTimer.Create(Self);
  FCloseTimer.Enabled := False;
  FCloseTimer.OnTimer := OnCloseTimer;

  FRewindTimer := TTimer.Create(Self);
  FRewindTimer.Enabled := False;
  FRewindTimer.Interval := 100;
  FRewindTimer.OnTimer := OnRewindTimer;
end;

destructor TSplashForm.Destroy;
begin
  CloseSplashInternal;
  inherited Destroy;
end;

procedure TSplashForm.DestroyRichEdit;
begin
  if FRichWnd <> 0 then
  begin
    DestroyWindow(FRichWnd);
    FRichWnd := 0;
  end;
end;

procedure TSplashForm.CloseSplashInternal;
var
  mainFrm: TForm;
begin
  FCloseTimer.Enabled := False;
  FRewindTimer.Enabled := False;
  if FMciOpen then
  begin
    mciSendStringW('stop gmsplash', nil, 0, 0);
    mciSendStringW('close gmsplash', nil, 0, 0);
    FMciOpen := False;
  end;
  DestroyRichEdit;
  FVideoPanel.Visible := False;
  FImg.Visible := False;
  FMemo.Visible := False;
  if FEmbeddedInMain then
  begin
    mainFrm := GR_Window_Get_Form;
    if mainFrm <> nil then
      mainFrm.Color := FPrevMainColor;
    FHostPanel.Parent := Self;
    FEmbeddedInMain := False;
  end;
  SplashActive := False;
end;

procedure TSplashForm.SetupSplashCommon;
var
  curs: TCursor;
  mainFrm: TForm;
begin
  CloseSplashInternal;
  if Splash_Cursor then
    curs := crDefault
  else
    curs := crNone;

  Cursor := curs;
  FHostPanel.Cursor := curs;
  FVideoPanel.Cursor := curs;
  FImg.Cursor := curs;
  FMemo.Cursor := curs;
  FCloseBtn.Cursor := curs;

  FVideoPanel.Visible := False;
  FImg.Visible := False;
  FMemo.Visible := False;

  mainFrm := GR_Window_Get_Form;
  if Splash_Main and (mainFrm <> nil) then
  begin
    FPrevMainColor := mainFrm.Color;
    mainFrm.Color := Splash_Color;
    FHostPanel.Parent := mainFrm;
    FHostPanel.Left := 0;
    FHostPanel.Top := 0;
    FHostPanel.Width := mainFrm.ClientWidth;
    FHostPanel.Height := mainFrm.ClientHeight;
    FEmbeddedInMain := True;
    SplashActive := True;
  end
  else
  begin
    FHostPanel.Parent := Self;
    FEmbeddedInMain := False;
    if Splash_Border then
      BorderStyle := bsSingle
    else
      BorderStyle := bsNone;
    if Splash_Top then
      FormStyle := fsStayOnTop
    else
      FormStyle := fsNormal;
    Caption := Splash_Caption;
    if Splash_Fullscreen then
    begin
      BorderStyle := bsNone;
      Left := 0;
      Top := 0;
      Width := Screen.Width;
      Height := Screen.Height;
    end
    else
    begin
      Width := Splash_Width;
      Height := Splash_Height;
      if Splash_X >= 0 then Left := Splash_X else Left := (Screen.Width - Width) div 2;
      if Splash_Y >= 0 then Top := Splash_Y else Top := (Screen.Height - Height) div 2;
    end;
    FHostPanel.Left := 0;
    FHostPanel.Top := 0;
    FHostPanel.Width := ClientWidth;
    FHostPanel.Height := ClientHeight;
  end;

  Color := Splash_Color;
  FHostPanel.Color := Splash_Color;
  FVideoPanel.Color := Splash_Color;

  FCloseBtn.Left := FHostPanel.Width - FCloseBtn.Width;
  FCloseBtn.Top := 0;
  FCloseBtn.Visible := Splash_CloseButton;
  FCloseBtn.BringToFront;
end;

procedure TSplashForm.OnCloseBtnClick(Sender: TObject);
begin
  if FEmbeddedInMain then
    CloseSplashInternal
  else
    Close;
end;

procedure TSplashForm.OnCloseTimer(Sender: TObject);
begin
  OnCloseBtnClick(Sender);
end;

procedure TSplashForm.OnRewindTimer(Sender: TObject);
var
  buf: array[0..63] of WideChar;
  modeStr: string;
begin
  if not FMciOpen then
  begin
    FRewindTimer.Enabled := False;
    Exit;
  end;
  FillChar(buf, SizeOf(buf), 0);
  if mciSendStringW('status gmsplash mode', @buf[0], 63, 0) = 0 then
  begin
    modeStr := LowerCase(Trim(UTF8Encode(WideString(PWideChar(@buf[0])))));
    if modeStr <> 'playing' then
    begin
      if FVideoLoop then
        mciSendStringW('play gmsplash from 0', nil, 0, 0)
      else
        OnCloseBtnClick(Sender);
    end;
  end;
end;

procedure TSplashForm.OnSplashMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Splash_StopMouse then
    OnCloseBtnClick(Sender);
end;

procedure TSplashForm.OnSplashKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Key = VK_ESCAPE) and Splash_StopKey then
    OnCloseBtnClick(Sender);
end;

procedure TSplashForm.OnSplashClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseSplashInternal;
end;

function Splash_IsVisible: Boolean;
begin
  Result := SplashActive;
end;

procedure Splash_KeyUp(Key: Word);
begin
  if not SplashActive then
    Exit;
  if (Key = 0) or ((Key = VK_ESCAPE) and Splash_StopKey) then
    Splash_Close;
end;

procedure Splash_Close;
begin
  if SplashForm <> nil then
    SplashForm.CloseSplashInternal;
end;

function Splash_ShowVideo(const fname: string; loop: Boolean): Boolean;
var
  sf: TSplashForm;
  cmd, wfn: WideString;
  buf: array[0..127] of WideChar;
  parts: TStringList;
  vw, vh, dw, dh: Integer;
  sc: Double;
begin
  Result := False;
  if (not FileExists(fname)) or (Length(fname) > 126) then
    Exit;

  sf := EnsureSplashForm;
  sf.SetupSplashCommon;
  sf.FVideoLoop := loop;
  sf.FVideoPanel.HandleNeeded;

  wfn := UTF8Decode(ExpandFileName(fname));
  cmd := 'open "' + wfn + '" alias gmsplash parent ' + WideString(IntToStr(sf.FVideoPanel.Handle)) + ' style child';
  if mciSendStringW(PWideChar(cmd), nil, 0, 0) <> 0 then
  begin
    sf.CloseSplashInternal;
    Exit;
  end;
  sf.FMciOpen := True;

  vw := sf.FHostPanel.Width;
  vh := sf.FHostPanel.Height;
  FillChar(buf, SizeOf(buf), 0);
  if mciSendStringW('where gmsplash source', @buf[0], 127, 0) = 0 then
  begin
    parts := TStringList.Create;
    try
      parts.Delimiter := ' ';
      parts.DelimitedText := Trim(UTF8Encode(WideString(PWideChar(@buf[0]))));
      if parts.Count >= 4 then
      begin
        vw := StrToIntDef(parts[2], vw);
        vh := StrToIntDef(parts[3], vh);
      end;
    finally
      parts.Free;
    end;
  end;
  if vw <= 0 then vw := 320;
  if vh <= 0 then vh := 240;

  if Splash_Scale > 0.0 then
    sc := Splash_Scale
  else
    sc := Min(sf.FHostPanel.Width / vw, sf.FHostPanel.Height / vh);

  dw := Round(vw * sc);
  dh := Round(vh * sc);
  sf.FVideoPanel.Width := dw;
  sf.FVideoPanel.Height := dh;
  sf.FVideoPanel.Left := (sf.FHostPanel.Width - dw) div 2;
  sf.FVideoPanel.Top := (sf.FHostPanel.Height - dh) div 2;

  if Splash_Adapt and (not sf.FEmbeddedInMain) and (not Splash_Fullscreen) then
  begin
    sf.ClientWidth := dw;
    sf.ClientHeight := dh;
    sf.FHostPanel.Width := dw;
    sf.FHostPanel.Height := dh;
    sf.FVideoPanel.Left := 0;
    sf.FVideoPanel.Top := 0;
  end;

  cmd := 'put gmsplash window at 0 0 ' + WideString(IntToStr(dw)) + ' ' + WideString(IntToStr(dh));
  mciSendStringW(PWideChar(cmd), nil, 0, 0);
  sf.FVideoPanel.Visible := True;
  sf.FCloseBtn.BringToFront;
  mciSendStringW('play gmsplash', nil, 0, 0);
  sf.FRewindTimer.Enabled := True;

  Result := True;
  if sf.FEmbeddedInMain then
  begin
    while SplashActive do
    begin
      Run_ProcessMessages;
      Sleep(10);
    end;
  end
  else if Splash_Interrupt then
    sf.ShowModal
  else
    sf.Show;
end;

function Splash_ShowImage(const fname: string; delay: Integer): Boolean;
var
  sf: TSplashForm;
  iw, ih, dw, dh: Integer;
  sc: Double;
begin
  Result := False;
  if not FileExists(fname) then
    Exit;

  sf := EnsureSplashForm;
  sf.SetupSplashCommon;
  try
    sf.FImg.Picture.LoadFromFile(fname);
  except
    sf.CloseSplashInternal;
    Exit;
  end;

  iw := sf.FImg.Picture.Width;
  ih := sf.FImg.Picture.Height;
  if (iw <= 0) or (ih <= 0) then
  begin
    sf.CloseSplashInternal;
    Exit;
  end;

  if Splash_Scale > 0.0 then
    sc := Splash_Scale
  else
    sc := Min(sf.FHostPanel.Width / iw, sf.FHostPanel.Height / ih);

  sf.FImg.Stretch := (sc <> 1.0);
  dw := Round(iw * sc);
  dh := Round(ih * sc);
  sf.FImg.Width := dw;
  sf.FImg.Height := dh;
  sf.FImg.Left := (sf.FHostPanel.Width - dw) div 2;
  sf.FImg.Top := (sf.FHostPanel.Height - dh) div 2;

  if Splash_Adapt and (not sf.FEmbeddedInMain) and (not Splash_Fullscreen) then
  begin
    sf.ClientWidth := dw;
    sf.ClientHeight := dh;
    sf.FHostPanel.Width := dw;
    sf.FHostPanel.Height := dh;
    sf.FImg.Left := 0;
    sf.FImg.Top := 0;
  end;

  sf.FImg.Visible := True;
  sf.FCloseBtn.BringToFront;
  sf.FCloseTimer.Enabled := delay > 0;
  if delay > 0 then
    sf.FCloseTimer.Interval := delay;

  Result := True;
  if sf.FEmbeddedInMain then
  begin
    while SplashActive do
    begin
      Run_ProcessMessages;
      Sleep(10);
    end;
  end
  else if Splash_Interrupt then
    sf.ShowModal
  else
    sf.Show;
end;

function Splash_ShowText(const fname: string; delay: Integer): Boolean;
var
  sf: TSplashForm;
  fs: TFileStream;
  data: TBytes;
  es: TEditStream;
  ctx: TRtfCtx;
  fmt: WPARAM;
  s: string;
  style: DWORD;
begin
  Result := False;
  if not FileExists(fname) then
    Exit;

  sf := EnsureSplashForm;
  sf.SetupSplashCommon;

  SetLength(data, 0);
  try
    fs := TFileStream.Create(fname, fmOpenRead or fmShareDenyNone);
    try
      SetLength(data, fs.Size);
      if fs.Size > 0 then
        fs.ReadBuffer(data[0], fs.Size);
    finally
      fs.Free;
    end;
  except
    sf.CloseSplashInternal;
    Exit;
  end;

  sf.FHostPanel.HandleNeeded;
  EnsureSplashRichEdit;
  if (SplashRichLib <> 0) and (SplashRichClass <> '') then
  begin
    style := WS_CHILD or WS_VISIBLE or WS_VSCROLL or ES_MULTILINE or ES_AUTOVSCROLL or ES_READONLY;
    sf.FRichWnd := CreateWindowExW(0, PWideChar(SplashRichClass), '', style,
      0, 0, sf.FHostPanel.Width, sf.FHostPanel.Height, sf.FHostPanel.Handle, 0, HInstance, nil);
    if sf.FRichWnd <> 0 then
    begin
      SendMessageW(sf.FRichWnd, EM_SETBKGNDCOLOR, 0, ColorToRGB(Splash_Color));
      if Length(data) > 0 then
      begin
        ctx.Data := @data[0];
        ctx.Size := Length(data);
        ctx.Pos := 0;
        es.dwCookie := DWORD_PTR(@ctx);
        es.dwError := 0;
        es.pfnCallback := SplashRtfCallback;
        if (Length(data) >= 5) and (data[0] = Ord('{')) and (data[1] = Ord('\')) and
           (data[2] = Ord('r')) and (data[3] = Ord('t')) and (data[4] = Ord('f')) then
          fmt := SF_RTF
        else
          fmt := SF_TEXT;
        SendMessageW(sf.FRichWnd, EM_STREAMIN, fmt, LPARAM(@es));
      end;
    end;
  end;

  if sf.FRichWnd = 0 then
  begin
    sf.FMemo.Align := alClient;
    sf.FMemo.Color := Splash_Color;
    SetLength(s, Length(data));
    if Length(data) > 0 then
      Move(data[0], s[1], Length(data));
    sf.FMemo.Text := s;
    sf.FMemo.Visible := True;
  end;

  sf.FCloseBtn.BringToFront;
  sf.FCloseTimer.Enabled := delay > 0;
  if delay > 0 then
    sf.FCloseTimer.Interval := delay;

  Result := True;
  if sf.FEmbeddedInMain then
  begin
    while SplashActive do
    begin
      Run_ProcessMessages;
      Sleep(10);
    end;
  end
  else if Splash_Interrupt then
    sf.ShowModal
  else
    sf.Show;
end;

function Splash_ShowWeb(const url: string; delay: Integer): Boolean;
var
  wurl: WideString;
begin
  Result := False;
  if url = '' then
    Exit;
  wurl := UTF8Decode(url);
  Result := ShellExecuteW(0, 'open', PWideChar(wurl), nil, nil, SW_SHOWNORMAL) > 32;
  if Result and (delay > 0) then
    Sleep(DWORD(delay));
end;

finalization
  if SplashForm <> nil then
    FreeAndNil(SplashForm);
  if MsgForm <> nil then
    FreeAndNil(MsgForm);
  if SplashRichLib <> 0 then
  begin
    FreeLibrary(SplashRichLib);
    SplashRichLib := 0;
  end;

end.
