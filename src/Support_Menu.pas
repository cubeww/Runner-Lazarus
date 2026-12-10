unit Support_Menu;

{$mode delphi}

interface

uses
  SysUtils, Classes, Controls, Menus;

function Support_PopupMenuPos(x, y: Integer; str: string): Integer;
function Support_PopupMenu(str: string): Integer;

implementation

uses
  Run_Main;

type
  CCallback = class
    procedure Click(Sender: TObject);
  end;

var
  TheItem: Integer = -1;
  CB: CCallback = nil;

procedure CCallback.Click(Sender: TObject);
begin
  TheItem := (Sender as TMenuItem).Tag;
end;

function Support_PopupMenuPos(x, y: Integer; str: string): Integer;
var
  menu: TPopupMenu;
  item: TMenuItem;
  idx, itemNum: Integer;
  cap: string;
begin
  if CB = nil then
    CB := CCallback.Create;
  menu := TPopupMenu.Create(nil);
  try
    idx := 1;
    itemNum := 0;
    while idx <= Length(str) do
    begin
      cap := '';
      while (idx <= Length(str)) and (str[idx] <> '|') do
      begin
        cap := cap + str[idx];
        Inc(idx);
      end;
      item := TMenuItem.Create(menu.Items);
      item.Caption := cap;
      if cap <> '-' then
      begin
        item.Tag := itemNum;
        item.OnClick := CB.Click;
        Inc(itemNum);
      end;
      menu.Items.Add(item);
      Inc(idx);
    end;
    TheItem := -1;
    menu.PopUp(x, y);
    Run_ProcessMessages;
    Result := TheItem;
  finally
    menu.Free;
  end;
end;

function Support_PopupMenu(str: string): Integer;
var
  pt: TPoint;
begin
  pt := Mouse.CursorPos;
  Result := Support_PopupMenuPos(pt.x, pt.y, str);
end;

finalization
  if CB <> nil then
    FreeAndNil(CB);

end.
