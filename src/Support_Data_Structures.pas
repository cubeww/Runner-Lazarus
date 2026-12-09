unit Support_Data_Structures;

{$mode delphi}

interface

uses
  Code_Main;

type
  CDS_Stack = class
  public
    i_numb: Integer;
  private
    i_val: array of RValue;
  public
    property size: Integer read i_numb;
    constructor Create;
    procedure Assign(data: CDS_Stack);
    function WriteToString: string;
    function ReadFromString(str: string): Boolean;
    procedure Clear;
    procedure Push(val: RValue);
    function Pop: RValue;
    function Top: RValue;
    function Empty: Boolean;
    destructor Destroy; override;
  end;

  CDS_Queue = class
  private
    i_last: Integer;
    i_first: Integer;
    i_val: array of RValue;
  public
    function GetSize: Integer;
    property size: Integer read GetSize;
    constructor Create;
    procedure Assign(data: CDS_Queue);
    function WriteToString: string;
    function ReadFromString(str: string): Boolean;
    procedure Clear;
    procedure Enqueue(val: RValue);
    function Dequeue: RValue;
    function Head: RValue;
    function Tail: RValue;
    function Empty: Boolean;
    destructor Destroy; override;
  end;

  CDS_List = class
  public
    i_numb: Integer;
  private
    i_val: array of RValue;
  public
    property size: Integer read i_numb;
    constructor Create;
    procedure Assign(data: CDS_List);
    function WriteToString: string;
    function ReadFromString(str: string): Boolean;
    procedure Clear;
    procedure Add(val: RValue);
    procedure Insert(pos: Integer; val: RValue);
    procedure Replace(pos: Integer; val: RValue);
    procedure Delete(pos: Integer);
    function Empty: Boolean;
    function Find(val: RValue): Integer;
    function GetValue(pos: Integer): RValue;
    procedure Sort(ascend: Boolean);
    procedure Shuffle;
    destructor Destroy; override;
  end;

  CDS_Map = class
  public
    i_numb: Integer;
  private
    i_key: array of RValue;
    i_val: array of RValue;
    function FindFirstIndex(key: RValue; i1, i2: Integer): Integer;
    function FindLastIndex(key: RValue; i1, i2: Integer): Integer;
  public
    property size: Integer read i_numb;
    constructor Create;
    procedure Assign(data: CDS_Map);
    function WriteToString: string;
    function ReadFromString(str: string): Boolean;
    procedure Clear;
    procedure Add(key, val: RValue);
    procedure Replace(key, val: RValue);
    procedure Delete(key: RValue);
    function Empty: Boolean;
    function Exists(key: RValue): Boolean;
    function Find(key: RValue): RValue;
    function FindPrevious(key: RValue): RValue;
    function FindNext(key: RValue): RValue;
    function FindFirst: RValue;
    function FindLast: RValue;
    destructor Destroy; override;
  end;

  CDS_Priority = class
  public
    i_numb: Integer;
  private
    i_val: array of RValue;
    i_priority: array of RValue;
  public
    property size: Integer read i_numb;
    constructor Create;
    procedure Assign(data: CDS_Priority);
    function WriteToString: string;
    function ReadFromString(str: string): Boolean;
    procedure Clear;
    procedure Add(val, prio: RValue);
    procedure Change(val, prio: RValue);
    function Find(val: RValue): RValue;
    procedure Delete(val: RValue);
    function DeleteMin: RValue;
    function FindMin: RValue;
    function DeleteMax: RValue;
    function FindMax: RValue;
    function Empty: Boolean;
    destructor Destroy; override;
  end;

  CDS_Grid = class
  public
    i_w: Integer;
    i_h: Integer;
  private
    i_val: array of array of RValue;
  public
    property width: Integer read i_w;
    property height: Integer read i_h;
    constructor Create(w, h: Integer);
    procedure Assign(data: CDS_Grid);
    function WriteToString: string;
    function ReadFromString(str: string): Boolean;
    procedure Resize(w, h: Integer);
    procedure Clear(val: RValue);
    procedure Cell_Operation(op, x, y: Integer; val: RValue);
    procedure Region_Operation(op, x1, y1, x2, y2: Integer; val: RValue);
    procedure Disk_Operation(op: Integer; xm, ym, r: Real; val: RValue);
    procedure Grid_Operation(op: Integer; source: CDS_Grid; x1, y1, x2, y2, xpos, ypos: Integer);
    function Get_Cell(x, y: Integer): RValue;
    function Get_Sum(x1, y1, x2, y2: Integer): RValue;
    function Get_Max(x1, y1, x2, y2: Integer): RValue;
    function Get_Min(x1, y1, x2, y2: Integer): RValue;
    function Get_Mean(x1, y1, x2, y2: Integer): RValue;
    function Get_Disk_Sum(xm, ym, r: Real): RValue;
    function Get_Disk_Max(xm, ym, r: Real): RValue;
    function Get_Disk_Min(xm, ym, r: Real): RValue;
    function Get_Disk_Mean(xm, ym, r: Real): RValue;
    function Value_Exists(x1, y1, x2, y2: Integer; val: RValue): RValue;
    function Value_X(x1, y1, x2, y2: Integer; val: RValue): RValue;
    function Value_Y(x1, y1, x2, y2: Integer; val: RValue): RValue;
    function Value_Disk_Exists(xm, ym, r: Real; val: RValue): RValue;
    function Value_Disk_X(xm, ym, r: Real; val: RValue): RValue;
    function Value_Disk_Y(xm, ym, r: Real; val: RValue): RValue;
    procedure Shuffle;
    destructor Destroy; override;
  end;

