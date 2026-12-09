unit Function_Data_Structures;

{$mode delphi}

interface

procedure InitDSFunctions;

implementation

uses
  SysUtils, Code_Main, Code_Function, Code_Error, Instance_Class,
  Support_Data_Structures;

const
  ERR_DS_NOT_EXIST = 'Data structure with index does not exist.';

function F_DSSetPrecision(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  DS_SetPrecision(args[0].val);
end;

{ Stacks }

var
  thestacks: array of CDS_Stack;
  stacknumb: Integer = 0;

function F_DSStackCreate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind, i: Integer;
begin
  ind := stacknumb;
  for i := 0 to stacknumb - 1 do
    if thestacks[i] = nil then
    begin
      ind := i;
      Break;
    end;
  if ind = stacknumb then
  begin
    if Length(thestacks) <= stacknumb then
      SetLength(thestacks, stacknumb + 16);
    Inc(stacknumb);
  end;
  thestacks[ind] := CDS_Stack.Create;
  Result.kind := VALUE_REAL;
  Result.val := ind;
end;

function F_DSStackDestroy(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < stacknumb) and (thestacks[ind] <> nil) then
  begin
    thestacks[ind].Free;
    thestacks[ind] := nil;
  end
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSStackClear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < stacknumb) and (thestacks[ind] <> nil) then
    thestacks[ind].Clear
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSStackCopy(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind, ind2: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < stacknumb) and (thestacks[ind] <> nil) then
  begin
    ind2 := Round(args[1].val);
    if (ind2 >= 0) and (ind2 < stacknumb) and (thestacks[ind2] <> nil) then
    begin
      thestacks[ind].Assign(thestacks[ind2]);
      Exit;
    end;
  end;
  Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSStackSize(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < stacknumb) and (thestacks[ind] <> nil) then
    Result.val := thestacks[ind].size
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSStackEmpty(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < stacknumb) and (thestacks[ind] <> nil) then
    Result.val := Ord(thestacks[ind].Empty)
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSStackPush(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < stacknumb) and (thestacks[ind] <> nil) then
    thestacks[ind].Push(args[1])
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSStackPop(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < stacknumb) and (thestacks[ind] <> nil) then
    Result := thestacks[ind].Pop
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSStackTop(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < stacknumb) and (thestacks[ind] <> nil) then
    Result := thestacks[ind].Top
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSStackWrite(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < stacknumb) and (thestacks[ind] <> nil) then
  begin
    Result.kind := VALUE_STRING;
    Result.str := thestacks[ind].WriteToString;
  end
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSStackRead(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < stacknumb) and (thestacks[ind] <> nil) then
    thestacks[ind].ReadFromString(args[1].str)
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

{ Queues }

var
  thequeues: array of CDS_Queue;
  queuenumb: Integer = 0;

function F_DSQueueCreate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind, i: Integer;
begin
  ind := queuenumb;
  for i := 0 to queuenumb - 1 do
    if thequeues[i] = nil then
    begin
      ind := i;
      Break;
    end;
  if ind = queuenumb then
  begin
    if Length(thequeues) <= queuenumb then
      SetLength(thequeues, queuenumb + 16);
    Inc(queuenumb);
  end;
  thequeues[ind] := CDS_Queue.Create;
  Result.kind := VALUE_REAL;
  Result.val := ind;
end;

