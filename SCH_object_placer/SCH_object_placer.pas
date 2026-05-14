Procedure SchObjectPlacer;
var
    SchDoc : ISch_Document;
Begin
    SchDoc := SchServer.GetCurrentSchDocument;
    If SchDoc = Nil Then
    Begin
        ShowMessage('No active SCH present.');
        Exit;
    End;
    Form1.Show;
End;

function ReadFromFile(const FileName: string; var LIST_SignalName: TstringList; var LIST_PortType: TstringList; var LIST_PortDir: TstringList; var LIST_ObjectName: TstringList; var filter: string): string;
    var
        FileLines: TstringList;
        i, SeparatorPos: integer;
        Line, SignalName, PortType, PortDir, ObjectName : string;

        ErrorMessage_1: string;
        ErrorMessage_2: string;
        SuccessMessage: string;

    begin

        ErrorMessage_1 := 'Error: File not found!';
        ErrorMessage_2 := 'Error in file structure!';
        SuccessMessage := 'Input file read was successfull.';
        Result := 'OK';
        
        // Create a string list to hold the lines of the text file
        FileLines := TstringList.Create;

        if not (FileExists(FileName)) then
        begin
             ShowMessage(ErrorMessage_1);

             // Free only the memory used by the file read
             FileLines.Free;
             Result := 'NOK';
             exit;
        end;

        // Load the content of the text file into the string list
        FileLines.LoadFromFile(FileName);

        // Iterate through each line of the text file
        for i := 0 to FileLines.Count - 1 do
        begin
            // Get the line
            Line := FileLines[i];

            // Find the position of the semicolon separator
            SeparatorPos := Pos(';', Line);
            if SeparatorPos > 0 then
            begin
                // Extract component name, X coordinate, and Y coordinate
                SignalName := Copy(Line, 1, SeparatorPos - 1);
                Delete(Line, 1, SeparatorPos);
                SeparatorPos := Pos(';', Line);
                if SeparatorPos > 0 then
                begin
                     PortType := Copy(Line, 1, SeparatorPos - 1);
                     Delete(Line, 1, SeparatorPos);
                     SeparatorPos := Pos(';', Line);
                     if SeparatorPos > 0 then
                     begin
                          PortDir := Copy(Line, 1, SeparatorPos - 1);
                          ObjectName := Copy(Line, SeparatorPos + 1, Length(Line) - SeparatorPos);

                          if filter <> '(none)' then
                          begin
                               if PortType = filter then
                               begin
                                    LIST_SignalName.Add(SignalName);
                                    LIST_PortType.Add(PortType);
                                    LIST_PortDir.Add(PortDir);
                                    LIST_ObjectName.Add(ObjectName);
                               end;
                          end
                          else begin
                              LIST_SignalName.Add(SignalName);
                              LIST_PortType.Add(PortType);
                              LIST_PortDir.Add(PortDir);
                              LIST_ObjectName.Add(ObjectName);
                          end;
                     end
                     else begin
                        Result := 'NOK';
                        ShowMessage(ErrorMessage_2);
                        Break;
                     end;
                end
                else begin
                    Result := 'NOK';
                    ShowMessage(ErrorMessage_2);
                    Break;
                end;

            end
            else begin
                Result := 'NOK';
                ShowMessage(ErrorMessage_2);
                Break;
            end;
        end;
        // Free only the memory used by the file read
        FileLines.Free;
    end;
{..............................................................................}
{..............................................................................}
{..............................................................................}

