unit GIFReader;

{$mode delphi}

interface

uses
  SysUtils, Classes, Types, Math;

const
  psStarting = 0;
  psRunning = 1;
  psEnding = 2;

type
  TFColorA = packed record
    r, g, b, a: Byte;
  end;
  PFColorA = ^TFColorA;

  TFColorALine = array of TFColorA;
  TDynFPColorArray = array of TFColorA;

  TGifHeader = packed record
    Signature: array[0..2] of AnsiChar;
    Version: array[0..2] of AnsiChar;
    ScreenWidth: Word;
    ScreenHeight: Word;
    Packedbit: Byte;
    BackgroundColor: Byte;
    AspectRatio: Byte;
  end;

  TGifImageDescriptor = packed record
    Left: Word;
    Top: Word;
    Width: Word;
    Height: Word;
    Packedbit: Byte;
  end;

  TGifGraphicsControlExtension = packed record
    BlockSize: Byte;
    Packedbit: Byte;
    DelayTime: Word;
    ColorIndex: Byte;
    Terminator: Byte;
  end;

  TFPImgProgressEvent = procedure(Sender: TObject; Stage: Integer;
    PercentDone: Byte; RedrawNow: Boolean; const R: TRect;
    const Msg: string; var Continue: Boolean) of object;

  TGifImage = class
  public
    Disposal: Integer;
    Pos: TPoint;
    Width: Integer;
    Height: Integer;
    Lines: array of TFColorALine;
    constructor Create(AWidth, AHeight: Integer);
    procedure Draw(X, Y: Integer; Img: TGifImage);
    procedure Assign(Source: TGifImage);
    procedure FillRect(const R: TRect; Color: TFColorA);
  end;

  TFPCustomImageReader = class
  private
    FOnProgress: TFPImgProgressEvent;
  public
    procedure Progress(Stage: Integer; PercentDone: Byte; RedrawNow: Boolean;
      const R: TRect; const Msg: string; var Continue: Boolean); virtual;
    procedure InternalRead(Stream: TStream; var Img: TGifImage); virtual; abstract;
    function InternalCheck(Stream: TStream): Boolean; virtual; abstract;
    property OnProgress: TFPImgProgressEvent read FOnProgress write FOnProgress;
  end;

  TFPPalette = class
  private
    FData: TDynFPColorArray;
    FCount: Integer;
  public
    constructor Create(ACount: Integer);
    procedure Clear; virtual;
    procedure SetCount(Value: Integer);
    function Add(Value: TFColorA): Integer; virtual;
    property Count: Integer read FCount write SetCount;
    property Data: TDynFPColorArray read FData;
  end;

  TFPReaderGif = class(TFPCustomImageReader)
  private
    FAnimated: Boolean;
    FLoopCount: Integer;
    FIsNetscape: Boolean;
    FHeader: TGifHeader;
    FDescriptor: TGifImageDescriptor;
    FGraphicsCtrlExt: TGifGraphicsControlExtension;
    FTransparent: Boolean;
    FHasGraphicsCtrl: Boolean;
    FScanLine: PByte;
    FLineSize: LongInt;
    FPalette: TFPPalette;
    FWidth: LongInt;
    FHeight: LongInt;
    FInterlace: Boolean;
    FBitsPerPixel: Byte;
    FBackground: Byte;
    FResolution: Byte;
    FSaveTransColor: TFColorA;
    procedure ReadPalette(Stream: TStream; Size: Integer);
    function AnalyzeHeader: Boolean;
    procedure InternalReadNext(Stream: TStream; var Img: TGifImage);
    function SkipBlock(Stream: TStream): Byte;
  protected
    function ReadScanLine(Stream: TStream): Boolean; virtual;
    function WriteScanLine(Img: TGifImage): Boolean; virtual;
  public
    destructor Destroy; override;
    procedure InternalRead(Stream: TStream; var Img: TGifImage); override;
    function InternalCheck(Stream: TStream): Boolean; override;
    procedure ReadNext(Stream: TStream; BaseImg: TGifImage; var Img: TGifImage);
    property Header: TGifHeader read FHeader;
    property Animated: Boolean read FAnimated;
    property LoopCount: Integer read FLoopCount;
    property Transparent: Boolean read FTransparent;
    property Interlace: Boolean read FInterlace;
    property Width: LongInt read FWidth;
    property Height: LongInt read FHeight;
    property BitsPerPixel: Byte read FBitsPerPixel;
    property Background: Byte read FBackground;
    property Resolution: Byte read FResolution;
    property Palette: TFPPalette read FPalette;
  end;

