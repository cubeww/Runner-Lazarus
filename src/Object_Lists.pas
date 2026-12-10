unit Object_Lists;

{$mode delphi}

interface

type
  TColPair = record
    o1, o2: Integer;
  end;

var
  Obj_Has_Event: array[0..11] of array of array of Integer;
  Obj_Numb_Event: array[0..11] of array of Integer;
  Obj_Col_Pairs: array of TColPair;
  Obj_Col_Numb: Integer = 0;

procedure Create_Object_Lists;

implementation

uses
  Math, Object_Class, Object_Main, Trigger_Main;

procedure CreateColPairs;
var
  i, j: Integer;
  obj1, obj2: CObject;
begin
  Obj_Col_Numb := 0;
  for i := 0 to Object_Number - 1 do
  begin
    if Object_Exists(i) then
    begin
      obj1 := Object_Data(i);
      for j := i to Object_Number - 1 do
      begin
        if Object_Exists(j) then
        begin
          obj2 := Object_Data(j);
          if (obj1.GetEventRecursive(4, j) <> nil) or
             (obj2.GetEventRecursive(4, i) <> nil) then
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
end;

procedure CreateList(evtype, maxnumb: Integer);
var
  i, j, allocLen: Integer;
  obj: CObject;
begin
  allocLen := Max(256, maxnumb + 1);
  SetLength(Obj_Numb_Event[evtype], allocLen);
  SetLength(Obj_Has_Event[evtype], allocLen);
  for i := 0 to allocLen - 1 do
    Obj_Numb_Event[evtype][i] := 0;

  for i := 0 to maxnumb do
  begin
    for j := 0 to Object_Number - 1 do
    begin
      obj := Object_Data(j);
      if (obj <> nil) and (obj.GetEventRecursive(evtype, i) <> nil) then
      begin
        if Length(Obj_Has_Event[evtype][i]) <= Obj_Numb_Event[evtype][i] then
          SetLength(Obj_Has_Event[evtype][i], Obj_Numb_Event[evtype][i] + 5);
        Obj_Has_Event[evtype][i][Obj_Numb_Event[evtype][i]] := j;
        Inc(Obj_Numb_Event[evtype][i]);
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
  CreateList(5, 255);
  CreateList(6, 128);
  CreateList(7, 128);
  CreateList(8, 0);
  CreateList(9, 255);
  CreateList(10, 255);
  CreateList(11, Trigger_Number - 1);
  CreateColPairs;
end;

end.
