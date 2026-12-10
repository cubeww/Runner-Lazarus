unit Run_Score;

{$mode delphi}

interface

uses
  Graphics;

var
  HighScore_Background: Integer = -1;
  HighScore_BackColor: TColor = clCream; // $00F0FBFF
  HighScore_Color1: TColor = clRed;      // $000000FF
  HighScore_Color2: TColor = clBlack;    // $00000000
  HighScore_FontName: string = 'Times New Roman';
  HighScore_FontSize: Integer = 12;
  HighScore_FontStyle: TFontStyles = [];
  HighScore_Border: Boolean = True;
  HighScore_Caption: string = 'Top Ten Players';
  HighScore_Nobody: string = '<nobody>';
  HighScore_Esc: string = 'press <Escape> to close';

procedure HighScore_Show(numb: Integer);
procedure HighScore_Clear;
function HighScore_Value(place: Integer): Integer;
function HighScore_Name(place: Integer): string;
procedure HighScore_Add(str: string; numb: Integer);

implementation

uses
  SysUtils, Classes, Registry, Forms, Controls, StdCtrls, ExtCtrls,
  Run_Global, Background_Main;

type
  TScoreForm = class(TForm)
  public
    BackImg: TImage;
    RankLabels: array[1..10] of TLabel;
    NameLabels: array[1..10] of TLabel;
    ScoreLabels: array[1..10] of TLabel;
    EscLabel: TLabel;
    procedure FormShow(Sender: TObject);
    procedure FormKeyPress(Sender: TObject; var Key: Char);
    constructor CreateScore;
  end;

var
  reg: TRegistry = nil;
  mainkey: string = '\Software\Game Maker\Scores\';
  ScoreForm: TScoreForm = nil;
  NewInd: Integer = -1;
  NewName: string = '';

function EncodeScore(name: string; val: Integer): string;
var
  a: array[1..1024] of Integer;
  i: Integer;
begin
  FillChar(a, SizeOf(a), 0);
  for i := 1 to 16 do
  begin
    a[i] := val mod 256;
    val := val div 256;
  end;
  for i := 1 to Length(name) do
    a[16 + i] := Ord(name[i]);
  for i := 1 to 1024 do
    a[i] := (a[i] + i + Game_ID) mod 256;
  Result := '';
  for i := 1 to Length(name) + 16 do
    Result := Result + Chr(65 + (a[i] div 16)) + Chr(65 + (a[i] mod 16));
end;

procedure DecodeScore(str: string; var name: string; var val: Integer);
var
  a: array[1..256] of Integer;
  i, m: Integer;
begin
  FillChar(a, SizeOf(a), 0);
  for i := 1 to Length(str) div 2 do
    a[i] := 16 * (Ord(str[2 * i - 1]) - 65) + (Ord(str[2 * i]) - 65);
  for i := 1 to 256 do
  begin
    a[i] := (a[i] - i - Game_ID) mod 256;
    if a[i] < 0 then
      a[i] := a[i] + 256;
  end;
  val := 0;
  m := 1;
  for i := 1 to 16 do
  begin
    val := val + m * a[i];
    m := m shl 8;
  end;
  name := '';
  for i := 17 to Length(str) div 2 do
    name := name + Chr(a[i]);
end;

procedure GetAll(place: Integer; var name: string; var val: Integer);
begin
  name := HighScore_Nobody;
  val := 0;
  if reg = nil then
    reg := TRegistry.Create;
  if reg.KeyExists(mainkey + IntToStr(Game_ID)) then
  begin
    reg.OpenKey(mainkey + IntToStr(Game_ID), True);
    if reg.ValueExists('Rank' + IntToStr(place)) then
      DecodeScore(reg.ReadString('Rank' + IntToStr(place)), name, val);
    reg.CloseKey;
  end;
end;

function GetName(place: Integer): string;
var
  val: Integer;
begin
  Result := '';
  GetAll(place, Result, val);
end;

function GetScore(place: Integer): Integer;
var
  name: string;
begin
  GetAll(place, name, Result);
end;

procedure SetAll(place: Integer; name: string; val: Integer);
begin
  if reg = nil then
    reg := TRegistry.Create;
  reg.OpenKey(mainkey + IntToStr(Game_ID), True);
  reg.WriteString('Rank' + IntToStr(place), EncodeScore(name, val));
  reg.CloseKey;
end;

{ TScoreForm }

constructor TScoreForm.CreateScore;
var
  i, y: Integer;
