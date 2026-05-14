object Form1: TForm1
  Left = 0
  Top = 0
  Caption = 'Output Generator'
  ClientHeight = 159
  ClientWidth = 264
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
    Width = 141
    Height = 13
    Caption = 'Select output(s) to generate:'
  end
  object Label3: TLabel
    Left = 8
    Top = 144
    Width = 103
    Height = 13
    Caption = 'Made by: peterson94'
  end
  object Label4: TLabel
    Left = 8
    Top = 128
    Width = 105
    Height = 13
    Caption = 'Script is in progress...'
    Transparent = True
    Visible = False
  end
  object Label2: TLabel
    Left = 8
    Top = 58
    Width = 38
    Height = 13
    Caption = 'Variant:'
  end
  object CheckBox1: TCheckBox
    Left = 8
    Top = 24
    Width = 97
    Height = 17
    Caption = 'Assembly'
    TabOrder = 0
  end
  object CheckBox2: TCheckBox
    Left = 8
    Top = 40
    Width = 97
    Height = 17
    Caption = 'Gerbers'
    TabOrder = 1
  end
  object Button1: TButton
    Left = 8
    Top = 104
    Width = 75
    Height = 25
    Caption = 'Start'
    TabOrder = 2
    OnClick = Button1Click
  end
  object Button2: TButton
    Left = 88
    Top = 104
    Width = 75
    Height = 25
    Caption = 'Exit'
    TabOrder = 3
    OnClick = Button2Click
  end
  object ComboBox1: TComboBox
    Left = 8
    Top = 75
    Width = 152
    Height = 21
    Style = csDropDownList
    TabOrder = 4
    TextHint = '[No Variations]'
  end
end
