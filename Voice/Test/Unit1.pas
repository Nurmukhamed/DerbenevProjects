unit Unit1;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Commint;

type
  TForm1 = class(TForm)
    Button1: TButton;
    Label1: TLabel;
    SourceFileLabel: TLabel;
    ProgressLabel: TLabel;
    procedure FormActivate(Sender: TObject);
    procedure Button1Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form1: TForm1;
  SourceFile:  file of char;
  ResultsFile:  file of char;

implementation

{$R *.DFM}

procedure TForm1.FormActivate(Sender: TObject);
begin
     AssignFile(ResultsFile,'results.txt');
     AssignFile(SourceFile,'source.txt');
     Reset(SourceFile);
     Rewrite(ResultsFile);
     Label1.Caption:=IntToStr(FileSize(SourceFile));
end;

procedure TForm1.Button1Click(Sender: TObject);
Var i1,i2,j: char;
    Delta,Delta1:integer;
    Position,Length: longint;
    Space,Plus,Minus:char;
    Value:char;
begin
     Space:=' '; Plus:='+'; Minus:='-';
     Length:=FileSize(SourceFile);
     if Length>0 then
     Begin
          Length:=Length-1;
          Read(SourceFile,i1);
          For Position:=0 to Length-1 do
          Begin
              Read(SourceFile,i2);
              Delta:=ord(i2)-ord(i1);
              If Delta>=0 then Write(ResultsFile,Space,Plus)
              else Write(ResultsFile,Space,Minus);
              if i2>i1 then j:=chr(ord(i2)-ord(i1))
              else j:=chr(ord(i1)-ord(i2));
                   Delta1:=ord(j);
                   Delta:=(Delta1 div 100);
                  Value:=chr(ord('0')+Delta);
                  Write(ResultsFile,Value);
                   Delta:=((Delta1-((Delta1 div 100)*100)) div 10);
                  Value:=chr(ord('0')+Delta);
                  Write(ResultsFile,Value);
                   Delta:=ord(j);
                   Delta:=(Delta1-((Delta1 div 100)*100)-((Delta1 div 10)*10));
                  Value:=chr(ord('0')+Delta);
                  Write(ResultsFile,Value);
              i1:=i2;
          End;
     End;
     ProgressLabel.Caption:='Progress: '+IntToStr(FileSize(ResultsFile));
     CloseFile(SourceFile);
     CloseFile(ResultsFile);
end;
end.
