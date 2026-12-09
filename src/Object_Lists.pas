unit Object_Lists;

{$mode delphi}

interface

type
  TColPair = record
    o1, o2: Integer;
  end;

var
  Obj_Has_Event: array[0..10, 0..255] of array of Integer;
  Obj_Numb_Event: array[0..10, 0..255] of Integer;
  Obj_Col_Pairs: array of TColPair;
  Obj_Col_Numb: Integer = 0;

procedure Create_Object_Lists;

implementation

uses
  Object_Class, Object_Main;

procedure CreateColPairs;
var
  i, j: Integer;
  obj: CObject;
begin
  Obj_Col_Numb := 0;
  for i := 0 to Object_Number - 1 do
  begin
    if Object_Exists(i) then
    begin
      obj := Object_Data(i);
      for j := 0 to Object_Number - 1 do
      begin
        if obj.GetEventRecursive(4, j) <> nil then
        begin
          if Length(Obj_Col_Pairs) <= Obj_Col_Numb then
            SetLength(Obj_Col_Pairs, Obj_Col_Numb + 5);
          Obj_Col_Pairs[Obj_Col_Numb].o1 := i;
          Obj_Col_Pairs[Obj_Col_Numb].o2 := j;
          Inc(Obj_Col_Numb);
        end;
      end;
    end;
  end;
end;

procedure CreateList(evtype, maxnumb: Integer);
var
  i, j: Integer;
  obj: CObject;
begin
  for i := 0 to 255 do
    Obj_Numb_Event[evtype, i] := 0;
  for i := 0 to maxnumb do
  begin
    for j := 0 to Object_Number - 1 do
    begin
      obj := Object_Data(j);
      if (obj <> nil) and (obj.GetEventRecursive(evtype, i) <> nil) then
      begin
        if Length(Obj_Has_Event[evtype, i]) <= Obj_Numb_Event[evtype, i] then
          SetLength(Obj_Has_Event[evtype, i], Obj_Numb_Event[evtype, i] + 5);
        Obj_Has_Event[evtype, i][Obj_Numb_Event[evtype, i]] := j;
        Inc(Obj_Numb_Event[evtype, i]);
      end;
    end;
  end;
end;

procedure Create_Object_Lists;
begin
  CreateList(0, 0);
  CreateList(1, 0);
  CreateList(2, 12);
  CreateList(3, 16);
  CreateList(4, -1);
  CreateList(5, 128);
  CreateList(6, 128);
  CreateList(7, 128);
  CreateList(8, 0);
  CreateList(9, 128);
  CreateList(10, 128);
  CreateColPairs;
end;

end.
