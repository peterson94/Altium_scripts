var X : double;
var Y : double;
var PATH : string;

Procedure ComponentMover;
Begin
     RunWindow.Show;
End;

procedure TRunWindow.SearchClick(Sender: TObject);
begin
     OpenDialog1.Execute;
end;

procedure TRunWindow.OpenDialogAfter(Sender: TObject; var CanClose: Boolean);
begin
     Browse.Text := OpenDialog1.FileName;
end;

procedure PlaceComponentAtPosition(var LIST_CompName, LIST_CompCoordX, LIST_CompCoordY: TStringList);
    var
        Board : IPCB_Board;
        Component : IPCB_Component;

        X_COORD : double;
        Y_COORD : double;
        i : integer;

        ORIGIN_ABS_X : double;
        ORIGIN_ABS_Y : double;

    begin

         // Retrieve current board
         Board := PCBServer.GetCurrentPCBBoard;
         If Board = Nil Then
         begin
            ShowMessage('No active PCB.');
            Exit;
         end;

         // Get absolute origin coordinates.
         ORIGIN_ABS_X := Board.XOrigin / 393700.787;
         ORIGIN_ABS_Y := Board.YOrigin / 393700.787;

         // Undo buffer handling open
         PCBServer.PreProcess;

         for i := 0 to LIST_CompName.Count - 1 do
         begin

              Component := Board.GetPcbComponentByRefDes(LIST_CompName[i]);

              if Component <> Nil then
              begin
                   X_COORD := StrToFloat(LIST_CompCoordX[i]);
                   X_COORD := (X_COORD + ORIGIN_ABS_X) * 39.3700787;

                   Y_COORD := StrToFloat(LIST_CompCoordY[i]);
                   Y_COORD := (Y_COORD + ORIGIN_ABS_Y) * 39.3700787;

                   PCBServer.SendMessageToRobots(Component.I_ObjectAddress, c_Broadcast, PCBM_BeginModify , c_NoEventData);
                   Component.X := MilsToCoord(X_COORD);
                   Component.Y := MilsToCoord(Y_COORD);
                   PCBServer.SendMessageToRobots(Component.I_ObjectAddress, c_Broadcast, PCBM_EndModify , c_NoEventData);

              end
              else begin
                   ShowMessage('Warning: ' + LIST_CompName[i] + ' component not found on PCB project.' + #13#10 + 'Check line: ' + IntToStr(i+1) + #13#10 + 'Reallocation keeps going.');
              end;

         end;

        // Undo buffer handling close
        PCBServer.PostProcess;
        Board.ViewManager_FullUpdate;
        Client.SendMessage('PCB:Zoom', 'Action=Redraw' , 255, Client.CurrentView);
        ShowMessage('Reallocation finished!');

    end;


function ReadCoordinatesFromFile(const FileName: string; var LIST_RefDes: TStringList; var LIST_Coord_X, LIST_Coord_Y: TStringList): string;
    var
        LIST_FileLines: TStringList;
        i, SeparatorPos: Integer;
        Line, ComponentName, XCoord, YCoord: string;
        check_x, check_y: double;

        ErrorMessage_1: string;
        ErrorMessage_2: string;
        ErrorMessage_3: string;
        SuccessMessage: string;

    begin

        ErrorMessage_1 := 'Error! Invalid file location.';
        ErrorMessage_2 := 'Read error!' + #13#10 +  'Separator not found in expected position.';
        ErrorMessage_3 := 'Read error!' + #13#10 +  'Invalid coordinates.';
        SuccessMessage := 'Input file read was successfull. Reallocation will start.';

        // Create a string list to hold the lines of the text file
        LIST_FileLines := TStringList.Create;

        if not (FileExists(FileName)) then
        begin
             ShowMessage(ErrorMessage_1);

             // Free only the memory used by the file read
             LIST_FileLines.Free;
             Result := 'NOK';
             Exit;
        end;

        // Load the content of the text file into list
        LIST_FileLines.LoadFromFile(FileName);

        // Iterate through each line
        for i := 0 to LIST_FileLines.Count - 1 do
        begin
            // Get the line
            Line := LIST_FileLines[i];

            // Find the position of separator
            SeparatorPos := Pos(';', Line);
            if SeparatorPos > 0 then
            begin
                // Extract component name, X coordinate, and Y coordinate
                ComponentName := Copy(Line, 1, SeparatorPos - 1);
                Delete(Line, 1, SeparatorPos);
                SeparatorPos := Pos(';', Line);
                if SeparatorPos > 0 then
                begin
                    XCoord := Copy(Line, 1, SeparatorPos - 1);
                    YCoord := Copy(Line, SeparatorPos + 1, Length(Line) - SeparatorPos);
                    // Add component data to the list
                    LIST_RefDes.Add(ComponentName);

                    if TryStrToFloat(XCoord, check_x) and TryStrToFloat(YCoord, check_y) then
                    begin
                         LIST_Coord_X.Add(XCoord);
                         LIST_Coord_Y.Add(YCoord);
                    end

                    else begin
                        ShowMessage('Line: ' + IntToStr(i+1) + ' - ' + ErrorMessage_3);
                        LIST_FileLines.Free;
                        Result := 'NOK';
                        Exit;
                    end;
                end

                else begin
                     ShowMessage('Line: ' + IntToStr(i+1) + ' - ' + ErrorMessage_2);

                     // Free only the memory used by the file read
                     LIST_FileLines.Free;
                     Result := 'NOK';
                     Exit;
                end;
            end

            else begin
                 ShowMessage('Line: ' + IntToStr(i+1) + ' - ' + ErrorMessage_2);

                 // Free only the memory used by the file read
                 LIST_FileLines.Free;
                 Result := 'NOK';
                 Exit;
            end;
        end;

        // Free only the memory used by the file read
        LIST_FileLines.Free;
        Result := 'OK';
        ShowMessage(SuccessMessage);

    end;


procedure Main(var PATH : string);
    var
        LIST_RefDes: TStringList;
        LIST_Coord_X: TStringList;
        LIST_Coord_Y: TStringList;
        ReturnVal: string;

    begin
        // Create a string list to store the component data
        LIST_RefDes := TStringList.Create;
        LIST_Coord_X := TStringList.Create;
        LIST_Coord_Y := TStringList.Create;

        // Call the ReadCoordinatesFromFile procedure to read data from the text file
        ReturnVal := ReadCoordinatesFromFile(PATH, LIST_RefDes, LIST_Coord_X, LIST_Coord_Y);

        if ReturnVal = 'OK' then
        PlaceComponentAtPosition(LIST_RefDes, LIST_Coord_X, LIST_Coord_Y);

        // Don't forget to free the memory used by the string list
        LIST_RefDes.Free;
        LIST_Coord_X.Free;
        LIST_Coord_Y.Free;
    end;

procedure TRunWindow.ButtonClick(Sender: TObject);
begin

     PATH := Browse.Text;
     if Copy(PATH, Length(PATH) - 3, 4) = '.txt' then
     begin
          Main(PATH);
     end

     else begin ShowMessage('Error: file format issue - no .txt given.');
     end;

end;