function F_DSQueueDestroy(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < queuenumb) and (thequeues[ind] <> nil) then
  begin
    thequeues[ind].Free;
    thequeues[ind] := nil;
  end
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSQueueClear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < queuenumb) and (thequeues[ind] <> nil) then
    thequeues[ind].Clear
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSQueueCopy(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind, ind2: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < queuenumb) and (thequeues[ind] <> nil) then
  begin
    ind2 := Round(args[1].val);
    if (ind2 >= 0) and (ind2 < queuenumb) and (thequeues[ind2] <> nil) then
    begin
      thequeues[ind].Assign(thequeues[ind2]);
      Exit;
    end;
  end;
  Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSQueueSize(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < queuenumb) and (thequeues[ind] <> nil) then
    Result.val := thequeues[ind].size
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSQueueEmpty(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < queuenumb) and (thequeues[ind] <> nil) then
    Result.val := Ord(thequeues[ind].Empty)
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSQueueEnqueue(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < queuenumb) and (thequeues[ind] <> nil) then
    thequeues[ind].Enqueue(args[1])
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSQueueDequeue(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < queuenumb) and (thequeues[ind] <> nil) then
    Result := thequeues[ind].Dequeue
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSQueueHead(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < queuenumb) and (thequeues[ind] <> nil) then
    Result := thequeues[ind].Head
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSQueueTail(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < queuenumb) and (thequeues[ind] <> nil) then
    Result := thequeues[ind].Tail
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSQueueWrite(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < queuenumb) and (thequeues[ind] <> nil) then
  begin
    Result.kind := VALUE_STRING;
    Result.str := thequeues[ind].WriteToString;
  end
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSQueueRead(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < queuenumb) and (thequeues[ind] <> nil) then
    thequeues[ind].ReadFromString(args[1].str)
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

{ Lists }

var
  thelists: array of CDS_List;
  listnumb: Integer = 0;

function F_DSListCreate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind, i: Integer;
begin
  ind := listnumb;
  for i := 0 to listnumb - 1 do
    if thelists[i] = nil then
    begin
      ind := i;
      Break;
    end;
  if ind = listnumb then
  begin
    if Length(thelists) <= listnumb then
      SetLength(thelists, listnumb + 16);
    Inc(listnumb);
  end;
  thelists[ind] := CDS_List.Create;
  Result.kind := VALUE_REAL;
  Result.val := ind;
end;

function F_DSListDestroy(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < listnumb) and (thelists[ind] <> nil) then
  begin
    thelists[ind].Free;
    thelists[ind] := nil;
  end
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSListClear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < listnumb) and (thelists[ind] <> nil) then
    thelists[ind].Clear
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSListCopy(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind, ind2: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < listnumb) and (thelists[ind] <> nil) then
  begin
    ind2 := Round(args[1].val);
    if (ind2 >= 0) and (ind2 < listnumb) and (thelists[ind2] <> nil) then
    begin
      thelists[ind].Assign(thelists[ind2]);
      Exit;
    end;
  end;
  Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSListSize(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < listnumb) and (thelists[ind] <> nil) then
    Result.val := thelists[ind].size
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSListEmpty(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < listnumb) and (thelists[ind] <> nil) then
    Result.val := Ord(thelists[ind].Empty)
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSListAdd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < listnumb) and (thelists[ind] <> nil) then
    thelists[ind].Add(args[1])
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSListInsert(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < listnumb) and (thelists[ind] <> nil) then
    thelists[ind].Insert(Round(args[1].val), args[2])
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSListReplace(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < listnumb) and (thelists[ind] <> nil) then
    thelists[ind].Replace(Round(args[1].val), args[2])
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSListDelete(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < listnumb) and (thelists[ind] <> nil) then
    thelists[ind].Delete(Round(args[1].val))
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSListFindIndex(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < listnumb) and (thelists[ind] <> nil) then
    Result.val := thelists[ind].Find(args[1])
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSListFindValue(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < listnumb) and (thelists[ind] <> nil) then
    Result := thelists[ind].GetValue(Round(args[1].val))
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSListSort(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < listnumb) and (thelists[ind] <> nil) then
    thelists[ind].Sort(args[1].val >= 0.5)
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSListShuffle(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < listnumb) and (thelists[ind] <> nil) then
    thelists[ind].Shuffle
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSListWrite(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < listnumb) and (thelists[ind] <> nil) then
  begin
    Result.kind := VALUE_STRING;
    Result.str := thelists[ind].WriteToString;
  end
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSListRead(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < listnumb) and (thelists[ind] <> nil) then
    thelists[ind].ReadFromString(args[1].str)
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

{ Maps }

var
  themaps: array of CDS_Map;
  mapnumb: Integer = 0;