function GetProjectByName(TargetName : string) : IProject;
    var
        WS    : IWorkSpace;
        i     : integer;
        Proj  : IProject;
        FName : string;
    begin
        Result := nil;
        WS := GetWorkspace;
        if WS = nil then exit;

        // Iterate through all open projects in the Altium Projects Panel
        for i := 0 to WS.DM_ProjectCount - 1 do
        begin
            Proj := WS.DM_Projects(i);

            // DM_ProjectFileName returns the filename (e.g., 'MyProject.PrjPcb')
            // We use ExtractFileName to ensure we are comparing just the name, not the path
            FName := ExtractFileName(Proj.DM_ProjectFileName);

            // Perform a case-insensitive comparison
            if SameText(FName, TargetName) then
            begin
                Result := Proj;
                exit; // Found it, exit the loop
            end;
        end;
    end;
{..............................................................................}

function SortVertices(WireVertices : string) : integer;
    var
       NewValue : string;
    begin
         //X1=4540|Y1=4540|X2=4540|Y2=3450|X2=3540|Y2=4560|....
         if Pos('|', WireVertices) > 0 then
         begin
              NewValue := Copy(WireVertices, Pos('=', WireVertices) + 1, pos('|', WireVertices) - pos('=', WireVertices) - 1);
              Result := NewValue;
         end;
    end;
{..............................................................................}

function VerticesTrim(WireVertices : string) : string;
    var
       NewValue : string;
    begin
         if Pos('|', WireVertices) > 0 then
         begin
              Delete(WireVertices, 1, pos('|', WireVertices));
              Result := WireVertices;
         end;
    end;
{..............................................................................}
{..............................................................................}
{..............................................................................}

function PlaceSchComponent(RefDes, LibID, X, Y, PATH : string) : string;
    var
        SchDoc : ISch_Document;
        Iterator : ISch_Iterator;
        Component : ISch_Component;
    begin
        Result := 1;
        SchDoc := SchServer.GetCurrentSchDocument;
        
        if not (FileExists(PATH+'Miscellaneous Devices.IntLib')) then
        begin
             ShowMessage('Error for '+ LibID +' - missing library.');
             exit;
        end;
        
        IntegratedLibraryManager.PlaceLibraryComponent(
        LibID,
        PATH+'Miscellaneous Devices.IntLib',
        'Designator='+RefDes+'|Location.X='+X+'|Location.Y='+Y+'');

        //// IN CASE OF NEED ONLY
        //Iterator := SchDoc.SchIterator_Create;
        //Iterator.AddFilter_ObjectSet(MkSet(eSchComponent));
        //Component := Iterator.FirstSchObject;
        //while Component <> nil do
        //begin
        //    if Component.Selection then Break;
        //    Component := Iterator.NextSchObject;
        //end;
        //SchServer.RobotManager.SendMessage(SchDoc.I_ObjectAddress, c_BroadCast, SCHM_PrimitiveRegistration, Component.I_ObjectAddress);
        //SchDoc.SchIterator_Destroy(Iterator);
        //SchServer.GetCurrentSchDocument.GraphicallyInvalidate;
        ////
        
        Result := 0;

    end;
{..............................................................................}

function PlaceASchWire(NumberOfVertices : integer; Vertices : string; LineWidth : Tsize) : string;
var
    FSchDoc     : ISch_Document;
    ScriptParametres : string;
    SchWire          : ISch_Wire;
    I                : integer;
    X                : integer;
    Y                : integer;
    WireVertices     : string;