procedure DS_SetPrecision(prec: Real);

implementation

uses
  SysUtils, Math, Support_Stream;

var
  theprec: Real = 0.00000001;

procedure DS_SetPrecision(prec: Real);
begin
  theprec := Abs(prec);
end;

function CompareVal(val1, val2: RValue): Integer;
begin
  if (val1.kind = VALUE_REAL) and (val2.kind = VALUE_REAL) then
  begin
    if Abs(val1.val - val2.val) <= theprec then
      Result := 0
    else if val1.val < val2.val then
      Result := -1
    else
      Result := 1;
  end
  else if (val1.kind = VALUE_STRING) and (val2.kind = VALUE_STRING) then
    Result := CompareStr(val1.str, val2.str)
  else if val1.kind <> VALUE_REAL then
    Result := 1
  else
    Result := -1;
end;

procedure DoOperation(op: Integer; var val1: RValue; val2: RValue);
begin
  { op: 1 = set, 2 = add, 3 = multiply }
  if op = 2 then
  begin
    if (val1.kind = VALUE_REAL) and (val2.kind = VALUE_REAL) then
      val1.val := val1.val + val2.val
    else if (val1.kind = VALUE_STRING) and (val2.kind = VALUE_STRING) then
      val1.str := val1.str + val2.str
    else
      op := 1;
  end;
  if (op = 3) and (val1.kind = VALUE_REAL) and (val2.kind = VALUE_REAL) then
    val1.val := val1.val * val2.val;
  if op = 1 then
  begin
    if val2.kind = VALUE_REAL then
      val1.val := val2.val
    else
      val1.str := val2.str;
    val1.kind := val2.kind;
  end;
end;

procedure WriteValue(S: CStream; val: RValue);
begin
  S.WriteInteger(val.kind);
  S.WriteReal(val.val);
  S.WriteString(val.str);
end;

function ReadValue(S: CStream): RValue;
begin
  Result.kind := S.ReadInteger;
  Result.val := S.ReadReal;
  Result.str := S.ReadString;
end;

{ CDS_Stack }

constructor CDS_Stack.Create;
begin
  Clear;
end;

procedure CDS_Stack.Assign(data: CDS_Stack);
var
  i: Integer;
begin
  if data = nil then
    Clear
  else
  begin
    i_numb := data.i_numb;
    SetLength(i_val, Length(data.i_val));
    for i := 0 to Length(data.i_val) - 1 do
      i_val[i] := data.i_val[i];
  end;
end;

function CDS_Stack.WriteToString: string;
var
  S: CStream;
  i: Integer;
begin
  S := CStream.Create;
  S.WriteInteger(101);
  S.WriteInteger(i_numb);
  for i := 0 to i_numb - 1 do
    WriteValue(S, i_val[i]);
  Result := S.ConvertToString;
  S.Free;
end;

function CDS_Stack.ReadFromString(str: string): Boolean;
var
  S: CStream;
  i: Integer;
begin
  S := CStream.Create;
  try
    S.ConvertFromString(str);
    if S.ReadInteger = 101 then
    begin
      i_numb := S.ReadInteger;
      SetLength(i_val, i_numb);
      for i := 0 to i_numb - 1 do
        i_val[i] := ReadValue(S);
      Result := True;
    end
    else
      Result := False;
  finally
    S.Free;
  end;
end;

procedure CDS_Stack.Clear;
begin
  i_numb := 0;
  SetLength(i_val, 0);
end;

procedure CDS_Stack.Push(val: RValue);
begin
  if Length(i_val) <= i_numb then
    SetLength(i_val, i_numb + 16);
  i_val[i_numb] := val;
  Inc(i_numb);
end;

function CDS_Stack.Pop: RValue;
begin
  if i_numb = 0 then
  begin
    Result.val := 0.0;
    Result.kind := VALUE_REAL;
  end
  else
  begin
    Result := i_val[i_numb - 1];
    Dec(i_numb);
  end;
end;

function CDS_Stack.Top: RValue;
begin
  if i_numb = 0 then
  begin
    Result.val := 0.0;
    Result.kind := VALUE_REAL;
  end
  else
    Result := i_val[i_numb - 1];
end;

function CDS_Stack.Empty: Boolean;
begin
  Result := (i_numb = 0);
end;

destructor CDS_Stack.Destroy;
begin
  Clear;
  inherited Destroy;
end;

{ CDS_Queue }

function CDS_Queue.GetSize: Integer;
begin
  Result := i_last - i_first;
end;

constructor CDS_Queue.Create;
begin
  Clear;
end;

procedure CDS_Queue.Assign(data: CDS_Queue);
var
  i: Integer;
begin
  if data = nil then
    Clear
  else
  begin
    i_last := data.i_last;
    i_first := data.i_first;
    SetLength(i_val, Length(data.i_val));
    for i := 0 to Length(data.i_val) - 1 do
      i_val[i] := data.i_val[i];
  end;
end;

function CDS_Queue.WriteToString: string;
var
  S: CStream;
  i: Integer;
begin
  S := CStream.Create;
  S.WriteInteger(201);
  S.WriteInteger(i_last);
  S.WriteInteger(i_first);
  S.WriteInteger(Length(i_val));
  for i := 0 to Length(i_val) - 1 do
    WriteValue(S, i_val[i]);
  Result := S.ConvertToString;
  S.Free;