function F_DSMapCreate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind, i: Integer;
begin
  ind := mapnumb;
  for i := 0 to mapnumb - 1 do
    if themaps[i] = nil then
    begin
      ind := i;
      Break;
    end;
  if ind = mapnumb then
  begin
    if Length(themaps) <= mapnumb then
      SetLength(themaps, mapnumb + 16);
    Inc(mapnumb);
  end;
  themaps[ind] := CDS_Map.Create;
  Result.kind := VALUE_REAL;
  Result.val := ind;
end;

function F_DSMapDestroy(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < mapnumb) and (themaps[ind] <> nil) then
  begin
    themaps[ind].Free;
    themaps[ind] := nil;
  end
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSMapClear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < mapnumb) and (themaps[ind] <> nil) then
    themaps[ind].Clear
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSMapCopy(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind, ind2: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < mapnumb) and (themaps[ind] <> nil) then
  begin
    ind2 := Round(args[1].val);
    if (ind2 >= 0) and (ind2 < mapnumb) and (themaps[ind2] <> nil) then
    begin
      themaps[ind].Assign(themaps[ind2]);
      Exit;
    end;
  end;
  Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSMapSize(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < mapnumb) and (themaps[ind] <> nil) then
    Result.val := themaps[ind].size
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSMapEmpty(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < mapnumb) and (themaps[ind] <> nil) then
    Result.val := Ord(themaps[ind].Empty)
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSMapAdd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < mapnumb) and (themaps[ind] <> nil) then
    themaps[ind].Add(args[1], args[2])
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSMapReplace(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < mapnumb) and (themaps[ind] <> nil) then
    themaps[ind].Replace(args[1], args[2])
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSMapDelete(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < mapnumb) and (themaps[ind] <> nil) then
    themaps[ind].Delete(args[1])
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSMapExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < mapnumb) and (themaps[ind] <> nil) then
    Result.val := Ord(themaps[ind].Exists(args[1]))
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSMapFindValue(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < mapnumb) and (themaps[ind] <> nil) then
    Result := themaps[ind].Find(args[1])
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSMapFindPrevious(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < mapnumb) and (themaps[ind] <> nil) then
    Result := themaps[ind].FindPrevious(args[1])
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSMapFindNext(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < mapnumb) and (themaps[ind] <> nil) then
    Result := themaps[ind].FindNext(args[1])
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSMapFindFirst(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < mapnumb) and (themaps[ind] <> nil) then
    Result := themaps[ind].FindFirst
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSMapFindLast(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < mapnumb) and (themaps[ind] <> nil) then
    Result := themaps[ind].FindLast
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSMapWrite(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < mapnumb) and (themaps[ind] <> nil) then
  begin
    Result.kind := VALUE_STRING;
    Result.str := themaps[ind].WriteToString;
  end
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSMapRead(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < mapnumb) and (themaps[ind] <> nil) then
    themaps[ind].ReadFromString(args[1].str)
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

{ Priority Queues }

var
  theprio: array of CDS_Priority;
  prionumb: Integer = 0;

function F_DSPriorityCreate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind, i: Integer;
begin
  ind := prionumb;
  for i := 0 to prionumb - 1 do
    if theprio[i] = nil then
    begin
      ind := i;
      Break;
    end;
  if ind = prionumb then
  begin
    if Length(theprio) <= prionumb then
      SetLength(theprio, prionumb + 16);
    Inc(prionumb);
  end;
  theprio[ind] := CDS_Priority.Create;
  Result.kind := VALUE_REAL;
  Result.val := ind;
end;