begin
    Result := 1;
    FSchDoc := SchServer.GetCurrentSchDocument;
    // Prepare the Sch software agents for changes.
    //SchServer.ProcessControl.PreProcess(FSchDoc, '');
    
    SchWire := SchServer.SchObjectFactory(eWire,eCreate_GlobalCopy);
    if SchWire = Nil then exit;
    
    // Number of vertices. Always 2 for a single wire
    WireVertices := Vertices;

    X := SortVertices(WireVertices);
    WireVertices := VerticesTrim(WireVertices);

    Y := SortVertices(WireVertices);
    WireVertices := VerticesTrim(WireVertices);

    // Set the line width based on TSize type
    SchWire.SetState_LineWidth := LineWidth;

    // Starting point for the vertex
    Schwire.Location := Point(X,Y);
    Schwire.InsertVertex := 1;
    SchWire.SetState_Vertex(1, Point(X,Y));

    for I := 2 to NumberOfVertices Do
    begin
         Schwire.InsertVertex := I;
         X                    := SortVertices(WireVertices);

         WireVertices         := VerticesTrim(WireVertices);

         Y                    := SortVertices(WireVertices);
         WireVertices         := VerticesTrim(WireVertices);

         SchWire.SetState_Vertex(I, Point(X,Y));
    end;
    FSchDoc.RegisterSchObjectInContainer(SchWire);
    
    //// IN CASE OF NEED ONLY
    //SchServer.RobotManager.SendMessage(FSchDoc.I_ObjectAddress, c_BroadCast, SCHM_PrimitiveRegistration, SchWire.I_ObjectAddress);
    //SchServer.ProcessControl.PostProcess(FSchDoc, '');
    //FSchDoc.GraphicallyInvalidate;
    ////
    Result := 0;
end;
{..............................................................................}

function PlaceAPort(SignalName, PortType, PortDir: string; X,Y: integer): string;
    var
        SchPort     : ISch_Port;
        FSchDoc     : ISch_Document;
        CurView     : IServerDocumentView;
        FontID      : integer;
        StepCheck   : integer;
    begin
        Result := 1;
        
        // Obtain the Schematid sheet interfac.e
        FSchDoc := SchServer.GetCurrentSchDocument;

        // Prepare the Sch software agents for changes.
        //SchServer.ProcessControl.PreProcess(FSchDoc, '');
        
        // Create a new port object
        SchPort := SchServer.SchObjectFactory(ePort,eCreate_GlobalCopy);
        if SchPort = Nil then exit;
        
        // Set up parameters for the port object.
        // the port is placed at 500,500 mils respectively.
        SchPort.Location  := Point(X,Y);
        SchPort.Style     := ePortRight;
        SchPort.IOType    := ePortOutput;

        StepCheck := 0;
        
        if PortDir = 'In' then
        begin
             SchPort.IOType := 2;
             SchPort.Alignment := eRightAlign;
             StepCheck := StepCheck + 1;
        end;

        if PortDir = 'Out' then
        begin
             SchPort.Alignment := eLeftAlign;
             SchPort.IOType := 1;
             StepCheck := StepCheck + 1;
        end;

        if PortDir = 'Bid' then
        begin
             SchPort.Alignment := 0;
             SchPort.IOType := 3;
             StepCheck := StepCheck + 1;
        end;

        SchPort.Width     := MilsToCoord(1500);

        if PortType = 'Power' then
        begin
             //SchPort.BorderColor := $800000;
             SchPort.AreaColor := $9999EA; //#EA9999
             SchPort.TextColor := $000080;
             SchPort.Name      := SignalName;
             StepCheck := StepCheck + 1;
        end;

        if PortType = 'Analog' then
        begin
             //SchPort.BorderColor := $800000;
             SchPort.AreaColor := $9CCBF9; //#F9CB9C
             SchPort.TextColor := $000080;
             SchPort.Name      := SignalName;
             StepCheck := StepCheck + 1;
        end;

        if PortType = 'Digital' then
        begin
             //SchPort.BorderColor := $800000;
             SchPort.AreaColor := $80FFEF; //#FFFF80
             SchPort.TextColor := $000080;
             SchPort.Name      := SignalName;
             StepCheck := StepCheck + 1;
        end;
        
        If StepCheck <> 2 then ShowMessage('Error: Port placement issue.');
        If StepCheck = 2 then Result := 0;
        
        // Add a port object onto the existing schematic document
        FSchDoc.RegisterSchObjectInContainer(SchPort);

        ////IN CASE OF NEED ONLY
        //SchServer.RobotManager.SendMessage(FSchDoc.I_ObjectAddress, c_BroadCast, SCHM_PrimitiveRegistration, SchPort.I_ObjectAddress);
        //SchServer.ProcessControl.PostProcess(FSchDoc, '');
        //FSchDoc.GraphicallyInvalidate;
        ////

    end;
{..............................................................................}