end;

function CDS_Queue.ReadFromString(str: string): Boolean;
var
  S: CStream;
  n, i: Integer;
begin
  S := CStream.Create;
  try
    S.ConvertFromString(str);
    if S.ReadInteger = 201 then
    begin
      i_last := S.ReadInteger;
      i_first := S.ReadInteger;
      n := S.ReadInteger;
      SetLength(i_val, n);
      for i := 0 to n - 1 do
        i_val[i] := ReadValue(S);
      Result := True;
    end
    else
      Result := False;
  finally
    S.Free;
  end;
end;

procedure CDS_Queue.Clear;
begin
  i_last := 0;
  i_first := 0;
  SetLength(i_val, 0);
end;

procedure CDS_Queue.Enqueue(val: RValue);
begin
  if Length(i_val) <= i_last then
    SetLength(i_val, i_last + 16);
  i_val[i_last] := val;
  Inc(i_last);
end;

function CDS_Queue.Dequeue: RValue;
var
  i: Integer;
begin
  if i_first = i_last then
  begin
    Result.val := 0.0;
    Result.kind := VALUE_REAL;
  end
  else
  begin
    Result := i_val[i_first];
    Inc(i_first);
  end;
  if (i_first > 16) and (i_first > i_last div 2) then
  begin
    for i := 0 to i_last - i_first - 1 do
      i_val[i] := i_val[i + i_first];
    i_last := i_last - i_first;
    i_first := 0;
  end;
end;

function CDS_Queue.Head: RValue;
begin
  if i_first = i_last then
  begin
    Result.val := 0.0;
    Result.kind := VALUE_REAL;
  end
  else
    Result := i_val[i_first];
end;

function CDS_Queue.Tail: RValue;
begin
  if i_first = i_last then
  begin
    Result.val := 0.0;
    Result.kind := VALUE_REAL;
  end
  else
    Result := i_val[i_last - 1];
end;

function CDS_Queue.Empty: Boolean;
begin
  Result := (i_last = i_first);
end;

destructor CDS_Queue.Destroy;
begin
  Clear;
  inherited Destroy;
end;

{ CDS_List }

constructor CDS_List.Create;
begin
  Clear;
end;

procedure CDS_List.Assign(data: CDS_List);
var
  i: Integer;
begin
  if data = nil then
    Clear
  else
  begin
    i_numb := data.i_numb;
    SetLength(i_val, Length(data.i_val));
    for i := 0 to Length(data.i_val) - 1 do
      i_val[i] := data.i_val[i];
  end;
end;

function CDS_List.WriteToString: string;
var
  S: CStream;
  i: Integer;
begin
  S := CStream.Create;
  S.WriteInteger(301);
  S.WriteInteger(i_numb);
  for i := 0 to i_numb - 1 do
    WriteValue(S, i_val[i]);
  Result := S.ConvertToString;
  S.Free;
end;

function CDS_List.ReadFromString(str: string): Boolean;
var
  S: CStream;
  i: Integer;
begin
  S := CStream.Create;
  try
    S.ConvertFromString(str);
    if S.ReadInteger = 301 then
    begin
      i_numb := S.ReadInteger;
      SetLength(i_val, i_numb);
      for i := 0 to i_numb - 1 do
        i_val[i] := ReadValue(S);
      Result := True;
    end
    else
      Result := False;
  finally
    S.Free;
  end;
end;

procedure CDS_List.Clear;
begin
  i_numb := 0;
  SetLength(i_val, 0);
end;

procedure CDS_List.Add(val: RValue);
begin
  if Length(i_val) <= i_numb then
    SetLength(i_val, i_numb + 16);
  i_val[i_numb] := val;
  Inc(i_numb);
end;

procedure CDS_List.Insert(pos: Integer; val: RValue);
var
  i: Integer;
begin
  if (pos >= 0) and (pos <= i_numb) then
  begin
    if Length(i_val) <= i_numb then
      SetLength(i_val, i_numb + 16);
    for i := i_numb - 1 downto pos do
      i_val[i + 1] := i_val[i];
    i_val[pos] := val;
    Inc(i_numb);
  end;
end;

procedure CDS_List.Replace(pos: Integer; val: RValue);
begin
  if (pos >= 0) and (pos < i_numb) then
    i_val[pos] := val;
end;

procedure CDS_List.Delete(pos: Integer);
var
  i: Integer;
begin
  if (pos >= 0) and (pos < i_numb) then
  begin
    for i := pos to i_numb - 2 do
      i_val[i] := i_val[i + 1];
    Dec(i_numb);
  end;
end;

function CDS_List.Empty: Boolean;
begin
  Result := (i_numb = 0);
end;

function CDS_List.Find(val: RValue): Integer;
var
  i: Integer;
begin
  Result := -1;
  for i := 0 to i_numb - 1 do
    if CompareVal(i_val[i], val) = 0 then
    begin
      Result := i;
      Exit;
    end;
end;

function CDS_List.GetValue(pos: Integer): RValue;
begin
  if (pos >= 0) and (pos < i_numb) then
    Result := i_val[pos]
  else
  begin
    Result.val := 0.0;
    Result.kind := VALUE_REAL;
  end;
end;

procedure CDS_List.Sort(ascend: Boolean);
var
  i, j: Integer;
  tmp: RValue;