const
  cla_Transparent: TFColorA = (r: 0; g: 0; b: 0; a: 0);

implementation

{ TGifImage }

constructor TGifImage.Create(AWidth, AHeight: Integer);
var
  i: Integer;
begin
  inherited Create;
  Width := AWidth;
  Height := AHeight;
  SetLength(Lines, Height);
  for i := 0 to Height - 1 do
    SetLength(Lines[i], Width);
end;

procedure TGifImage.Draw(X, Y: Integer; Img: TGifImage);
var
  i, j: Integer;
begin
  for j := 0 to Min(Img.Height - 1, Height - Y - 1) do
    for i := 0 to Min(Img.Width - 1, Width - X - 1) do
      if Img.Lines[j][i].a > 0 then
        Lines[Y + j][X + i] := Img.Lines[j][i];
end;

procedure TGifImage.Assign(Source: TGifImage);
var
  y: Integer;
begin
  for y := 0 to Min(Height, Source.Height) - 1 do
    Move(Source.Lines[y][0], Lines[y][0], (Min(Width, Source.Width) - 1) * SizeOf(TFColorA));
end;

procedure TGifImage.FillRect(const R: TRect; Color: TFColorA);
var
  y, w: Integer;
begin
  w := R.Right - R.Left;
  if R.Left + w > Width then
    w := Width - R.Left;
  for y := R.Top to Min(Height, R.Bottom) - 1 do
    FillDWord(Lines[y][R.Left], w, LongWord(Color));
end;

{ TFPCustomImageReader }

procedure TFPCustomImageReader.Progress(Stage: Integer; PercentDone: Byte;
  RedrawNow: Boolean; const R: TRect; const Msg: string; var Continue: Boolean);
begin
  if Assigned(FOnProgress) then
    FOnProgress(Self, Stage, PercentDone, RedrawNow, R, Msg, Continue);
end;

{ TFPPalette }

constructor TFPPalette.Create(ACount: Integer);
begin
  inherited Create;
end;

procedure TFPPalette.Clear;
begin
  SetLength(FData, 0);
  FCount := 0;
end;

procedure TFPPalette.SetCount(Value: Integer);
begin
  if Value > FCount then
  begin
    if Value >= 0 then
      FCount := Value
    else
      FCount := 0;
    SetLength(FData, FCount);
  end
  else
  begin
    if Value >= 0 then
      FCount := Value
    else
      FCount := 0;
  end;
end;

function TFPPalette.Add(Value: TFColorA): Integer;
var
  Cap, NewCap: Integer;
begin
  Cap := Length(FData);
  if FCount >= Cap then
  begin
    if Cap <> 0 then
      NewCap := Cap * 2
    else
      NewCap := 16;
    SetLength(FData, NewCap);
  end;
  Result := FCount;
  FData[Result] := Value;
  Inc(FCount);
end;

{ TFPReaderGif }

procedure TFPReaderGif.ReadPalette(Stream: TStream; Size: Integer);
type
  TRGB = packed record
    r, g, b: Byte;
  end;
var
  RGBEntry: TRGB;
  i: Integer;
  c: TFColorA;
begin
  FPalette.SetCount(0);
  for i := 0 to Size - 1 do
  begin
    Stream.Read(RGBEntry, SizeOf(RGBEntry));
    c.r := RGBEntry.r;
    c.g := RGBEntry.g;
    c.b := RGBEntry.b;
    c.a := $FF;
    FPalette.Add(c);
  end;
  if Size < 256 then
    SetLength(FPalette.FData, 256);
  for i := Size to 255 do
    FPalette.FData[i] := cla_Transparent;
end;

function TFPReaderGif.AnalyzeHeader: Boolean;
var
  c: TFColorA;
begin
  with FHeader do
  begin
    if (Signature = 'GIF') and ((Version = '87a') or (Version = '89a')) then
      ;
    FResolution := ((Packedbit and $70) shr 5) + 1;
    FBitsPerPixel := (Packedbit and 7) + 1;
    FBackground := BackgroundColor;
  end;
  with FDescriptor do
  begin
    FWidth := Width;
    FHeight := Height;
    FInterlace := (Packedbit and $40) = $40;
  end;
  FTransparent := FBackground <> 0;
  if FHasGraphicsCtrl then
  begin
    FTransparent := (FGraphicsCtrlExt.Packedbit and $01) <> 0;
    if FTransparent then
      FBackground := FGraphicsCtrlExt.ColorIndex;
  end;
  FLineSize := FWidth * (FHeight + 1);
  GetMem(FScanLine, FLineSize);
  if FTransparent then
  begin
    FSaveTransColor := FPalette.FData[FBackground];
    c := FSaveTransColor;
    c.a := 0;
    FPalette.FData[FBackground] := c;
  end;
  Result := True;
