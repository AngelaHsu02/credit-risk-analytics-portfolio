Attribute VB_Name = "Module1"

Sub cleandata()
Attribute cleandata.VB_ProcData.VB_Invoke_Func = "q\n14"
'
' cleandata 巨集
'
' 快速鍵: Ctrl+q
'
Application.DisplayAlerts = False
    
    
    
    Rows("1:1").Select
    Range(Selection, Selection.End(xlDown)).Select
    Selection.EntireRow.Hidden = False
    Columns("A:A").Select
    Range(Selection, Selection.End(xlToRight)).Select
    Selection.EntireColumn.Hidden = False
    '''cancel hidden'''
    
    
    Rows("1:1").Select
    Selection.Delete Shift:=xlUp
    Columns("L:L").Select
    Selection.Delete Shift:=xlToLeft
    Columns("J:J").Select
    Selection.Delete Shift:=xlToLeft
    Columns("G:G").Select
    Selection.Delete Shift:=xlToLeft
    Columns("F:F").Select
    Selection.Delete Shift:=xlToLeft
    Columns("C:D").Select
    Selection.Delete Shift:=xlToLeft
        
    '''delete column'''
   
    
    Columns("AA:AD").Select
    Selection.Delete Shift:=xlToLeft
    
    
    
    
    Columns("F:F").Select
    Selection.Cut
    Columns("AB:AB").Select
    Selection.Insert Shift:=xlToRight
    Columns("J:J").Select
    Selection.Cut
    Columns("AB:AB").Select
    Selection.Insert Shift:=xlToRight
    '''move two columns to be split'''
   
   
    
    Columns("AA:AA").Select
    Selection.Insert Shift:=xlToRight, CopyOrigin:=xlFormatFromLeftOrAbove
    Selection.Insert Shift:=xlToRight, CopyOrigin:=xlFormatFromLeftOrAbove
    Selection.Insert Shift:=xlToRight, CopyOrigin:=xlFormatFromLeftOrAbove
    Selection.Insert Shift:=xlToRight, CopyOrigin:=xlFormatFromLeftOrAbove
    Columns("Z:Z").Select
    Selection.TextToColumns Destination:=Range("Z1"), DataType:=xlDelimited, _
        TextQualifier:=xlNone, ConsecutiveDelimiter:=True, Tab:=False, Semicolon _
        :=False, Comma:=False, Space:=False, Other:=True, OtherChar:="/", _
        FieldInfo:=Array(Array(1, 1), Array(2, 1), Array(3, 1)), TrailingMinusNumbers:= _
        True
    
   Columns("Z:AD").Select
   Selection.ColumnWidth = 36
    
    
    '''split supervision number'''
    

    Range("A1").Select
    ActiveCell.FormulaR1C1 = "country"
    Range("B1").Select
    ActiveCell.FormulaR1C1 = "brand"
    Range("C1").Select
    ActiveCell.FormulaR1C1 = "model"
    Range("D1").Select
    ActiveCell.FormulaR1C1 = "launchb"
    Range("E1").Select
    ActiveCell.FormulaR1C1 = "launche"
    Range("F1").Select
    ActiveCell.FormulaR1C1 = "cc"
    Range("G1").Select
    ActiveCell.FormulaR1C1 = "gearbox"
    Range("H1").Select
    ActiveCell.FormulaR1C1 = "nmdoor"
    Range("I1").Select
    ActiveCell.FormulaR1C1 = "newp"
    Range("Y1").Select
    ActiveCell.FormulaR1C1 = "instru"
    Range("Z1").Select
    ActiveCell.FormulaR1C1 = "super1"
    Range("AA1").Select
    ActiveCell.FormulaR1C1 = "super2"
    Range("AB1").Select
    ActiveCell.FormulaR1C1 = "super3"
    Range("AC1").Select
    ActiveCell.FormulaR1C1 = "super4"
    Range("AD1").Select
    ActiveCell.FormulaR1C1 = "super5"
    Range("AE1").Select
    ActiveCell.FormulaR1C1 = "spec"
    
   
    
    
    
    Application.DisplayAlerts = True
    
      
    
 End Sub
 