begin
  for i := 1 to i_numb - 1 do
    for j := i downto 1 do
    begin
      if (CompareVal(i_val[j - 1], i_val[j]) > 0) <> ascend then
        Break;
      tmp := i_val[j - 1];
      i_val[j - 1] := i_val[j];
      i_val[j] := tmp;
    end;
end;

procedure CDS_List.Shuffle;
var
  i, i1, i2: Integer;
  tmp: RValue;
begin
  for i := 1 to 8 * i_numb do
  begin
    i1 := Random(i_numb);
    i2 := Random(i_numb);
    tmp := i_val[i1];
    i_val[i1] := i_val[i2];
    i_val[i2] := tmp;
  end;
end;

destructor CDS_List.Destroy;
begin
  Clear;
  inherited Destroy;
end;

{ CDS_Map }

function CDS_Map.FindFirstIndex(key: RValue; i1, i2: Integer): Integer;
var
  i, mid: Integer;
begin
  if i2 - i1 < 8 then
  begin
    Result := -1;
    for i := i1 to i2 do
      if CompareVal(i_key[i], key) >= 0 then
      begin
        Result := i;
        Exit;
      end;
  end
  else
  begin
    mid := (i1 + i2) div 2;
    if CompareVal(i_key[mid], key) < 0 then
      Result := FindFirstIndex(key, mid + 1, i2)
    else
      Result := FindFirstIndex(key, i1, mid);
  end;
end;

function CDS_Map.FindLastIndex(key: RValue; i1, i2: Integer): Integer;
var
  i, mid: Integer;
begin
  if i2 - i1 < 8 then
  begin
    Result := -1;
    for i := i2 downto i1 do
      if CompareVal(i_key[i], key) <= 0 then
      begin
        Result := i;
        Exit;
      end;
  end
  else
  begin
    mid := (i1 + i2) div 2;
    if CompareVal(i_key[mid], key) > 0 then
      Result := FindLastIndex(key, i1, mid - 1)
    else
      Result := FindLastIndex(key, mid, i2);
  end;
end;

constructor CDS_Map.Create;
begin
  Clear;
end;

procedure CDS_Map.Assign(data: CDS_Map);
var
  i: Integer;
begin
  if data = nil then
    Clear
  else
  begin
    i_numb := data.i_numb;
    SetLength(i_key, Length(data.i_key));
    for i := 0 to Length(data.i_key) - 1 do
      i_key[i] := data.i_key[i];
    SetLength(i_val, Length(data.i_val));
    for i := 0 to Length(data.i_val) - 1 do
      i_val[i] := data.i_val[i];
  end;
end;

function CDS_Map.WriteToString: string;
var
  S: CStream;
  i: Integer;
begin
  S := CStream.Create;
  S.WriteInteger(401);
  S.WriteInteger(i_numb);
  for i := 0 to i_numb - 1 do
    WriteValue(S, i_key[i]);
  for i := 0 to i_numb - 1 do
    WriteValue(S, i_val[i]);
  Result := S.ConvertToString;
  S.Free;
end;

function CDS_Map.ReadFromString(str: string): Boolean;
var
  S: CStream;
  i: Integer;
begin
  S := CStream.Create;
  try
    S.ConvertFromString(str);
    if S.ReadInteger = 401 then
    begin
      i_numb := S.ReadInteger;
      SetLength(i_key, i_numb);
      for i := 0 to i_numb - 1 do
        i_key[i] := ReadValue(S);
      SetLength(i_val, i_numb);
      for i := 0 to i_numb - 1 do
        i_val[i] := ReadValue(S);
      Result := True;
    end
    else
      Result := False;
  finally
    S.Free;
  end;
end;

procedure CDS_Map.Clear;
begin
  i_numb := 0;
  SetLength(i_key, 0);
  SetLength(i_val, 0);
end;

procedure CDS_Map.Add(key, val: RValue);
var
  ind, i: Integer;
begin
  if Length(i_val) <= i_numb then
  begin
    SetLength(i_key, i_numb + 16);
    SetLength(i_val, i_numb + 16);
  end;
  ind := FindLastIndex(key, 0, i_numb - 1) + 1;
  for i := i_numb - 1 downto ind do
  begin
    i_key[i + 1] := i_key[i];
    i_val[i + 1] := i_val[i];
  end;
  i_key[ind] := key;
  i_val[ind] := val;
  Inc(i_numb);
end;

procedure CDS_Map.Replace(key, val: RValue);
var
  ind: Integer;
begin
  ind := FindFirstIndex(key, 0, i_numb - 1);
  if (ind >= 0) and (CompareVal(i_key[ind], key) = 0) then
    i_val[ind] := val;
end;

procedure CDS_Map.Delete(key: RValue);
var
  ind, i: Integer;
begin
  ind := FindFirstIndex(key, 0, i_numb - 1);
  if (ind >= 0) and (CompareVal(i_key[ind], key) = 0) then
  begin
    for i := ind to i_numb - 2 do
    begin
      i_key[i] := i_key[i + 1];
      i_val[i] := i_val[i + 1];
    end;
    Dec(i_numb);
  end;
end;

function CDS_Map.Empty: Boolean;
begin
  Result := (i_numb = 0);
end;

function CDS_Map.Exists(key: RValue): Boolean;
var
  ind: Integer;
begin
  ind := FindFirstIndex(key, 0, i_numb - 1);
  Result := (ind >= 0) and (CompareVal(i_key[ind], key) = 0);