end;

procedure TFPReaderGif.InternalReadNext(Stream: TStream; var Img: TGifImage);
var
  Introducer: Byte;
begin
  Img := nil;
  ReAllocMem(FScanLine, 0);
  if FTransparent and (FBackground < FPalette.Count) then
    FPalette.FData[FBackground] := FSaveTransColor;
  FHasGraphicsCtrl := False;
  repeat
    Introducer := SkipBlock(Stream);
  until (Introducer = $2C) or (Introducer = $3B);
  if Introducer = $2C then
  begin
    Stream.Read(FDescriptor, SizeOf(FDescriptor));
    if (FDescriptor.Packedbit and $80) <> 0 then
      ReadPalette(Stream, 1 shl ((FDescriptor.Packedbit and $07) + 1));
    if AnalyzeHeader then
    begin
      Img := TGifImage.Create(FWidth, FHeight);
      Img.Disposal := FGraphicsCtrlExt.Packedbit shr 2;
      Img.Pos := Point(FDescriptor.Left, FDescriptor.Top);
      if not ReadScanLine(Stream) then Exit;
      if not WriteScanLine(Img) then Exit;
    end;
  end;
end;

procedure TFPReaderGif.ReadNext(Stream: TStream; BaseImg: TGifImage; var Img: TGifImage);
var
  SubImg: TGifImage;
begin
  InternalReadNext(Stream, SubImg);
  if SubImg <> nil then
  begin
    Img := TGifImage.Create(BaseImg.Width, BaseImg.Height);
    BaseImg.Draw(SubImg.Pos.X, SubImg.Pos.Y, SubImg);
    Img.Assign(BaseImg);
    case Img.Disposal of
      2:
        BaseImg.FillRect(
          Rect(SubImg.Pos.X, SubImg.Pos.Y, SubImg.Pos.X + SubImg.Width, SubImg.Pos.Y + SubImg.Height),
          cla_Transparent);
      3:
        BaseImg.FillRect(
          Rect(0, 0, BaseImg.Width, BaseImg.Height),
          cla_Transparent);
    end;
    SubImg.Free;
  end;
end;

procedure TFPReaderGif.InternalRead(Stream: TStream; var Img: TGifImage);
var
  Introducer: Byte;
  ColorTableSize: Integer;
  ImageCount: Integer;
  DoContinue: Boolean;
begin
  Img := nil;
  FAnimated := False;
  FLoopCount := 1;
  FHasGraphicsCtrl := False;
  if FPalette <> nil then
    FPalette.Clear
  else
    FPalette := TFPPalette.Create(0);
  ReAllocMem(FScanLine, 0);
  try
    DoContinue := True;
    Progress(psStarting, 0, False, Rect(0, 0, 0, 0), '', DoContinue);
    if not DoContinue then Exit;

    Stream.Position := 0;
    Stream.Read(FHeader, SizeOf(FHeader));
    Progress(psRunning, Byte(Trunc(Stream.Position / Stream.Size * 100.0)), False, Rect(0, 0, 0, 0), '', DoContinue);
    if not DoContinue then Exit;

    if (FHeader.Packedbit and $80) <> 0 then
    begin
      ColorTableSize := (FHeader.Packedbit and $07) + 1;
      ReadPalette(Stream, 1 shl ColorTableSize);
    end;

    ImageCount := 0;
    repeat
      repeat
        Introducer := SkipBlock(Stream);
      until (Introducer = $2C) or (Introducer = $3B);

      if Introducer = $3B then
      begin
        Stream.Position := Stream.Position - 1;
        Break;
      end;

      if Introducer = $2C then
      begin
        if ImageCount > 0 then
        begin
          FAnimated := True;
          Stream.Position := Stream.Position - 1;
          Break;
        end;
        Inc(ImageCount);
        Stream.Read(FDescriptor, SizeOf(FDescriptor));
        if (FDescriptor.Packedbit and $80) <> 0 then
        begin
          ColorTableSize := (FDescriptor.Packedbit and $07) + 1;
          ReadPalette(Stream, 1 shl ColorTableSize);
        end;
        if not AnalyzeHeader then Exit;

        Img := TGifImage.Create(FWidth, FHeight);
        Img.Disposal := FGraphicsCtrlExt.Packedbit shr 2;
        Img.Pos := Point(FDescriptor.Left, FDescriptor.Top);

        if not ReadScanLine(Stream) then Exit;
        if not WriteScanLine(Img) then Exit;
      end;
    until FAnimated;
  finally
  end;
  Progress(psEnding, 100, False, Rect(0, 0, FWidth, FHeight), '', DoContinue);
