object RunWindow: TRunWindow
  Left = 0
  Top = 0
  Caption = 'Component Mover Settings'
  ClientHeight = 97
  ClientWidth = 339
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
    Top = 14
    Width = 102
    Height = 13
    Caption = 'Path to the input file:'
  end
  object Label6: TLabel
    Left = 10
    Top = 79
    Width = 103
    Height = 13
    Caption = 'Made by: peterson94'
  end
  object Button: TButton
    Left = 224
    Top = 64
    Width = 104
    Height = 25
    Caption = 'Start'
    TabOrder = 1
    OnClick = ButtonClick
  end
  object Browse: TEdit
    Left = 8
    Top = 35
    Width = 256
    Height = 21
    TabOrder = 0
    Text = '\...\...\'
  end
  object Button1: TButton
    Left = 272
    Top = 33
    Width = 56
    Height = 25
    Caption = 'Find'
    TabOrder = 2
    OnClick = SearchClick
  end
  object OpenDialog1: TOpenDialog
    Title = 'OpenDialog1'
    OnCanClose = OpenDialogAfter
    Left = 296
  end
end