end;

function CDS_Map.Find(key: RValue): RValue;
var
  ind: Integer;
begin
  ind := FindFirstIndex(key, 0, i_numb - 1);
  if (ind < 0) or (CompareVal(i_key[ind], key) <> 0) then
  begin
    Result.val := 0.0;
    Result.kind := VALUE_REAL;
  end
  else
    Result := i_val[ind];
end;

function CDS_Map.FindPrevious(key: RValue): RValue;
var
  ind: Integer;
begin
  ind := FindFirstIndex(key, 0, i_numb - 1) - 1;
  if ind < 0 then
  begin
    Result.val := 0.0;
    Result.kind := VALUE_REAL;
  end
  else
    Result := i_key[ind];
end;

function CDS_Map.FindNext(key: RValue): RValue;
var
  ind: Integer;
begin
  ind := FindLastIndex(key, 0, i_numb - 1) + 1;
  if ind >= i_numb then
  begin
    Result.val := 0.0;
    Result.kind := VALUE_REAL;
  end
  else
    Result := i_key[ind];
end;

function CDS_Map.FindFirst: RValue;
begin
  if i_numb > 0 then
    Result := i_key[0]
  else
  begin
    Result.val := 0.0;
    Result.kind := VALUE_REAL;
  end;
end;

function CDS_Map.FindLast: RValue;
begin
  if i_numb > 0 then
    Result := i_key[i_numb - 1]
  else
  begin
    Result.val := 0.0;
    Result.kind := VALUE_REAL;
  end;
end;

destructor CDS_Map.Destroy;
begin
  Clear;
  inherited Destroy;
end;

{ CDS_Priority }

constructor CDS_Priority.Create;
begin
  Clear;
end;

procedure CDS_Priority.Assign(data: CDS_Priority);
var
  i: Integer;
begin
  if data = nil then
    Clear
  else
  begin
    i_numb := data.i_numb;
    SetLength(i_val, Length(data.i_val));
    for i := 0 to Length(data.i_val) - 1 do
      i_val[i] := data.i_val[i];
    SetLength(i_priority, Length(data.i_priority));
    for i := 0 to Length(data.i_priority) - 1 do
      i_priority[i] := data.i_priority[i];
  end;
end;

function CDS_Priority.WriteToString: string;
var
  S: CStream;
  i: Integer;
begin
  S := CStream.Create;
  S.WriteInteger(501);
  S.WriteInteger(i_numb);
  for i := 0 to i_numb - 1 do
    WriteValue(S, i_priority[i]);
  for i := 0 to i_numb - 1 do
    WriteValue(S, i_val[i]);
  Result := S.ConvertToString;
  S.Free;
end;

function CDS_Priority.ReadFromString(str: string): Boolean;
var
  S: CStream;
  i: Integer;
begin
  S := CStream.Create;
  try
    S.ConvertFromString(str);
    if S.ReadInteger = 501 then
    begin
      i_numb := S.ReadInteger;
      SetLength(i_priority, i_numb);
      for i := 0 to i_numb - 1 do
        i_priority[i] := ReadValue(S);
      SetLength(i_val, i_numb);
      for i := 0 to i_numb - 1 do
        i_val[i] := ReadValue(S);
      Result := True;
    end
    else
      Result := False;
  finally
    S.Free;
  end;
end;

procedure CDS_Priority.Clear;
begin
  i_numb := 0;
  SetLength(i_val, 0);
  SetLength(i_priority, 0);
end;

procedure CDS_Priority.Add(val, prio: RValue);
begin
  if Length(i_val) <= i_numb then
  begin
    SetLength(i_val, i_numb + 16);
    SetLength(i_priority, i_numb + 16);
  end;
  i_val[i_numb] := val;
  i_priority[i_numb] := prio;
  Inc(i_numb);
end;

procedure CDS_Priority.Change(val, prio: RValue);
var
  i: Integer;
begin
  for i := 0 to i_numb - 1 do
    if CompareVal(i_val[i], val) = 0 then
    begin
      i_priority[i] := prio;
      Exit;
    end;
end;

function CDS_Priority.Find(val: RValue): RValue;
var
  i: Integer;
begin
  for i := 0 to i_numb - 1 do
    if CompareVal(i_val[i], val) = 0 then
    begin
      Result := i_priority[i];
      Exit;
    end;
  Result.val := 0.0;
  Result.kind := VALUE_REAL;
end;

procedure CDS_Priority.Delete(val: RValue);
var
  i: Integer;
begin
  for i := 0 to i_numb - 1 do
    if CompareVal(i_val[i], val) = 0 then
    begin
      i_val[i] := i_val[i_numb - 1];
      i_priority[i] := i_priority[i_numb - 1];
      Dec(i_numb);
      Exit;
    end;
end;

function CDS_Priority.DeleteMin: RValue;
var
  ind, i: Integer;
begin
  if i_numb = 0 then
  begin
    Result.val := 0.0;
    Result.kind := VALUE_REAL;
  end
  else
  begin
    ind := 0;
    for i := 1 to i_numb - 1 do
      if CompareVal(i_priority[i], i_priority[ind]) < 0 then
        ind := i;
    Result := i_val[ind];
    i_val[ind] := i_val[i_numb - 1];
    i_priority[ind] := i_priority[i_numb - 1];
    Dec(i_numb);
  end;
end;

function CDS_Priority.FindMin: RValue;
var
  ind, i: Integer;
