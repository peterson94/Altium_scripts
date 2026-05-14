{...............GLOBAL VARIABLES.....GLOBAL VARIABLES.....GLOBAL VARIABLES.....GLOBAL VARIABLES...........................}
Var
	Workspace: IWorkspace;
	Project: IProject;
	OutputJob: IWSM_OutputJobDocument;
	Variant    : IProjectVariant;
	Document : IDocument;

	Zip            : TXceedZip;
	
	LIST_GeneratedFiles : TStringList;
	LIST_Extensions     : TStringList;
	LIST_SearchResult: TStringList;
	LIST_variant : TStringList;

	ZipFileName: String;

	PATH: String;
	OutputJobPath: String;
	PrjPath : String;
	PrjFileName: String;
	SearchPath: String;

	PrjName: String;
	Category : String;
	DateFormatted: String;
	TimeFormatted : String;
	NewFolder : String;

	Year: Word;
	Month: Word;
	Day: Word;

	HH : Word;
	MM : Word;
	SS : Word;
	ms : Word;
{.........................................................................................................................}
Function GetOutputJobProject(A:int) : int;
Var
	temporary: String;
	i: int;

Begin
	Workspace := GetWorkspace;

	Project := Workspace.DM_GetCurrentProject;
	for i := 0 to Project.DM_ProjectVariantCount - 1 do
	begin
		Variant := Project.DM_ProjectVariants(i);
		ComboBox1.Items.Add(Variant.DM_Description);
	end;

	PrjPath :=  Project.DM_ProjectFullPath;
	PrjFileName := Project.DM_ProjectFileName;
	temporary := Pos( PrjFileName ,PrjPath) ;
	PATH := Copy(PrjPath,1,temporary-1);

	LIST_SearchResult := TStringList.Create;
	FindFiLes(PATH, '*.OutJob', faAnyFile, False, LIST_SearchResult);

	if LIST_SearchResult.Text = '' then
	begin
		Result := 1;
		exit;
	end;

	OutputJobPath := LIST_SearchResult.Strings[0];
	LIST_SearchResult.Free;

	OutputJob := Workspace.DM_GetOutputJobDocumentByPath(OutputJobPath);

	if OutputJob = nil then
	begin
		Result := 1;
		exit;
	end;

	Result := 1;
	Document := Workspace.DM_FocusedDocument;
	if Document.DM_DocumentKind = 'OUTPUTJOB' then Result := 0;
End;

Procedure OutputGenerator;
Var
    retval: int;
	
Begin
    retval := GetOutputJobProject(1);
    
    if retval = 0 then
    begin
		Form1.Show;
    end
    else begin
        ShowMessage('No active output job file available');
    end;
End;