function PlaceASchNetLabel(SignalName: string; X,Y: integer): string;
    var
        SchNetlabel : ISch_Netlabel;
        FSchDoc     : ISch_Document;
        CurView     : IServerDocumentView;
    begin
        Result := 1;
        FSchDoc := SchServer.GetCurrentSchDocument;
        
        // Prepare the Sch software agents for changes.
        //SchServer.ProcessControl.PreProcess(FSchDoc, '');
        
        SchNetlabel := SchServer.SchObjectFactory(eNetlabel,eCreate_GlobalCopy);
        if SchNetlabel = Nil then exit;

        SchNetlabel.Location    := Point(X, Y);
        //SchNetlabel.Orientation := eRotate90;
        SchNetlabel.Text        := SignalName;
        FSchDoc.RegisterSchObjectInContainer(SchNetlabel);
        
        ////IN CASE OF NEED ONLY
        //SchServer.RobotManager.SendMessage(FSchDoc.I_ObjectAddress, c_BroadCast, SCHM_PrimitiveRegistration, SchNetlabel.I_ObjectAddress);
        // Clean up the Sch software agents.
        //SchServer.ProcessControl.PostProcess(FSchDoc, '');
        //FSchDoc.GraphicallyInvalidate;
        ////
        Result := 0;
    end;
{..............................................................................}

{..............................................................................}

Function Main(var a,b,c,d,e,limit : int, var filter : string, var PATH : string): int;
var
    Workspace: IWorkspace;
    Project: IProject;

    i : integer;
    for_max : integer;
    StepSize : integer;
    BaseX    : integer;
    BaseY    : integer;
    X1,Y1,X2,Y2     : integer;

    LIST_SignalName: TstringList;
    LIST_PortType: TstringList;
    LIST_PortDir: TstringList;
    LIST_ObjectName: TstringList;

    PrjFileName : string;
    PrjPath : string;
    PrjPathFull : string;
    Temp : string;
    ReturnVal: string;

    InputTXT : string;

