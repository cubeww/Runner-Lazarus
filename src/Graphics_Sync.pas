unit Graphics_Sync;

{$mode delphi}

interface

procedure GR_WaitForBlank;

implementation

uses
  Windows, DirectDraw;

var
  SyncDD7: IDirectDraw7 = nil;

procedure GR_WaitForBlank;
var
  dd: IDirectDraw;
begin
  if SyncDD7 = nil then
  begin
    dd := nil;
    if Succeeded(DirectDrawCreate(nil, dd, nil)) and (dd <> nil) then
    begin
      if Failed(dd.QueryInterface(IID_IDirectDraw7, SyncDD7)) then
        SyncDD7 := nil;
      dd := nil;
    end;
  end;
  if SyncDD7 <> nil then
    SyncDD7.WaitForVerticalBlank(DDWAITVB_BLOCKBEGIN, 0);
end;

finalization
  SyncDD7 := nil;

end.