Function FetchGeneratedFiles(AnOutputPath : TString; AnAttr : Integer; ASL : TStringList, variant: String, ext: String);
Begin
    // There are subfolders in an Generated Output folder
    FindFiles(AnOutputPath+'\','*_'+variant+'_*'+ext ,AnAttr,True,ASL);
End;

Procedure RunGenerator(Category, variantName);
Var
	variant : String;
	i : int;

Begin
	for i := 0 to Project.DM_ProjectVariantCount - 1 do
	begin
		if Project.DM_ProjectVariants(i).DM_Description = variantName then
			begin
				Project.DM_SetCurrentProjectVariant(Project.DM_ProjectVariants(i));
				Break;
			end;
	end;

	PrjName := Copy(Project.DM_ProjectFileName,1,Pos('.PrjPcb',Project.DM_ProjectFileName)-1);

    if Category = 'Assembler' then
    begin
		ZipFileName     := PATH + NewFolder+'\' + PrjName + '_' + Category + '_' + DateFormatted + '.zip' ;

		Zip := TXCeedZip.Create(ZipFileName);
		Zip.UseTempFile := False;
		Zip.PreservePaths := False;

		LIST_GeneratedFiles := TStringList.Create;
		ResetParameters;
		AddStringParameter('OutputMedium',   'Schematic - Physical');
		AddStringParameter ('Action'               ,'PublishToPDF');
		AddStringParameter ('ObjectKind'           ,'OutputBatch');
		AddStringParameter ('DisableDialog'        ,'True');
		AddStringParameter ('OpenOutput'           ,'False');
		AddStringParameter ('OutputFilePath' ,PATH + NewFolder);
		RunProcess('WorkspaceManager:Print');

		ResetParameters;
		AddStringParameter('OutputMedium',   'AssemblyDrawing');
		AddStringParameter ('Action'               ,'PublishToPDF');
		AddStringParameter ('ObjectKind'           ,'OutputBatch');
		AddStringParameter ('DisableDialog'        ,'True');
		AddStringParameter ('OpenOutput'           ,'False');
		AddStringParameter ('OutputFilePath' ,PATH + NewFolder);
		RunProcess('WorkspaceManager:Print');

		ResetParameters;
		AddStringParameter('OutputMedium',   'BOM');
		AddStringParameter ('Action'               ,'Run');
		AddStringParameter ('ObjectKind'           ,'OutputBatch');
		AddStringParameter ('DisableDialog'        ,'True');
		AddStringParameter ('OpenOutput'           ,'False');
		AddStringParameter ('OutputFilePath' ,PATH + NewFolder);
		RunProcess('WorkspaceManager:GenerateReport');

		ResetParameters;
		AddStringParameter('OutputMedium',   'PnP');
		AddStringParameter ('Action'               ,'Run');
		AddStringParameter ('ObjectKind'           ,'OutputBatch');
		AddStringParameter ('DisableDialog'        ,'True');
		AddStringParameter ('OpenOutput'           ,'False');
		AddStringParameter ('OutputFilePath' ,PATH + NewFolder);
		RunProcess('WorkspaceManager:GenerateReport');

		SearchPath := PATH + NewFolder;
		FetchGeneratedFiles(SearchPath, faAnyFile, LIST_GeneratedFiles, variantName, '.*');

		if LIST_GeneratedFiles.Count > 0 then
		begin
			for I := 0 to LIST_GeneratedFiles.Count - 1 do
			begin
				Zip.AddFilesToProcess(LIST_GeneratedFiles.Strings[I]);
			end;
		end
		else begin
			ShowMessage('Warning! ZIP file will be empty. Check your output file names to be correct!');
		end;
	end;

	if Category = 'Gerber' then
	begin
		ZipFileName     := PATH + NewFolder+'\' + PrjName + '_' + Category + '_' + DateFormatted + '.zip' ;

		Zip := TXCeedZip.Create(ZipFileName);
		Zip.UseTempFile := False;
		Zip.PreservePaths := False;

		LIST_GeneratedFiles := TStringList.Create;

		ResetParameters;
		AddStringParameter('OutputMedium',   'Gerber');
		AddStringParameter ('Action'               ,'Run');
		AddStringParameter ('ObjectKind'           ,'OutputBatch');
		AddStringParameter ('DisableDialog'        ,'True');
		AddStringParameter ('OutputFilePath' ,PATH + NewFolder);
		RunProcess('WorkspaceManager:GenerateReport');

		SearchPath := PATH + NewFolder + '\Gerber';
		FetchGeneratedFiles(SearchPath, faAnyFile, LIST_GeneratedFiles, variantName, '.*');

		if LIST_GeneratedFiles.Count > 0 then
		begin
			for I := 0 to LIST_GeneratedFiles.Count - 1 do
			begin
				Zip.AddFilesToProcess(LIST_GeneratedFiles.Strings[I]);
			end;
		end
		else begin
			ShowMessage('Warning! ZIP file will be empty. Check your output file names to be correct!');
		end;
		
	end;

	LIST_GeneratedFiles.Free;
	Zip.Zip;
	Zip.Free;

End;

Function Main(var status : int): int;
Var
   variant_local : string;
   
Begin
    if status = 0 then
    Exit;

    DecodeDate(Date, Year, Month, Day);

    // To convert date format to fixed length of characters
    Year := IntToStr(Year);

    if (Month < 10) then
    begin
         Month := '0' + IntToStr(Month);
    end
    else begin
         Month := IntToStr(Month);
    end;

    if (Day < 10) then
    begin
         Day := '0' + IntToStr(Day);
    end
    else begin
         Day := IntToStr(Day);
    end;
    ////////////////////////////////////////////////
    DateFormatted := Year + '-' + Month + '-' + Day;

    DecodeTime(Time,HH,MM,SS,ms);
    TimeFormatted :=  IntToStr(HH) + '_' + IntToStr(MM) + '_' + IntToStr(SS);

    NewFolder := 'Script_Generated_Files' + '_' + DateFormatted + '_' + TimeFormatted;
    variant_local := ComboBox1.Text;
    OutputJob.VariantName := variant_local;
    
    if status = 1 then
    RunGenerator('Assembler', variant_local);

    if status = 2 then
    RunGenerator('Gerber', variant_local);

    if status = 3 then
    begin
         RunGenerator('Assembler', variant_local);
         RunGenerator('Gerber', variant_local);
    end;

       ShowMessage('Generated outputs are ready. Script ends running.');
       Result := 1;
End;

Procedure TForm1.Button2Click(Sender: TObject);
Begin
     Close;
End;

Procedure TForm1.Button1Click(Sender: TObject);
Var
   state : int;
   x : int;
   y : int;
   retval : int;

Begin
      state := 0;
      x := 0;
      y := 0;

      label4.Visible := True;
      if CheckBox1.Checked then
      x := 1;

      if CheckBox2.Checked then
      y := 2;
    
      state := x + y;

      if state <> 0 then
      begin
            if ComboBox1.Text = '' then
            begin
            ShowMessage('No variant selected.');
            end
            else begin
               
               retval := Main(state);
               
               if retval = 1 then
                  Close;
            end;
      end;
      label4.Visible := False;
End;

