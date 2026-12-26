Attribute VB_Name = "Module3"
Sub filteryr07()
Attribute filteryr07.VB_ProcData.VB_Invoke_Func = "f\n14"
'
' filteryr 巨集
'
' 快速鍵: Ctrl+f
'
    Sheets(1).Select
    Rows("1:1").Select
    Selection.AutoFilter
    '''Range("X1").Select
    '''Worksheets(1).Range("X:X").AutoFilter Field:=24, Criteria1:="<>"
    
    
    With Sheets(1)
        Set Rng = .UsedRange
        Rng.AutoFilter Field:=24, Criteria1:="<>"

End With
    
    
    
    
    
    Range("A1:AZ99999").Select
    Selection.Copy
    Sheets("2007").Select
    ActiveSheet.Paste
    '''filter 07=x'''
    
    
    
    Columns("J:W").Select
    Application.CutCopyMode = False
    Selection.Delete Shift:=xlToLeft
    '''delete 2021-2008'''
     

    Range("J1").Select
    ActiveCell.FormulaR1C1 = "當年度車價"
    
    Columns("J:J").Select
    Selection.Insert Shift:=xlToRight, CopyOrigin:=xlFormatFromLeftOrAbove
    Range("J1").Select
    ActiveCell.FormulaR1C1 = "年度"
    Range("J2").Select
    ActiveCell.FormulaR1C1 = "2007"
    Selection.AutoFill Destination:=Range("J2:J" & [J2].CurrentRegion.Rows.Count)
    
    '''revise 當年度車價 年度column'''

End Sub
    