begin
  if i_numb = 0 then
  begin
    Result.val := 0.0;
    Result.kind := VALUE_REAL;
  end
  else
  begin
    ind := 0;
    for i := 1 to i_numb - 1 do
      if CompareVal(i_priority[i], i_priority[ind]) < 0 then
        ind := i;
    Result := i_val[ind];
  end;
end;

function CDS_Priority.DeleteMax: RValue;
var
  ind, i: Integer;
begin
  if i_numb = 0 then
  begin
    Result.val := 0.0;
    Result.kind := VALUE_REAL;
  end
  else
  begin
    ind := 0;
    for i := 1 to i_numb - 1 do
      if CompareVal(i_priority[i], i_priority[ind]) > 0 then
        ind := i;
    Result := i_val[ind];
    i_val[ind] := i_val[i_numb - 1];
    i_priority[ind] := i_priority[i_numb - 1];
    Dec(i_numb);
  end;
end;

function CDS_Priority.FindMax: RValue;
var
  ind, i: Integer;
begin
  if i_numb = 0 then
  begin
    Result.val := 0.0;
    Result.kind := VALUE_REAL;
  end
  else
  begin
    ind := 0;
    for i := 1 to i_numb - 1 do
      if CompareVal(i_priority[i], i_priority[ind]) > 0 then
        ind := i;
    Result := i_val[ind];
  end;
end;

function CDS_Priority.Empty: Boolean;
begin
  Result := (i_numb = 0);
end;

destructor CDS_Priority.Destroy;
begin
  Clear;
  inherited Destroy;
end;

{ CDS_Grid }

constructor CDS_Grid.Create(w, h: Integer);
var
  i: Integer;
begin
  SetLength(i_val, w);
  for i := 0 to w - 1 do
    SetLength(i_val[i], h);
  i_w := w;
  i_h := h;
end;

procedure CDS_Grid.Assign(data: CDS_Grid);
var
  i, j: Integer;
begin
  if data = nil then
    Resize(0, 0)
  else
  begin
    i_w := data.i_w;
    i_h := data.i_h;
    SetLength(i_val, i_w);
    for i := 0 to i_w - 1 do
      SetLength(i_val[i], i_h);
    for i := 0 to i_w - 1 do
      for j := 0 to i_h - 1 do
        i_val[i][j] := data.i_val[i][j];
  end;
end;

function CDS_Grid.WriteToString: string;
var
  S: CStream;
  i, j: Integer;
begin
  S := CStream.Create;
  S.WriteInteger(601);
  S.WriteInteger(i_w);
  S.WriteInteger(i_h);
  for i := 0 to i_w - 1 do
    for j := 0 to i_h - 1 do
      WriteValue(S, i_val[i][j]);
  Result := S.ConvertToString;
  S.Free;
end;

function CDS_Grid.ReadFromString(str: string): Boolean;
var
  S: CStream;
  i, j: Integer;
begin
  S := CStream.Create;
  try
    S.ConvertFromString(str);
    if S.ReadInteger = 601 then
    begin
      i_w := S.ReadInteger;
      i_h := S.ReadInteger;
      SetLength(i_val, i_w);
      for i := 0 to i_w - 1 do
        SetLength(i_val[i], i_h);
      for i := 0 to i_w - 1 do
        for j := 0 to i_h - 1 do
          i_val[i][j] := ReadValue(S);
      Result := True;
    end
    else
      Result := False;
  finally
    S.Free;
  end;
end;

procedure CDS_Grid.Resize(w, h: Integer);
var
  i: Integer;
begin
  for i := w to i_w - 1 do
    SetLength(i_val[i], 0);
  SetLength(i_val, w);
  for i := 0 to w - 1 do
    SetLength(i_val[i], h);
  i_w := w;
  i_h := h;
end;

procedure CDS_Grid.Clear(val: RValue);
var
  i, j: Integer;
begin
  for i := 0 to i_w - 1 do
    for j := 0 to i_h - 1 do
      i_val[i][j] := val;
end;

procedure CDS_Grid.Cell_Operation(op, x, y: Integer; val: RValue);
begin
  if (x >= 0) and (x < i_w) and (y >= 0) and (y < i_h) then
    DoOperation(op, i_val[x][y], val);
end;

procedure CDS_Grid.Region_Operation(op, x1, y1, x2, y2: Integer; val: RValue);
var
  i, j: Integer;
begin
  for i := Max(0, Min(x1, x2)) to Min(i_w - 1, Max(x1, x2)) do
    for j := Max(0, Min(y1, y2)) to Min(i_h - 1, Max(y1, y2)) do
      DoOperation(op, i_val[i][j], val);
end;

procedure CDS_Grid.Disk_Operation(op: Integer; xm, ym, r: Real; val: RValue);
var
  x1, x2, y1, y2, i, j: Integer;
begin
  x1 := Max(0, Floor(xm - r));
  x2 := Min(i_w - 1, Ceil(xm + r));
  y1 := Max(0, Floor(ym - r));
  y2 := Min(i_h - 1, Ceil(ym + r));
  for i := x1 to x2 do
    for j := y1 to y2 do
      if (i - xm) * (i - xm) + (j - ym) * (j - ym) <= r * r then
        DoOperation(op, i_val[i][j], val);
end;

procedure CDS_Grid.Grid_Operation(op: Integer; source: CDS_Grid; x1, y1, x2, y2, xpos, ypos: Integer);
var
  sx1, sx2, sy1, sy2, i, j: Integer;