end;

function TFPReaderGif.ReadScanLine(Stream: TStream): Boolean;
var
  OldPos: LongInt;
  UnpackedSize, PackedSize: LongInt;
  I: LongInt;
  Data, Bits, Code: LongWord;
  SourcePtr: PByte;
  InCode: LongWord;
  CodeSize: LongWord;
  CodeMask: LongInt;
  FreeCode: LongWord;
  OldCode: LongInt;
  Prefix: array[0..4095] of LongWord;
  Suffix, Stack: array[0..4095] of Byte;
  StackPointer: PByte;
  DataComp, Target: PByte;
  B, FCodeSize, FinChar: Byte;
  ClearCode, EOICode: Word;
  DoContinue: Boolean;
begin
  Result := False;
  DataComp := nil;
  DoContinue := True;
  try
    FCodeSize := Stream.ReadByte;
    OldPos := Stream.Position;
    PackedSize := 0;
    repeat
      B := Stream.ReadByte;
      if B > 0 then
      begin
        Inc(PackedSize, B);
        Stream.Position := Stream.Position + B;
      end;
    until B = 0;

    Progress(psRunning, Byte(Trunc(Stream.Position / Stream.Size * 100.0)), False, Rect(0, 0, 0, 0), '', DoContinue);
    if not DoContinue then Exit;

    GetMem(DataComp, PackedSize);
    SourcePtr := DataComp;
    Stream.Position := OldPos;
    repeat
      B := Stream.ReadByte;
      if B > 0 then
      begin
        Stream.Read(SourcePtr^, B);
        Inc(SourcePtr, B);
      end;
    until B = 0;

    Progress(psRunning, Byte(Trunc(Stream.Position / Stream.Size * 100.0)), False, Rect(0, 0, 0, 0), '', DoContinue);
    if not DoContinue then Exit;

    SourcePtr := DataComp;
    Target := FScanLine;
    CodeSize := FCodeSize + 1;
    ClearCode := 1 shl FCodeSize;
    EOICode := ClearCode + 1;
    FreeCode := ClearCode + 2;
    OldCode := 4096;
    CodeMask := (1 shl CodeSize) - 1;
    UnpackedSize := FWidth * FHeight;

    for I := 0 to ClearCode - 1 do
    begin
      Prefix[I] := 4096;
      Suffix[I] := I;
    end;

    StackPointer := @Stack[0];
    FinChar := 0;
    Data := 0;
    Bits := 0;

    while (UnpackedSize > 0) and (PackedSize > 0) do
    begin
      Inc(Data, LongWord(SourcePtr^) shl Bits);
      Inc(Bits, 8);
      while Bits >= CodeSize do
      begin
        Code := Data and LongWord(CodeMask);
        Data := Data shr CodeSize;
        Dec(Bits, CodeSize);
        if Code = EOICode then
          Break;
        if Code = ClearCode then
        begin
          CodeSize := FCodeSize + 1;
          CodeMask := (1 shl CodeSize) - 1;
          FreeCode := ClearCode + 2;
          OldCode := 4096;
        end
        else
        begin
          if Code > FreeCode then
            Break;
          if OldCode = 4096 then
          begin
            FinChar := Suffix[Code];
            Target^ := FinChar;
            Inc(Target);
            Dec(UnpackedSize);
            OldCode := Code;
          end
          else
          begin
            InCode := Code;
            if Code = FreeCode then
            begin
              StackPointer^ := FinChar;
              Inc(StackPointer);
              Code := OldCode;
            end;
            while Code > ClearCode do
            begin
              StackPointer^ := Suffix[Code];
              Inc(StackPointer);
              Code := Prefix[Code];
            end;
            FinChar := Suffix[Code];
            StackPointer^ := FinChar;
            Inc(StackPointer);
            Prefix[FreeCode] := OldCode;
            Suffix[FreeCode] := FinChar;
            if (FreeCode = LongWord(CodeMask)) and (CodeSize < 12) then
            begin
              Inc(CodeSize);
              CodeMask := (1 shl CodeSize) - 1;
            end;
            if FreeCode < 4095 then
              Inc(FreeCode);
            OldCode := InCode;
            repeat
              Dec(StackPointer);
              Target^ := StackPointer^;
              Inc(Target);
              Dec(UnpackedSize);
            until StackPointer = @Stack[0];
          end;
        end;
      end;
      Inc(SourcePtr);
      Dec(PackedSize);
    end;

    Progress(psRunning, Byte(Trunc(Stream.Position / Stream.Size * 100.0)), False, Rect(0, 0, 0, 0), '', DoContinue);
    if not DoContinue then Exit;
  finally
    if DataComp <> nil then
      FreeMem(DataComp);
  end;
  Result := True;
