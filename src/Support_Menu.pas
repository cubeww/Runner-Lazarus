unit Support_Menu;

{$mode delphi}

interface

uses
  SysUtils, Classes, Controls, Menus;

function Support_PopupMenuPos(x, y: Integer; str: string): Integer;
function Support_PopupMenu(str: string): Integer;

implementation

type
  CCallback = class
    procedure Click(Sender: TObject);
  end;

var
  TheItem: Integer;
  CB: CCallback;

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
  menu := TPopupMenu.Create(nil);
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
  menu.Free;
  Result := TheItem;
end;

function Support_PopupMenu(str: string): Integer;
var
  pt: TPoint;
begin
  pt := Mouse.CursorPos;
  Result := Support_PopupMenuPos(pt.x, pt.y, str);
end;

end.
