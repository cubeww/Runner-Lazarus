unit Debug_Info;

{$mode delphi}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ComCtrls, StdCtrls;

type
  TDebugInfoForm = class(TForm)
    InfoMemo: TMemo;
    ToolBar1: TToolBar;
    SaveBtn: TToolButton;
    ToolButton3: TToolButton;
    PrintBtn: TToolButton;
    procedure CloseBtnClick(Sender: TObject);
    procedure SaveBtnClick(Sender: TObject);
    procedure PrintBtnClick(Sender: TObject);
  private
    { private declarations }
  public
    { public declarations }
  end;

implementation

uses
  Debug_Main;

{$R *.lfm}

procedure TDebugInfoForm.CloseBtnClick(Sender: TObject);
begin
  Close;
end;

procedure TDebugInfoForm.SaveBtnClick(Sender: TObject);
begin
  if DebugForm.SaveDialog1.Execute then
    InfoMemo.Lines.SaveToFile(DebugForm.SaveDialog1.FileName);
end;

procedure TDebugInfoForm.PrintBtnClick(Sender: TObject);
begin
  if DebugForm.PrintDialog1.Execute then
  begin
  end;
end;

end.