begin
  inherited CreateNew(nil, 0);
  ClientWidth := 366;
  ClientHeight := 360;
  Position := poScreenCenter;
  KeyPreview := True;
  OnShow := FormShow;
  OnKeyPress := FormKeyPress;

  BackImg := TImage.Create(Self);
  BackImg.Parent := Self;
  BackImg.Align := alClient;
  BackImg.Stretch := True;
  BackImg.Visible := False;

  y := 20;
  for i := 1 to 10 do
  begin
    RankLabels[i] := TLabel.Create(Self);
    RankLabels[i].Parent := Self;
    RankLabels[i].Left := 16;
    RankLabels[i].Top := y;
    RankLabels[i].Width := 32;
    RankLabels[i].AutoSize := False;
    RankLabels[i].Alignment := taRightJustify;
    RankLabels[i].Transparent := True;
    RankLabels[i].Caption := IntToStr(i) + '.';

    NameLabels[i] := TLabel.Create(Self);
    NameLabels[i].Parent := Self;
    NameLabels[i].Left := 58;
    NameLabels[i].Top := y;
    NameLabels[i].Width := 196;
    NameLabels[i].AutoSize := False;
    NameLabels[i].Transparent := True;

    ScoreLabels[i] := TLabel.Create(Self);
    ScoreLabels[i].Parent := Self;
    ScoreLabels[i].Left := 260;
    ScoreLabels[i].Top := y;
    ScoreLabels[i].Width := 90;
    ScoreLabels[i].AutoSize := False;
    ScoreLabels[i].Alignment := taRightJustify;
    ScoreLabels[i].Transparent := True;

    Inc(y, 30);
  end;

  EscLabel := TLabel.Create(Self);
  EscLabel.Parent := Self;
  EscLabel.Left := 8;
  EscLabel.Top := 332;
  EscLabel.Width := 350;
  EscLabel.AutoSize := False;
  EscLabel.Alignment := taCenter;
  EscLabel.Transparent := True;
end;

procedure TScoreForm.FormShow(Sender: TObject);
var
  i: Integer;
  bmp: TBitmap;
begin
  Color := HighScore_BackColor;
  BackImg.Visible := Background_Exists(HighScore_Background);
  if BackImg.Visible then
  begin
    bmp := Background_Data(HighScore_Background).GetBitmap24;
    if bmp <> nil then
    begin
      try
        BackImg.Picture.Bitmap.Assign(bmp);
      finally
        bmp.Free;
      end;
    end
    else
      BackImg.Visible := False;
  end;

  Caption := HighScore_Caption;
  EscLabel.Caption := HighScore_Esc;
  EscLabel.Font.Color := HighScore_Color2;

  for i := 1 to 10 do
  begin
    RankLabels[i].Font.Name := HighScore_FontName;
    RankLabels[i].Font.Size := HighScore_FontSize;
    RankLabels[i].Font.Style := HighScore_FontStyle;
    RankLabels[i].Font.Color := HighScore_Color2;

    NameLabels[i].Font.Name := HighScore_FontName;
    NameLabels[i].Font.Size := HighScore_FontSize;
    NameLabels[i].Font.Style := HighScore_FontStyle;
    NameLabels[i].Font.Color := HighScore_Color2;
    NameLabels[i].Caption := GetName(i);

    ScoreLabels[i].Font.Name := HighScore_FontName;
    ScoreLabels[i].Font.Size := HighScore_FontSize;
    ScoreLabels[i].Font.Style := HighScore_FontStyle;
    ScoreLabels[i].Font.Color := HighScore_Color2;
    ScoreLabels[i].Caption := IntToStr(GetScore(i));
  end;

  if (NewInd >= 1) and (NewInd <= 10) then
  begin
    RankLabels[NewInd].Font.Color := HighScore_Color1;
    NameLabels[NewInd].Font.Color := HighScore_Color1;
    ScoreLabels[NewInd].Font.Color := HighScore_Color1;
    NewName := '';
    NameLabels[NewInd].Caption := '|';
  end;
end;

procedure TScoreForm.FormKeyPress(Sender: TObject; var Key: Char);
begin
  if (Key = #27) or (Key = #13) then
  begin
    Close;
    Exit;
  end;
  if (NewInd >= 1) and (NewInd <= 10) then
  begin
    if Key = #8 then
    begin
      if Length(NewName) >= 1 then
      begin
        NewName := Copy(NewName, 1, Length(NewName) - 1);
        NameLabels[NewInd].Caption := NewName + '|';
      end;
    end
    else if Ord(Key) >= 32 then
    begin
      NewName := NewName + Key;
      NameLabels[NewInd].Caption := NewName + '|';
    end;
  end;
end;

procedure HighScore_Show(numb: Integer);
var
  i, j: Integer;
begin
  NewInd := -1;
  for i := 1 to 10 do
  begin
    if GetScore(i) < numb then
    begin
      NewInd := i;
      for j := 9 downto i do
        SetAll(j + 1, GetName(j), GetScore(j));
      SetAll(i, '', numb);
      Break;
    end;
  end;

  if ScoreForm = nil then
    ScoreForm := TScoreForm.CreateScore;

  if HighScore_Border then
    ScoreForm.BorderStyle := bsDialog
  else
    ScoreForm.BorderStyle := bsNone;

  ScoreForm.ShowModal;

  if NewInd > 0 then
    SetAll(NewInd, NewName, GetScore(NewInd));
end;

procedure HighScore_Clear;
var
  i: Integer;
begin
  for i := 1 to 10 do
    SetAll(i, HighScore_Nobody, 0);
end;

function HighScore_Value(place: Integer): Integer;
begin
  Result := GetScore(place);
end;

function HighScore_Name(place: Integer): string;
begin
  Result := GetName(place);
end;

procedure HighScore_Add(str: string; numb: Integer);
var
  i, j: Integer;
begin
  for i := 1 to 10 do
  begin
    if GetScore(i) < numb then
    begin
      for j := 9 downto i do
        SetAll(j + 1, GetName(j), GetScore(j));
      SetAll(i, str, numb);
      Exit;
    end;
  end;
end;

finalization
  if ScoreForm <> nil then
    FreeAndNil(ScoreForm);
  if reg <> nil then
    FreeAndNil(reg);

end.
