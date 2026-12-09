unit GLGrab;

{$mode delphi}

interface

uses
  SysUtils, GL
  {$IFDEF DARWIN}, MacOSAll, CocoaAll{$ENDIF};

procedure SwizzleBitmap(data: Pointer; rowBytes, height: Integer);
{$IFDEF DARWIN}
function GrabViaOpenGL(display: CGDirectDisplayID; srcRect: CGRect): CGImageRef;
{$ENDIF}

implementation

procedure SwizzleBitmap(data: Pointer; rowBytes, height: Integer);
var
  top, bottom: Integer;
  buffer: Pointer;
  topP, bottomP: PByte;
begin
  top := 0;
  bottom := height - 1;
  GetMem(buffer, rowBytes);
  while top < bottom do
  begin
    topP := PByte(data) + (top * rowBytes);
    bottomP := PByte(data) + (bottom * rowBytes);
    Move(topP^, buffer^, rowBytes);
    Move(bottomP^, topP^, rowBytes);
    Move(buffer^, bottomP^, rowBytes);
    Inc(top);
    Dec(bottom);
  end;
  FreeMem(buffer);
end;

{$IFDEF DARWIN}
function GrabViaOpenGL(display: CGDirectDisplayID; srcRect: CGRect): CGImageRef;
const
  DefaultAttribs: array[0..3] of CGLPixelFormatAttribute = (
    kCGLPFAFullScreen,
    kCGLPFADisplayMask,
    0,
    0
  );
var
  attribs: array[0..3] of CGLPixelFormatAttribute;
  pix: CGLPixelFormatObj;
  npix: GLint;
  ctx: CGLContextObj;
  space: CGColorSpaceRef;
  width, height, bytesPerRow, byteSize: LongWord;
  data: Pointer;
  context: CGContextRef;
begin
  Result := nil;
  attribs := DefaultAttribs;
  space := CGColorSpaceCreateWithName(kCGColorSpaceGenericRGB);
  if display = 0 then
    display := CGMainDisplayID;
  attribs[2] := CGDisplayIDToOpenGLDisplayMask(display);
  CGLChoosePixelFormat(@attribs[0], @pix, @npix);
  if pix = nil then Exit;
  CGLCreateContext(pix, nil, @ctx);
  CGLDestroyPixelFormat(pix);
  if ctx = nil then Exit;
  CGLSetCurrentContext(ctx);
  CGLSetFullScreen(ctx);
  glReadBuffer(GL_FRONT);
  width := Trunc(srcRect.size.width);
  height := Trunc(srcRect.size.height);
  bytesPerRow := (4 * width + 3) and not LongWord(3);
  byteSize := height * bytesPerRow;
  GetMem(data, byteSize);
  if data <> nil then
  begin
    context := CGBitmapContextCreate(data, width, height, 8, bytesPerRow, space, kCGImageAlphaNoneSkipFirst);
    CFRelease(space);
    glFinish;
    glPixelStorei(GL_PACK_ALIGNMENT, 4);
    glPixelStorei(GL_PACK_ROW_LENGTH, 0);
    glPixelStorei(GL_PACK_SKIP_ROWS, 0);
    glPixelStorei(GL_PACK_SKIP_PIXELS, 0);
    glReadPixels(Trunc(srcRect.origin.x), Trunc(srcRect.origin.y), width, height,
      GL_BGRA, GL_UNSIGNED_INT_8_8_8_8_REV, data);
    SwizzleBitmap(data, bytesPerRow, height);
    Result := CGBitmapContextCreateImage(context);
    CFRelease(context);
    FreeMem(data);
  end;
  CGLSetCurrentContext(nil);
  CGLClearDrawable(ctx);
  CGLDestroyContext(ctx);
end;
{$ENDIF}

end.
