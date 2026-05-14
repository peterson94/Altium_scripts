object Form1: TForm1
  Left = 0
  Top = 0
  Caption = 'SCH Object Placer'
  ClientHeight = 231
  ClientWidth = 290
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  PixelsPerInch = 96
  TextHeight = 13
  object Label1: TLabel
    Left = 8
    Top = 8
    Width = 126
    Height = 13
    Caption = 'Select object to generate:'
  end
  object Label3: TLabel
    Left = 8
    Top = 216
    Width = 103
    Height = 13
    Caption = 'Made by: peterson94'
  end
  object Label4: TLabel
    Left = 8
    Top = 192
    Width = 105
    Height = 13
    Caption = 'Script is in progress...'
    Transparent = True
    Visible = False
  end
  object Label5: TLabel
    Left = 152
    Top = 8
    Width = 91
    Height = 13
    Caption = 'Filter by port type:'
  end
  object Label6: TLabel
    Left = 10
    Top = 115
    Width = 47
    Height = 13
    Caption = 'Input file:'
  end
  object CheckBox1: TCheckBox
    Left = 8
    Top = 24
    Width = 88
    Height = 17
    Caption = 'Resistor'
    Checked = True
    State = cbChecked
    TabOrder = 0
  end
  object CheckBox2: TCheckBox
    Left = 8
    Top = 40
    Width = 168
    Height = 17
    Caption = 'Capacitor'
    Checked = True
    State = cbChecked
    TabOrder = 1
  end
  object Button1: TButton
    Left = 8
    Top = 168
    Width = 128
    Height = 25
    Caption = 'Execute'
    TabOrder = 2
    OnClick = Button1Click
  end
  object Button2: TButton
    Left = 144
    Top = 168
    Width = 128
    Height = 25
    Caption = 'Exit'
    TabOrder = 3
    OnClick = Button2Click
  end
  object CheckBox3: TCheckBox
    Left = 8
    Top = 56
    Width = 97
    Height = 17
    Caption = 'Wire'
    Checked = True
    State = cbChecked
    TabOrder = 4
  end
  object CheckBox4: TCheckBox
    Left = 8
    Top = 72
    Width = 97
    Height = 17
    Caption = 'Port'
    Checked = True
    State = cbChecked
    TabOrder = 5
  end
  object CheckBox5: TCheckBox
    Left = 8
    Top = 88
    Width = 97
    Height = 17
    Caption = 'Netlabel'
    Checked = True
    State = cbChecked
    TabOrder = 6
  end
  object RadioButton1: TRadioButton
    Left = 153
    Top = 32
    Width = 55
    Height = 17
    Caption = '(none)'
    Checked = True
    TabOrder = 7
    TabStop = True
  end
  object RadioButton2: TRadioButton
    Left = 153
    Top = 48
    Width = 55
    Height = 17
    Caption = 'Power'
    TabOrder = 8
  end
  object RadioButton3: TRadioButton
    Left = 153
    Top = 64
    Width = 55
    Height = 17
    Caption = 'Analog'
    TabOrder = 9
  end
  object RadioButton4: TRadioButton
    Left = 153
    Top = 80
    Width = 55
    Height = 17
    Caption = 'Digital'
    TabOrder = 10
  end
  object CheckBox6: TCheckBox
    Left = 144
    Top = 200
    Width = 64
    Height = 17
    Caption = 'Limiter:10'
    Checked = True
    State = cbChecked
    TabOrder = 11
  end
  object Browse: TEdit
    Left = 8
    Top = 136
    Width = 224
    Height = 21
    TabOrder = 12
    Text = '...\...\'
  end
  object Button3: TButton
    Left = 240
    Top = 133
    Width = 31
    Height = 25
    Caption = '...'
    TabOrder = 13
    OnClick = SearchClick
  end
  object OpenDialog1: TOpenDialog
    Title = 'OpenDialog1'
    OnCanClose = OpendialogAfter
    Left = 240
    Top = 104
  end
end