begin

    Result := 0;
    // First of all, we need to get the absolute path of the script project
    // We use it to reach source files placed in the script project folder
    Workspace := GetWorkspace;
    Project := GetProjectByName('SCH_object_placer.PrjScr');

    PrjFileName := Project.DM_ProjectFileName;
    PrjPathFull :=  Project.DM_ProjectFullPath;
    Temp := Pos( PrjFileName ,PrjPathFull) ;
    PrjPath := Copy(PrjPathFull,1,Temp-1);
    ///

    StepSize := MilsToCoord(300);
    BaseX    := MilsToCoord(2000); // x = 1000mil y=10000mil
    BaseY    := MilsToCoord(5000);
    InputTXT    := PATH;

    if SchServer = Nil then exit;
    if SchServer.GetCurrentSchDocument = Nil then exit;

    if IntegratedLibraryManager = Nil then exit;

    // Integrated Library object model is used to place a
    // component from the library onto the scehamtic sheet.
    LIST_SignalName := TstringList.Create;
    LIST_PortType := TstringList.Create;
    LIST_PortDir := TstringList.Create;
    LIST_ObjectName := TstringList.Create;

    ReturnVal := ReadFromFile(InputTXT, LIST_SignalName, LIST_PortType, LIST_PortDir, LIST_ObjectName, filter);
    if ReturnVal = 'OK' then
    begin
        Result := Result + 1;
        for_max := LIST_SignalName.Count - 1;

        if limit = 1 then
        begin
            if LIST_SignalName.Count > 10 then
            begin
                for_max := 9;
                ShowMessage('Warning: only limited number of inputs will be processed.');
            end;
        end;

        // Undo buffer start
        SchServer.ProcessControl.PreProcess(SchServer.GetCurrentSchDocument, '');
        
        for i := 0 to for_max do
        begin
            X1 := BaseX;
            Y1 := BaseY - i * StepSize;
            X2 := BaseX + MilsToCoord(1400);
            Y2 := Y1;

            if (a = 1) then
            Result := Result + PlaceSchComponent('R'+LIST_ObjectName[i], 'Res3', IntToStr(X1), IntToStr(Y1), PrjPath);
            
            if (b = 1) then
            Result := Result + PlaceSchComponent('C'+LIST_ObjectName[i], 'Cap Pol3', IntToStr(X1-MilsToCoord(1000)), IntToStr(Y1), PrjPath);
            
            if (c = 1) then
            Result := Result + PlaceASchWire(2, 'X1='+IntToStr(X1+MilsToCoord(400))+'|Y1='+IntToStr(Y1-MilsToCoord(100))+'|X2='+IntToStr(X2)+'|Y2='+IntToStr(Y2-MilsToCoord(100))+'|', eSmall);
            
            if (d = 1) then
            Result := Result + PlaceAPort(LIST_SignalName[i], LIST_PortType[i], LIST_PortDir[i], X2, Y2-MilsToCoord(100));

            //Y2 := Y2 + MilsToCoord(100);
            if (e = 1) then
            Result := Result + PlaceASchNetLabel(LIST_SignalName[i], (X2 + MilsToCoord(1800)), (BaseY - i * MilsToCoord(100)));
            
            if Result > 1 then Break;
        end;
        
        // Undo buffer start
        SchServer.ProcessControl.PostProcess(SchServer.GetCurrentSchDocument, '');
        
        // Refresh screen
        SchServer.GetCurrentSchDocument.GraphicallyInvalidate;
        
    end;
    LIST_SignalName.Free;
    LIST_PortType.Free;
    LIST_PortDir.Free;
    LIST_ObjectName.Free;
end;
{..............................................................................}

Procedure TForm1.Button2Click(Sender: TObject);
Begin
     Close;
End;

procedure TForm1.SearchClick(Sender: TObject);
begin
     OpenDialog1.Execute;
end;

procedure TForm1.OpenDialogAfter(Sender: TObject; var CanClose: Boolean);
begin
     Browse.Text := OpenDialog1.FileName;
end;

Procedure TForm1.Button1Click(Sender: TObject);
Var
   state : int;
   a, b, c, d, e : int;
   retval : int;
   filter : string;
   limit : int;
   PATH : string;

Begin
      state := 0;
      a := 0;
      b := 0;
      c := 0;
      d := 0;
      e := 0;

      limit := 0;
      
      if RadioButton1.Checked then filter := RadioButton1.Caption;
      if RadioButton2.Checked then filter := RadioButton2.Caption;
      if RadioButton3.Checked then filter := RadioButton3.Caption;
      if RadioButton4.Checked then filter := RadioButton4.Caption;

      if CheckBox1.Checked then a := 1;
      if CheckBox2.Checked then b := 1;
      if CheckBox3.Checked then c := 1;
      if CheckBox4.Checked then d := 1;
      if CheckBox5.Checked then e := 1;
      if CheckBox6.Checked then limit := 1;

      state := a + b + c + d + e;

      if state <> 0 then
      begin
           label4.Visible := True;
           PATH := Browse.Text;
           if Copy(PATH, Length(PATH) - 3, 4) = '.txt' then
           begin
                retval := Main(a,b,c,d,e,limit,filter,PATH);
                if retval = 0 then ShowMessage('Input file read aborted!');
                if retval = 1 then ShowMessage('Placement done!');
                if retval > 1  then ShowMessage('Placement aborted!');
           end
           else begin
                ShowMessage('Error: file format or file location issue.');
           end;
           label4.Visible := False;
      end;
      //Close;
End;
{..............................................................................}