function F_DSPriorityDestroy(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < prionumb) and (theprio[ind] <> nil) then
  begin
    theprio[ind].Free;
    theprio[ind] := nil;
  end
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSPriorityClear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < prionumb) and (theprio[ind] <> nil) then
    theprio[ind].Clear
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSPriorityCopy(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind, ind2: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < prionumb) and (theprio[ind] <> nil) then
  begin
    ind2 := Round(args[1].val);
    if (ind2 >= 0) and (ind2 < prionumb) and (theprio[ind2] <> nil) then
    begin
      theprio[ind].Assign(theprio[ind2]);
      Exit;
    end;
  end;
  Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSPrioritySize(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < prionumb) and (theprio[ind] <> nil) then
    Result.val := theprio[ind].size
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSPriorityEmpty(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < prionumb) and (theprio[ind] <> nil) then
    Result.val := Ord(theprio[ind].Empty)
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSPriorityAdd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < prionumb) and (theprio[ind] <> nil) then
    theprio[ind].Add(args[1], args[2])
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSPriorityChangePriority(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < prionumb) and (theprio[ind] <> nil) then
    theprio[ind].Change(args[1], args[2])
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSPriorityFindPriority(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < prionumb) and (theprio[ind] <> nil) then
    Result := theprio[ind].Find(args[1])
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSPriorityDeleteValue(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < prionumb) and (theprio[ind] <> nil) then
    theprio[ind].Delete(args[1])
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSPriorityDeleteMin(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < prionumb) and (theprio[ind] <> nil) then
    Result := theprio[ind].DeleteMin
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSPriorityFindMin(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < prionumb) and (theprio[ind] <> nil) then
    Result := theprio[ind].FindMin
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSPriorityDeleteMax(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < prionumb) and (theprio[ind] <> nil) then
    Result := theprio[ind].DeleteMax
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSPriorityFindMax(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < prionumb) and (theprio[ind] <> nil) then
    Result := theprio[ind].FindMax
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSPriorityWrite(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < prionumb) and (theprio[ind] <> nil) then
  begin
    Result.kind := VALUE_STRING;
    Result.str := theprio[ind].WriteToString;
  end
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSPriorityRead(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < prionumb) and (theprio[ind] <> nil) then
    theprio[ind].ReadFromString(args[1].str)
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

{ Grids }

var
  thegrids: array of CDS_Grid;
  gridnumb: Integer = 0;

function F_DSGridCreate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind, i: Integer;
begin
  ind := gridnumb;
  for i := 0 to gridnumb - 1 do
    if thegrids[i] = nil then
    begin
      ind := i;
      Break;
    end;
  if ind = gridnumb then
  begin
    if Length(thegrids) <= gridnumb then
      SetLength(thegrids, gridnumb + 16);
    Inc(gridnumb);
  end;
  thegrids[ind] := CDS_Grid.Create(Round(args[0].val), Round(args[1].val));
  Result.kind := VALUE_REAL;
  Result.val := ind;
end;