end;

function TFPReaderGif.WriteScanLine(Img: TGifImage): Boolean;
var
  X, Y: Integer;
  Pass, IncY: Byte;
  P: PByte;
  Line: TFColorALine;
begin
  P := FScanLine;
  if FInterlace then
  begin
    for Pass := 1 to 4 do
    begin
      case Pass of
        1: begin Y := 0; IncY := 8; end;
        2: begin Y := 4; IncY := 8; end;
        3: begin Y := 2; IncY := 4; end;
        4: begin Y := 1; IncY := 2; end;
      else
        begin Y := 0; IncY := 8; end;
      end;
      while Y < Img.Height do
      begin
        Line := Img.Lines[Y];
        for X := 0 to Img.Width - 1 do
        begin
          Line[X] := FPalette.FData[P^];
          Inc(P);
        end;
        Inc(Y, IncY);
      end;
    end;
  end
  else
  begin
    for Y := 0 to Img.Height - 1 do
      for X := 0 to Img.Width - 1 do
      begin
        Img.Lines[Y][X] := FPalette.FData[P^];
        Inc(P);
      end;
  end;
  Result := True;
end;

destructor TFPReaderGif.Destroy;
begin
  FPalette.Free;
  FPalette := nil;
  ReAllocMem(FScanLine, 0);
  inherited Destroy;
end;

function TFPReaderGif.InternalCheck(Stream: TStream): Boolean;
var
  OldPos: Int64;
begin
  try
    OldPos := Stream.Position;
    Stream.Read(FHeader, SizeOf(FHeader));
    Result := (FHeader.Signature = 'GIF') and
              ((FHeader.Version = '87a') or (FHeader.Version = '89a'));
    Stream.Position := OldPos;
  except
    Result := False;
  end;
end;

function TFPReaderGif.SkipBlock(Stream: TStream): Byte;
var
  Introducer: Byte;
  BlockSize: Byte;
  AppId: string;
begin
  AppId := '';
  Introducer := Stream.ReadByte;
  if Introducer = $21 then
  begin
    case Stream.ReadByte of
      $01:
        begin
          BlockSize := Stream.ReadByte;
          Stream.Position := Stream.Position + BlockSize;
          BlockSize := Stream.ReadByte;
          while BlockSize <> 0 do
          begin
            Stream.Position := Stream.Position + BlockSize;
            BlockSize := Stream.ReadByte;
          end;
        end;
      $F9:
        begin
          Stream.Read(FGraphicsCtrlExt, SizeOf(FGraphicsCtrlExt));
          FHasGraphicsCtrl := True;
        end;
      $FE:
        begin
          BlockSize := Stream.ReadByte;
          while BlockSize <> 0 do
          begin
            Stream.Position := Stream.Position + BlockSize;
            BlockSize := Stream.ReadByte;
          end;
        end;
      $FF:
        begin
          while True do
          begin
            BlockSize := Stream.ReadByte;
            if BlockSize = 11 then
            begin
              SetLength(AppId, BlockSize);
              Stream.Read(AppId[1], BlockSize);
              if AppId = 'NETSCAPE2.0' then
              begin
                FIsNetscape := True;
                BlockSize := Stream.ReadByte;
                if BlockSize = 3 then
                begin
                  if Stream.ReadByte = 1 then
                  begin
                    FAnimated := True;
                    FLoopCount := Stream.ReadWord;
                    if FLoopCount = $FFFF then
                      FLoopCount := 0;
                  end
                  else
                    Stream.ReadWord;
                  BlockSize := Stream.ReadByte;
                end;
              end;
            end;
            if BlockSize = 0 then
              Break;
            Stream.Position := Stream.Position + BlockSize;
          end;
        end;
    end;
  end;
  Result := Introducer;
end;

end.