begin
  sx1 := Max(0, Min(x1, x2));
  sx2 := Min(source.i_w - 1, Max(x1, x2));
  sy1 := Max(0, Min(y1, y2));
  sy2 := Min(source.i_h - 1, Max(y1, y2));
  if xpos < 0 then
  begin
    sx1 := sx1 - xpos;
    xpos := 0;
  end;
  if ypos < 0 then
  begin
    sy1 := sy1 - ypos;
    ypos := 0;
  end;
  if sx2 + xpos > i_w - 1 then
    sx2 := i_w - 1 - xpos;
  if sy2 + ypos > i_h - 1 then
    sy2 := i_h - 1 - ypos;
  if (sx1 >= xpos) and (sy1 >= ypos) then
    for i := sx1 to sx2 do
      for j := sy1 to sy2 do
        DoOperation(op, i_val[i + xpos - sx1][j + ypos - sy1], source.i_val[i][j]);
  if (sx1 < xpos) and (sy1 >= ypos) then
    for i := sx2 downto sx1 do
      for j := sy1 to sy2 do
        DoOperation(op, i_val[i + xpos - sx1][j + ypos - sy1], source.i_val[i][j]);
  if (sx1 >= xpos) and (sy1 < ypos) then
    for i := sx1 to sx2 do
      for j := sy2 downto sy1 do
        DoOperation(op, i_val[i + xpos - sx1][j + ypos - sy1], source.i_val[i][j]);
  if (sx1 < xpos) and (sy1 < ypos) then
    for i := sx2 downto sx1 do
      for j := sy2 downto sy1 do
        DoOperation(op, i_val[i + xpos - sx1][j + ypos - sy1], source.i_val[i][j]);
end;

function CDS_Grid.Get_Cell(x, y: Integer): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if (x >= 0) and (x < i_w) and (y >= 0) and (y < i_h) then
    Result := i_val[x][y];
end;

function CDS_Grid.Get_Sum(x1, y1, x2, y2: Integer): RValue;
var
  i, j: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  for i := Max(0, Min(x1, x2)) to Min(i_w - 1, Max(x1, x2)) do
    for j := Max(0, Min(y1, y2)) to Min(i_h - 1, Max(y1, y2)) do
      if i_val[i][j].kind = VALUE_REAL then
        Result.val := Result.val + i_val[i][j].val;
end;

function CDS_Grid.Get_Max(x1, y1, x2, y2: Integer): RValue;
var
  i, j: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -100000000.0;
  for i := Max(0, Min(x1, x2)) to Min(i_w - 1, Max(x1, x2)) do
    for j := Max(0, Min(y1, y2)) to Min(i_h - 1, Max(y1, y2)) do
      if i_val[i][j].kind = VALUE_REAL then
        Result.val := Max(Result.val, i_val[i][j].val);
end;

function CDS_Grid.Get_Min(x1, y1, x2, y2: Integer): RValue;
var
  i, j: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 100000000.0;
  for i := Max(0, Min(x1, x2)) to Min(i_w - 1, Max(x1, x2)) do
    for j := Max(0, Min(y1, y2)) to Min(i_h - 1, Max(y1, y2)) do
      if i_val[i][j].kind = VALUE_REAL then
        Result.val := Min(Result.val, i_val[i][j].val);
end;

function CDS_Grid.Get_Mean(x1, y1, x2, y2: Integer): RValue;
var
  i, j, n: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  n := 0;
  for i := Max(0, Min(x1, x2)) to Min(i_w - 1, Max(x1, x2)) do
    for j := Max(0, Min(y1, y2)) to Min(i_h - 1, Max(y1, y2)) do
      if i_val[i][j].kind = VALUE_REAL then
      begin
        Inc(n);
        Result.val := Result.val + i_val[i][j].val;
      end;
  if n > 0 then
    Result.val := Result.val / n;
end;

function CDS_Grid.Get_Disk_Sum(xm, ym, r: Real): RValue;
var
  x1, x2, y1, y2, i, j: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  x1 := Max(0, Floor(xm - r));
  x2 := Min(i_w - 1, Ceil(xm + r));
  y1 := Max(0, Floor(ym - r));
  y2 := Min(i_h - 1, Ceil(ym + r));
  for i := x1 to x2 do
    for j := y1 to y2 do
      if ((i - xm) * (i - xm) + (j - ym) * (j - ym) <= r * r) and
         (i_val[i][j].kind = VALUE_REAL) then
        Result.val := Result.val + i_val[i][j].val;
end;

function CDS_Grid.Get_Disk_Max(xm, ym, r: Real): RValue;
var
  x1, x2, y1, y2, i, j: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -100000000.0;
  x1 := Max(0, Floor(xm - r));
  x2 := Min(i_w - 1, Ceil(xm + r));
  y1 := Max(0, Floor(ym - r));
  y2 := Min(i_h - 1, Ceil(ym + r));
  for i := x1 to x2 do
    for j := y1 to y2 do
      if ((i - xm) * (i - xm) + (j - ym) * (j - ym) <= r * r) and
         (i_val[i][j].kind = VALUE_REAL) then
        Result.val := Max(Result.val, i_val[i][j].val);
end;

