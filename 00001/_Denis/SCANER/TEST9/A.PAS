uses objects;
var
  S1, S2: TDosStream;
  A: array[0..2047] of byte;
begin
  S1.Init('c921.tsk', stOpenRead);
  FillChar(A, 2048, #255);
  S1.Read(A, S1.GetSize);
  S2.Init('c921.064', stCreate);
  S2.Write(A, 2048);
  S1.Done;
  S2.Done;
end.