function F_DSGridDestroy(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < gridnumb) and (thegrids[ind] <> nil) then
  begin
    thegrids[ind].Free;
    thegrids[ind] := nil;
  end
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSGridResize(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < gridnumb) and (thegrids[ind] <> nil) then
    thegrids[ind].Resize(Round(args[1].val), Round(args[2].val))
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSGridCopy(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind, ind2: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < gridnumb) and (thegrids[ind] <> nil) then
  begin
    ind2 := Round(args[1].val);
    if (ind2 >= 0) and (ind2 < gridnumb) and (thegrids[ind2] <> nil) then
    begin
      thegrids[ind].Assign(thegrids[ind2]);
      Exit;
    end;
  end;
  Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSGridWidth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < gridnumb) and (thegrids[ind] <> nil) then
    Result.val := thegrids[ind].width
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSGridHeight(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < gridnumb) and (thegrids[ind] <> nil) then
    Result.val := thegrids[ind].height
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSGridClear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < gridnumb) and (thegrids[ind] <> nil) then
    thegrids[ind].Clear(args[1])
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSGridSet(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < gridnumb) and (thegrids[ind] <> nil) then
    thegrids[ind].Cell_Operation(1, Round(args[1].val), Round(args[2].val), args[3])
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSGridAdd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < gridnumb) and (thegrids[ind] <> nil) then
    thegrids[ind].Cell_Operation(2, Round(args[1].val), Round(args[2].val), args[3])
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSGridMultiply(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < gridnumb) and (thegrids[ind] <> nil) then
    thegrids[ind].Cell_Operation(3, Round(args[1].val), Round(args[2].val), args[3])
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSGridSetRegion(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < gridnumb) and (thegrids[ind] <> nil) then
    thegrids[ind].Region_Operation(1, Round(args[1].val), Round(args[2].val),
      Round(args[3].val), Round(args[4].val), args[5])
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSGridAddRegion(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < gridnumb) and (thegrids[ind] <> nil) then
    thegrids[ind].Region_Operation(2, Round(args[1].val), Round(args[2].val),
      Round(args[3].val), Round(args[4].val), args[5])
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSGridMultiplyRegion(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < gridnumb) and (thegrids[ind] <> nil) then
    thegrids[ind].Region_Operation(3, Round(args[1].val), Round(args[2].val),
      Round(args[3].val), Round(args[4].val), args[5])
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSGridSetDisk(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < gridnumb) and (thegrids[ind] <> nil) then
    thegrids[ind].Disk_Operation(1, args[1].val, args[2].val, args[3].val, args[4])
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSGridAddDisk(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < gridnumb) and (thegrids[ind] <> nil) then
    thegrids[ind].Disk_Operation(2, args[1].val, args[2].val, args[3].val, args[4])
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSGridMultiplyDisk(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < gridnumb) and (thegrids[ind] <> nil) then
    thegrids[ind].Disk_Operation(3, args[1].val, args[2].val, args[3].val, args[4])
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSGridSetGridRegion(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind1, ind2: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind1 := Round(args[0].val);
  ind2 := Round(args[1].val);
  if (ind1 >= 0) and (ind1 < gridnumb) and (thegrids[ind1] <> nil) and
     (ind2 >= 0) and (ind2 < gridnumb) and (thegrids[ind2] <> nil) then
    thegrids[ind1].Grid_Operation(1, thegrids[ind2],
      Round(args[2].val), Round(args[3].val), Round(args[4].val),
      Round(args[5].val), Round(args[6].val), Round(args[7].val))
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSGridAddGridRegion(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind1, ind2: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind1 := Round(args[0].val);
  ind2 := Round(args[1].val);
  if (ind1 >= 0) and (ind1 < gridnumb) and (thegrids[ind1] <> nil) and
     (ind2 >= 0) and (ind2 < gridnumb) and (thegrids[ind2] <> nil) then
    thegrids[ind1].Grid_Operation(2, thegrids[ind2],
      Round(args[2].val), Round(args[3].val), Round(args[4].val),
      Round(args[5].val), Round(args[6].val), Round(args[7].val))
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSGridMultiplyGridRegion(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind1, ind2: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind1 := Round(args[0].val);
  ind2 := Round(args[1].val);
  if (ind1 >= 0) and (ind1 < gridnumb) and (thegrids[ind1] <> nil) and
     (ind2 >= 0) and (ind2 < gridnumb) and (thegrids[ind2] <> nil) then
    thegrids[ind1].Grid_Operation(3, thegrids[ind2],
      Round(args[2].val), Round(args[3].val), Round(args[4].val),
      Round(args[5].val), Round(args[6].val), Round(args[7].val))
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSGridGet(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < gridnumb) and (thegrids[ind] <> nil) then
    Result := thegrids[ind].Get_Cell(Round(args[1].val), Round(args[2].val))
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSGridGetSum(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < gridnumb) and (thegrids[ind] <> nil) then
    Result := thegrids[ind].Get_Sum(Round(args[1].val), Round(args[2].val),
      Round(args[3].val), Round(args[4].val))
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSGridGetMax(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < gridnumb) and (thegrids[ind] <> nil) then
    Result := thegrids[ind].Get_Max(Round(args[1].val), Round(args[2].val),
      Round(args[3].val), Round(args[4].val))
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSGridGetMin(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < gridnumb) and (thegrids[ind] <> nil) then
    Result := thegrids[ind].Get_Min(Round(args[1].val), Round(args[2].val),
      Round(args[3].val), Round(args[4].val))
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSGridGetMean(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < gridnumb) and (thegrids[ind] <> nil) then
    Result := thegrids[ind].Get_Mean(Round(args[1].val), Round(args[2].val),
      Round(args[3].val), Round(args[4].val))
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSGridGetDiskSum(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < gridnumb) and (thegrids[ind] <> nil) then
    Result := thegrids[ind].Get_Disk_Sum(args[1].val, args[2].val, args[3].val)
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSGridGetDiskMin(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < gridnumb) and (thegrids[ind] <> nil) then
    Result := thegrids[ind].Get_Disk_Min(args[1].val, args[2].val, args[3].val)
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSGridGetDiskMax(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < gridnumb) and (thegrids[ind] <> nil) then
    Result := thegrids[ind].Get_Disk_Max(args[1].val, args[2].val, args[3].val)
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSGridGetDiskMean(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < gridnumb) and (thegrids[ind] <> nil) then
    Result := thegrids[ind].Get_Disk_Mean(args[1].val, args[2].val, args[3].val)
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSGridValueExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < gridnumb) and (thegrids[ind] <> nil) then
    Result := thegrids[ind].Value_Exists(Round(args[1].val), Round(args[2].val),
      Round(args[3].val), Round(args[4].val), args[5])
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSGridValueX(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < gridnumb) and (thegrids[ind] <> nil) then
    Result := thegrids[ind].Value_X(Round(args[1].val), Round(args[2].val),
      Round(args[3].val), Round(args[4].val), args[5])
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSGridValueY(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < gridnumb) and (thegrids[ind] <> nil) then
    Result := thegrids[ind].Value_Y(Round(args[1].val), Round(args[2].val),
      Round(args[3].val), Round(args[4].val), args[5])
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSGridValueDiskExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < gridnumb) and (thegrids[ind] <> nil) then
    Result := thegrids[ind].Value_Disk_Exists(args[1].val, args[2].val, args[3].val, args[4])
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSGridValueDiskX(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < gridnumb) and (thegrids[ind] <> nil) then
    Result := thegrids[ind].Value_Disk_X(args[1].val, args[2].val, args[3].val, args[4])
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSGridValueDiskY(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < gridnumb) and (thegrids[ind] <> nil) then
    Result := thegrids[ind].Value_Disk_Y(args[1].val, args[2].val, args[3].val, args[4])
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSGridShuffle(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < gridnumb) and (thegrids[ind] <> nil) then
    thegrids[ind].Shuffle
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSGridWrite(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < gridnumb) and (thegrids[ind] <> nil) then
  begin
    Result.kind := VALUE_STRING;
    Result.str := thegrids[ind].WriteToString;
  end
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

function F_DSGridRead(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind >= 0) and (ind < gridnumb) and (thegrids[ind] <> nil) then
    thegrids[ind].ReadFromString(args[1].str)
  else
    Error_Show_Action(ERR_DS_NOT_EXIST, False);
end;

procedure InitDSFunctions;
begin
  Function_Add('ds_set_precision', F_DSSetPrecision, 1, True);

  Function_Add('ds_stack_create', F_DSStackCreate, 0, True);
  Function_Add('ds_stack_destroy', F_DSStackDestroy, 1, True);
  Function_Add('ds_stack_clear', F_DSStackClear, 1, True);
  Function_Add('ds_stack_copy', F_DSStackCopy, 2, True);
  Function_Add('ds_stack_size', F_DSStackSize, 1, True);
  Function_Add('ds_stack_empty', F_DSStackEmpty, 1, True);
  Function_Add('ds_stack_push', F_DSStackPush, 2, True);
  Function_Add('ds_stack_pop', F_DSStackPop, 1, True);
  Function_Add('ds_stack_top', F_DSStackTop, 1, True);
  Function_Add('ds_stack_write', F_DSStackWrite, 1, True);
  Function_Add('ds_stack_read', F_DSStackRead, 2, True);

  Function_Add('ds_queue_create', F_DSQueueCreate, 0, True);
  Function_Add('ds_queue_destroy', F_DSQueueDestroy, 1, True);
  Function_Add('ds_queue_clear', F_DSQueueClear, 1, True);
  Function_Add('ds_queue_copy', F_DSQueueCopy, 2, True);
  Function_Add('ds_queue_size', F_DSQueueSize, 1, True);
  Function_Add('ds_queue_empty', F_DSQueueEmpty, 1, True);
  Function_Add('ds_queue_enqueue', F_DSQueueEnqueue, 2, True);
  Function_Add('ds_queue_dequeue', F_DSQueueDequeue, 1, True);
  Function_Add('ds_queue_head', F_DSQueueHead, 1, True);
  Function_Add('ds_queue_tail', F_DSQueueTail, 1, True);
  Function_Add('ds_queue_write', F_DSQueueWrite, 1, True);
  Function_Add('ds_queue_read', F_DSQueueRead, 2, True);

  Function_Add('ds_list_create', F_DSListCreate, 0, True);
  Function_Add('ds_list_destroy', F_DSListDestroy, 1, True);
  Function_Add('ds_list_clear', F_DSListClear, 1, True);
  Function_Add('ds_list_copy', F_DSListCopy, 2, True);
  Function_Add('ds_list_size', F_DSListSize, 1, True);
  Function_Add('ds_list_empty', F_DSListEmpty, 1, True);
  Function_Add('ds_list_add', F_DSListAdd, 2, True);
  Function_Add('ds_list_insert', F_DSListInsert, 3, True);
  Function_Add('ds_list_replace', F_DSListReplace, 3, True);
  Function_Add('ds_list_delete', F_DSListDelete, 2, True);
  Function_Add('ds_list_find_index', F_DSListFindIndex, 2, True);
  Function_Add('ds_list_find_value', F_DSListFindValue, 2, True);
  Function_Add('ds_list_sort', F_DSListSort, 2, True);
  Function_Add('ds_list_shuffle', F_DSListShuffle, 1, True);
  Function_Add('ds_list_write', F_DSListWrite, 1, True);
  Function_Add('ds_list_read', F_DSListRead, 2, True);

  Function_Add('ds_map_create', F_DSMapCreate, 0, True);
  Function_Add('ds_map_destroy', F_DSMapDestroy, 1, True);
  Function_Add('ds_map_clear', F_DSMapClear, 1, True);
  Function_Add('ds_map_copy', F_DSMapCopy, 2, True);
  Function_Add('ds_map_size', F_DSMapSize, 1, True);
  Function_Add('ds_map_empty', F_DSMapEmpty, 1, True);
  Function_Add('ds_map_add', F_DSMapAdd, 3, True);
  Function_Add('ds_map_replace', F_DSMapReplace, 3, True);
  Function_Add('ds_map_delete', F_DSMapDelete, 2, True);
  Function_Add('ds_map_exists', F_DSMapExists, 2, True);
  Function_Add('ds_map_find_value', F_DSMapFindValue, 2, True);
  Function_Add('ds_map_find_previous', F_DSMapFindPrevious, 2, True);
  Function_Add('ds_map_find_next', F_DSMapFindNext, 2, True);
  Function_Add('ds_map_find_first', F_DSMapFindFirst, 1, True);
  Function_Add('ds_map_find_last', F_DSMapFindLast, 1, True);
  Function_Add('ds_map_write', F_DSMapWrite, 1, True);
  Function_Add('ds_map_read', F_DSMapRead, 2, True);

  Function_Add('ds_priority_create', F_DSPriorityCreate, 0, True);
  Function_Add('ds_priority_destroy', F_DSPriorityDestroy, 1, True);
  Function_Add('ds_priority_clear', F_DSPriorityClear, 1, True);
  Function_Add('ds_priority_copy', F_DSPriorityCopy, 2, True);
  Function_Add('ds_priority_size', F_DSPrioritySize, 1, True);
  Function_Add('ds_priority_empty', F_DSPriorityEmpty, 1, True);
  Function_Add('ds_priority_add', F_DSPriorityAdd, 3, True);
  Function_Add('ds_priority_change_priority', F_DSPriorityChangePriority, 3, True);
  Function_Add('ds_priority_find_priority', F_DSPriorityFindPriority, 2, True);
  Function_Add('ds_priority_delete_value', F_DSPriorityDeleteValue, 2, True);
  Function_Add('ds_priority_delete_min', F_DSPriorityDeleteMin, 1, True);
  Function_Add('ds_priority_find_min', F_DSPriorityFindMin, 1, True);
  Function_Add('ds_priority_delete_max', F_DSPriorityDeleteMax, 1, True);
  Function_Add('ds_priority_find_max', F_DSPriorityFindMax, 1, True);
  Function_Add('ds_priority_write', F_DSPriorityWrite, 1, True);
  Function_Add('ds_priority_read', F_DSPriorityRead, 2, True);

  Function_Add('ds_grid_create', F_DSGridCreate, 2, True);
  Function_Add('ds_grid_destroy', F_DSGridDestroy, 1, True);
  Function_Add('ds_grid_copy', F_DSGridCopy, 2, True);
  Function_Add('ds_grid_resize', F_DSGridResize, 3, True);
  Function_Add('ds_grid_width', F_DSGridWidth, 1, True);
  Function_Add('ds_grid_height', F_DSGridHeight, 1, True);
  Function_Add('ds_grid_clear', F_DSGridClear, 2, True);
  Function_Add('ds_grid_set', F_DSGridSet, 4, True);
  Function_Add('ds_grid_add', F_DSGridAdd, 4, True);
  Function_Add('ds_grid_multiply', F_DSGridMultiply, 4, True);
  Function_Add('ds_grid_set_region', F_DSGridSetRegion, 6, True);
  Function_Add('ds_grid_add_region', F_DSGridAddRegion, 6, True);
  Function_Add('ds_grid_multiply_region', F_DSGridMultiplyRegion, 6, True);
  Function_Add('ds_grid_set_disk', F_DSGridSetDisk, 5, True);
  Function_Add('ds_grid_add_disk', F_DSGridAddDisk, 5, True);
  Function_Add('ds_grid_multiply_disk', F_DSGridMultiplyDisk, 5, True);
  Function_Add('ds_grid_set_grid_region', F_DSGridSetGridRegion, 8, True);
  Function_Add('ds_grid_add_grid_region', F_DSGridAddGridRegion, 8, True);
  Function_Add('ds_grid_multiply_grid_region', F_DSGridMultiplyGridRegion, 8, True);
  Function_Add('ds_grid_get', F_DSGridGet, 3, True);
  Function_Add('ds_grid_get_sum', F_DSGridGetSum, 5, True);
  Function_Add('ds_grid_get_max', F_DSGridGetMax, 5, True);
  Function_Add('ds_grid_get_min', F_DSGridGetMin, 5, True);
  Function_Add('ds_grid_get_mean', F_DSGridGetMean, 5, True);
  Function_Add('ds_grid_get_disk_sum', F_DSGridGetDiskSum, 4, True);
  Function_Add('ds_grid_get_disk_max', F_DSGridGetDiskMax, 4, True);
  Function_Add('ds_grid_get_disk_min', F_DSGridGetDiskMin, 4, True);
  Function_Add('ds_grid_get_disk_mean', F_DSGridGetDiskMean, 4, True);
  Function_Add('ds_grid_value_exists', F_DSGridValueExists, 6, True);
  Function_Add('ds_grid_value_x', F_DSGridValueX, 6, True);
  Function_Add('ds_grid_value_y', F_DSGridValueY, 6, True);
  Function_Add('ds_grid_value_disk_exists', F_DSGridValueDiskExists, 5, True);
  Function_Add('ds_grid_value_disk_x', F_DSGridValueDiskX, 5, True);
  Function_Add('ds_grid_value_disk_y', F_DSGridValueDiskY, 5, True);
  Function_Add('ds_grid_shuffle', F_DSGridShuffle, 1, True);
  Function_Add('ds_grid_write', F_DSGridWrite, 1, True);
  Function_Add('ds_grid_read', F_DSGridRead, 2, True);
end;

initialization
  InitDSFunctions;

end.