function CDS_Grid.Get_Disk_Min(xm, ym, r: Real): RValue;
var
  x1, x2, y1, y2, i, j: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 100000000.0;
  x1 := Max(0, Floor(xm - r));
  x2 := Min(i_w - 1, Ceil(xm + r));
  y1 := Max(0, Floor(ym - r));
  y2 := Min(i_h - 1, Ceil(ym + r));
  for i := x1 to x2 do
    for j := y1 to y2 do
      if ((i - xm) * (i - xm) + (j - ym) * (j - ym) <= r * r) and
         (i_val[i][j].kind = VALUE_REAL) then
        Result.val := Min(Result.val, i_val[i][j].val);
end;

function CDS_Grid.Get_Disk_Mean(xm, ym, r: Real): RValue;
var
  x1, x2, y1, y2, i, j, n: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  n := 0;
  x1 := Max(0, Floor(xm - r));
  x2 := Min(i_w - 1, Ceil(xm + r));
  y1 := Max(0, Floor(ym - r));
  y2 := Min(i_h - 1, Ceil(ym + r));
  for i := x1 to x2 do
    for j := y1 to y2 do
      if ((i - xm) * (i - xm) + (j - ym) * (j - ym) <= r * r) and
         (i_val[i][j].kind = VALUE_REAL) then
      begin
        Inc(n);
        Result.val := Result.val + i_val[i][j].val;
      end;
  if n > 0 then
    Result.val := Result.val / n;
end;

function CDS_Grid.Value_Exists(x1, y1, x2, y2: Integer; val: RValue): RValue;
var
  i, j: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  for i := Max(0, Min(x1, x2)) to Min(i_w - 1, Max(x1, x2)) do
    for j := Max(0, Min(y1, y2)) to Min(i_h - 1, Max(y1, y2)) do
      if CompareVal(i_val[i][j], val) = 0 then
      begin
        Result.val := 1.0;
        Exit;
      end;
end;

function CDS_Grid.Value_X(x1, y1, x2, y2: Integer; val: RValue): RValue;
var
  i, j: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  for i := Max(0, Min(x1, x2)) to Min(i_w - 1, Max(x1, x2)) do
    for j := Max(0, Min(y1, y2)) to Min(i_h - 1, Max(y1, y2)) do
      if CompareVal(i_val[i][j], val) = 0 then
      begin
        Result.val := i;
        Exit;
      end;
end;

function CDS_Grid.Value_Y(x1, y1, x2, y2: Integer; val: RValue): RValue;
var
  i, j: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  for i := Max(0, Min(x1, x2)) to Min(i_w - 1, Max(x1, x2)) do
    for j := Max(0, Min(y1, y2)) to Min(i_h - 1, Max(y1, y2)) do
      if CompareVal(i_val[i][j], val) = 0 then
      begin
        Result.val := j;
        Exit;
      end;
end;

function CDS_Grid.Value_Disk_Exists(xm, ym, r: Real; val: RValue): RValue;
var
  x1, x2, y1, y2, i, j: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  x1 := Max(0, Floor(xm - r));
  x2 := Min(i_w - 1, Ceil(xm + r));
  y1 := Max(0, Floor(ym - r));
  y2 := Min(i_h - 1, Ceil(ym + r));
  for i := x1 to x2 do
    for j := y1 to y2 do
      if ((i - xm) * (i - xm) + (j - ym) * (j - ym) <= r * r) and
         (CompareVal(i_val[i][j], val) = 0) then
      begin
        Result.val := 1.0;
        Exit;
      end;
end;

function CDS_Grid.Value_Disk_X(xm, ym, r: Real; val: RValue): RValue;
var
  x1, x2, y1, y2, i, j: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  x1 := Max(0, Floor(xm - r));
  x2 := Min(i_w - 1, Ceil(xm + r));
  y1 := Max(0, Floor(ym - r));
  y2 := Min(i_h - 1, Ceil(ym + r));
  for i := x1 to x2 do
    for j := y1 to y2 do
      if ((i - xm) * (i - xm) + (j - ym) * (j - ym) <= r * r) and
         (CompareVal(i_val[i][j], val) = 0) then
      begin
        Result.val := i;
        Exit;
      end;
end;

function CDS_Grid.Value_Disk_Y(xm, ym, r: Real; val: RValue): RValue;
var
  x1, x2, y1, y2, i, j: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  x1 := Max(0, Floor(xm - r));
  x2 := Min(i_w - 1, Ceil(xm + r));
  y1 := Max(0, Floor(ym - r));
  y2 := Min(i_h - 1, Ceil(ym + r));
  for i := x1 to x2 do
    for j := y1 to y2 do
      if ((i - xm) * (i - xm) + (j - ym) * (j - ym) <= r * r) and
         (CompareVal(i_val[i][j], val) = 0) then
      begin
        Result.val := j;
        Exit;
      end;
end;

procedure CDS_Grid.Shuffle;
var
  i, x1, x2, y1, y2: Integer;
  tmp: RValue;
begin
  for i := 1 to 8 * i_w * i_h do
  begin
    x1 := Random(i_w);
    x2 := Random(i_w);
    y1 := Random(i_h);
    y2 := Random(i_h);
    tmp := i_val[x1][y1];
    i_val[x1][y1] := i_val[x2][y2];
    i_val[x2][y2] := tmp;
  end;
end;

destructor CDS_Grid.Destroy;
var
  i: Integer;
begin
  for i := 0 to i_w - 1 do
    SetLength(i_val[i], 0);
  SetLength(i_val, 0);
  inherited Destroy;
end;

end.
