Attribute VB_Name = "Module4"
Sub filteryr07to21()
'
' filteryr07to21() 巨集
'
' 快速鍵: Ctrl+e
'
'
    Sheets(1).Select
    Rows("1:1").Select
    Selection.AutoFilter
    
    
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
    ActiveCell.FormulaR1C1 = "yearp"
    
    Columns("J:J").Select
    Selection.Insert Shift:=xlToRight, CopyOrigin:=xlFormatFromLeftOrAbove
    Range("J1").Select
    ActiveCell.FormulaR1C1 = "year"
    Range("J2").Select
    ActiveCell.FormulaR1C1 = "2007"
    Selection.AutoFill Destination:=Range("J2:J" & [J2].CurrentRegion.Rows.Count)
    
    '''revise 當年度車價 年度column'''
    
    Sheets(1).Select
    Rng.AutoFilter
    
    '''end filter 2007
     
    
    Sheets(1).Select
    Rows("1:1").Select
    Selection.AutoFilter

    
    
    With Sheets(1)
        Set Rng = .UsedRange
        Rng.AutoFilter Field:=23, Criteria1:="<>"

    End With
    
    
    Range("A1:AZ99999").Select
    Selection.Copy
    Sheets("2008").Select
    ActiveSheet.Paste
    '''filter 08=W'''
    
    Columns("X:X").Select
    Application.CutCopyMode = False
    Selection.Delete Shift:=xlToLeft
    Columns("J:V").Select
    Application.CutCopyMode = False
    Selection.Delete Shift:=xlToLeft
    
    '''delete 2021-2009.2007'''
     

    Range("J1").Select
    ActiveCell.FormulaR1C1 = "yearp"
    Columns("J:J").Select
    Selection.Insert Shift:=xlToRight, CopyOrigin:=xlFormatFromLeftOrAbove
    Range("J1").Select
    ActiveCell.FormulaR1C1 = "year"
        
    Range("J2").Select
    ActiveCell.FormulaR1C1 = "2008"
    Selection.AutoFill Destination:=Range("J2:J" & [J2].CurrentRegion.Rows.Count)
    '''revise 當年度車價 年度column
    
    Sheets(1).Select
    Rng.AutoFilter
    
    '''end filter 2008
      
    
    
    Sheets(1).Select
    Rows("1:1").Select
    Selection.AutoFilter
   
    
    With Sheets(1)
        Set Rng = .UsedRange
        Rng.AutoFilter Field:=22, Criteria1:="<>"

    End With
    
    
    
    
    
    Range("A1:AZ99999").Select
    Selection.Copy
    Sheets("2009").Select
    ActiveSheet.Paste
   
    
'''paste2009'''

    Columns("W:X").Select
    Application.CutCopyMode = False
    Selection.Delete Shift:=xlToLeft
    Columns("J:U").Select
    Application.CutCopyMode = False
    Selection.Delete Shift:=xlToLeft
    
     

    Range("J1").Select
    ActiveCell.FormulaR1C1 = "yearp"
    
    Columns("J:J").Select
    Selection.Insert Shift:=xlToRight, CopyOrigin:=xlFormatFromLeftOrAbove
    Range("J1").Select
    ActiveCell.FormulaR1C1 = "year"
    Range("J2").Select
    ActiveCell.FormulaR1C1 = "2009"
    Selection.AutoFill Destination:=Range("J2:J" & [J2].CurrentRegion.Rows.Count)
    
    '''revise 當年度車價 年度column'''


    Sheets(1).Select
    Rng.AutoFilter
'''end filter 2009


    Sheets(1).Select
    Rows("1:1").Select
    Selection.AutoFilter
   
    
    With Sheets(1)
        Set Rng = .UsedRange
        Rng.AutoFilter Field:=21, Criteria1:="<>"

End With
    
    
    
    
    
    Range("A1:AZ99999").Select
    Selection.Copy
    Sheets("2010").Select
    ActiveSheet.Paste
   

    Columns("V:X").Select
    Application.CutCopyMode = False
    Selection.Delete Shift:=xlToLeft
    Columns("J:T").Select
    Application.CutCopyMode = False
    Selection.Delete Shift:=xlToLeft
    
     

    Range("J1").Select
    ActiveCell.FormulaR1C1 = "yearp"
    
    Columns("J:J").Select
    Selection.Insert Shift:=xlToRight, CopyOrigin:=xlFormatFromLeftOrAbove
    Range("J1").Select
    ActiveCell.FormulaR1C1 = "year"
    Range("J2").Select
    ActiveCell.FormulaR1C1 = "2010"
    Selection.AutoFill Destination:=Range("J2:J" & [J2].CurrentRegion.Rows.Count)
    
    '''revise 當年度車價 年度column'''


    Sheets(1).Select
    Rng.AutoFilter
'''End filter 2010

    Sheets(1).Select
    Rows("1:1").Select
    Selection.AutoFilter
   
    
    With Sheets(1)
        Set Rng = .UsedRange
        Rng.AutoFilter Field:=20, Criteria1:="<>"

End With
    
    
    
    
    
    Range("A1:AZ99999").Select
    Selection.Copy
    Sheets("2011").Select
    ActiveSheet.Paste
   

    Columns("U:X").Select
    Application.CutCopyMode = False
    Selection.Delete Shift:=xlToLeft
    Columns("J:S").Select
    Application.CutCopyMode = False
    Selection.Delete Shift:=xlToLeft
    
     

    Range("J1").Select
    ActiveCell.FormulaR1C1 = "yearp"
    
    Columns("J:J").Select
    Selection.Insert Shift:=xlToRight, CopyOrigin:=xlFormatFromLeftOrAbove
    Range("J1").Select
    ActiveCell.FormulaR1C1 = "year"
    Range("J2").Select
    ActiveCell.FormulaR1C1 = "2011"
    Selection.AutoFill Destination:=Range("J2:J" & [J2].CurrentRegion.Rows.Count)
    
    '''revise 當年度車價 年度column'''


    Sheets(1).Select
    Rng.AutoFilter
'''End filter 2011

    Sheets(1).Select
    Rows("1:1").Select
    Selection.AutoFilter
   
    
    With Sheets(1)
        Set Rng = .UsedRange
        Rng.AutoFilter Field:=19, Criteria1:="<>"

End With
    
    
    
    
    
    Range("A1:AZ99999").Select
    Selection.Copy
    Sheets("2012").Select
    ActiveSheet.Paste
   

    Columns("T:X").Select
    Application.CutCopyMode = False
    Selection.Delete Shift:=xlToLeft
    Columns("J:R").Select
    Application.CutCopyMode = False
    Selection.Delete Shift:=xlToLeft
    
     

    Range("J1").Select
    ActiveCell.FormulaR1C1 = "yearp"
    
    Columns("J:J").Select
    Selection.Insert Shift:=xlToRight, CopyOrigin:=xlFormatFromLeftOrAbove
    Range("J1").Select
    ActiveCell.FormulaR1C1 = "year"
    Range("J2").Select
    ActiveCell.FormulaR1C1 = "2012"
    Selection.AutoFill Destination:=Range("J2:J" & [J2].CurrentRegion.Rows.Count)
    
    '''revise 當年度車價 年度column'''


    Sheets(1).Select
    Rng.AutoFilter
   '''end filter 2012'''


    Sheets(1).Select
    Rows("1:1").Select
    Selection.AutoFilter
   
    
    With Sheets(1)
        Set Rng = .UsedRange
        Rng.AutoFilter Field:=18, Criteria1:="<>"

End With
    
    
    
    
    
    Range("A1:AZ99999").Select
    Selection.Copy
    Sheets("2013").Select
    ActiveSheet.Paste
   

    Columns("S:X").Select
    Application.CutCopyMode = False
    Selection.Delete Shift:=xlToLeft
    Columns("J:Q").Select
    Application.CutCopyMode = False
    Selection.Delete Shift:=xlToLeft
    
     

    Range("J1").Select
    ActiveCell.FormulaR1C1 = "yearp"
    
    Columns("J:J").Select
    Selection.Insert Shift:=xlToRight, CopyOrigin:=xlFormatFromLeftOrAbove
    Range("J1").Select
    ActiveCell.FormulaR1C1 = "year"
    Range("J2").Select
    ActiveCell.FormulaR1C1 = "2013"
    Selection.AutoFill Destination:=Range("J2:J" & [J2].CurrentRegion.Rows.Count)
    
    '''revise 當年度車價 年度column'''


    Sheets(1).Select
    Rng.AutoFilter
   '''end filter 2013'''
    
    Sheets(1).Select
    Rows("1:1").Select
    Selection.AutoFilter
   
    
    With Sheets(1)
        Set Rng = .UsedRange
        Rng.AutoFilter Field:=17, Criteria1:="<>"

End With
    
    
    
    
    
    Range("A1:AZ99999").Select
    Selection.Copy
    Sheets("2014").Select
    ActiveSheet.Paste
   

    Columns("R:X").Select
    Application.CutCopyMode = False
    Selection.Delete Shift:=xlToLeft
    Columns("J:P").Select
    Application.CutCopyMode = False
    Selection.Delete Shift:=xlToLeft
    
     

    Range("J1").Select
    ActiveCell.FormulaR1C1 = "yearp"
    
    Columns("J:J").Select
    Selection.Insert Shift:=xlToRight, CopyOrigin:=xlFormatFromLeftOrAbove
    Range("J1").Select
    ActiveCell.FormulaR1C1 = "year"
    Range("J2").Select
    ActiveCell.FormulaR1C1 = "2014"
    Selection.AutoFill Destination:=Range("J2:J" & [J2].CurrentRegion.Rows.Count)
    
    '''revise 當年度車價 年度column'''


    Sheets(1).Select
    Rng.AutoFilter
   '''end filter 2014'''
    
    Sheets(1).Select
    Rows("1:1").Select
    Selection.AutoFilter
   
    
    With Sheets(1)
        Set Rng = .UsedRange
        Rng.AutoFilter Field:=16, Criteria1:="<>"

End With
    
    
    
    
    
    Range("A1:AZ99999").Select
    Selection.Copy
    Sheets("2015").Select
    ActiveSheet.Paste
   

    Columns("Q:X").Select
    Application.CutCopyMode = False
    Selection.Delete Shift:=xlToLeft
    Columns("J:O").Select
    Application.CutCopyMode = False
    Selection.Delete Shift:=xlToLeft
    
     

    Range("J1").Select
    ActiveCell.FormulaR1C1 = "yearp"
    
    Columns("J:J").Select
    Selection.Insert Shift:=xlToRight, CopyOrigin:=xlFormatFromLeftOrAbove
    Range("J1").Select
    ActiveCell.FormulaR1C1 = "year"
    Range("J2").Select
    ActiveCell.FormulaR1C1 = "2015"
    Selection.AutoFill Destination:=Range("J2:J" & [J2].CurrentRegion.Rows.Count)
    
    '''revise 當年度車價 年度column'''


    Sheets(1).Select
    Rng.AutoFilter
    
   '''end filter 2015'''
    
    Sheets(1).Select
    Rows("1:1").Select
    Selection.AutoFilter
   
    
    With Sheets(1)
        Set Rng = .UsedRange
        Rng.AutoFilter Field:=15, Criteria1:="<>"

End With
    
    
    
    
    
    Range("A1:AZ99999").Select
    Selection.Copy
    Sheets("2016").Select
    ActiveSheet.Paste
   

    Columns("P:X").Select
    Application.CutCopyMode = False
    Selection.Delete Shift:=xlToLeft
    Columns("J:N").Select
    Application.CutCopyMode = False
    Selection.Delete Shift:=xlToLeft
    
     

    Range("J1").Select
    ActiveCell.FormulaR1C1 = "yearp"
    
    Columns("J:J").Select
    Selection.Insert Shift:=xlToRight, CopyOrigin:=xlFormatFromLeftOrAbove
    Range("J1").Select
    ActiveCell.FormulaR1C1 = "year"
    Range("J2").Select
    ActiveCell.FormulaR1C1 = "2016"
    Selection.AutoFill Destination:=Range("J2:J" & [J2].CurrentRegion.Rows.Count)
    
    '''revise 當年度車價 年度column'''


    Sheets(1).Select
    Rng.AutoFilter
   '''end filter 2016'''
    
    
      
    Sheets(1).Select
    Rows("1:1").Select
    Selection.AutoFilter
   
    
    With Sheets(1)
        Set Rng = .UsedRange
        Rng.AutoFilter Field:=14, Criteria1:="<>"

End With
    
    
    
    
    
    Range("A1:AZ99999").Select
    Selection.Copy
    Sheets("2017").Select
    ActiveSheet.Paste
   

    Columns("O:X").Select
    Application.CutCopyMode = False
    Selection.Delete Shift:=xlToLeft
    Columns("J:M").Select
    Application.CutCopyMode = False
    Selection.Delete Shift:=xlToLeft
    
     

    Range("J1").Select
    ActiveCell.FormulaR1C1 = "yearp"
    
    Columns("J:J").Select
    Selection.Insert Shift:=xlToRight, CopyOrigin:=xlFormatFromLeftOrAbove
    Range("J1").Select
    ActiveCell.FormulaR1C1 = "year"
    Range("J2").Select
    ActiveCell.FormulaR1C1 = "2017"
    Selection.AutoFill Destination:=Range("J2:J" & [J2].CurrentRegion.Rows.Count)
    
    '''revise 當年度車價 年度column'''


    Sheets(1).Select
    Rng.AutoFilter
   '''end filter 2017'''
        
    Sheets(1).Select
    Rows("1:1").Select
    Selection.AutoFilter
   
    
    With Sheets(1)
        Set Rng = .UsedRange
        Rng.AutoFilter Field:=13, Criteria1:="<>"

End With
    
    
    
    
    
    Range("A1:AZ99999").Select
    Selection.Copy
    Sheets("2018").Select
    ActiveSheet.Paste
   

    Columns("N:X").Select
    Application.CutCopyMode = False
    Selection.Delete Shift:=xlToLeft
    Columns("J:L").Select
    Application.CutCopyMode = False
    Selection.Delete Shift:=xlToLeft
    
     

    Range("J1").Select
    ActiveCell.FormulaR1C1 = "yearp"
    
    Columns("J:J").Select
    Selection.Insert Shift:=xlToRight, CopyOrigin:=xlFormatFromLeftOrAbove
    Range("J1").Select
    ActiveCell.FormulaR1C1 = "year"
    Range("J2").Select
    ActiveCell.FormulaR1C1 = "2018"
    Selection.AutoFill Destination:=Range("J2:J" & [J2].CurrentRegion.Rows.Count)
    
    '''revise 當年度車價 年度column'''


    Sheets(1).Select
    Rng.AutoFilter
   '''end filter 2018'''
   
   
    Sheets(1).Select
    Rows("1:1").Select
    Selection.AutoFilter
   
    
    With Sheets(1)
        Set Rng = .UsedRange
        Rng.AutoFilter Field:=12, Criteria1:="<>"

End With
    
    
    
    
    
    Range("A1:AZ99999").Select
    Selection.Copy
    Sheets("2019").Select
    ActiveSheet.Paste
   

    Columns("M:X").Select
    Application.CutCopyMode = False
    Selection.Delete Shift:=xlToLeft
    Columns("J:K").Select
    Application.CutCopyMode = False
    Selection.Delete Shift:=xlToLeft
    
     

    Range("J1").Select
    ActiveCell.FormulaR1C1 = "yearp"
    
    Columns("J:J").Select
    Selection.Insert Shift:=xlToRight, CopyOrigin:=xlFormatFromLeftOrAbove
    Range("J1").Select
    ActiveCell.FormulaR1C1 = "year"
    Range("J2").Select
    ActiveCell.FormulaR1C1 = "2019"
    Selection.AutoFill Destination:=Range("J2:J" & [J2].CurrentRegion.Rows.Count)
    
    '''revise 當年度車價 年度column'''


    Sheets(1).Select
    Rng.AutoFilter
   '''end filter 2019'''
   
    Sheets(1).Select
    Rows("1:1").Select
    Selection.AutoFilter
   
    
    With Sheets(1)
        Set Rng = .UsedRange
        Rng.AutoFilter Field:=11, Criteria1:="<>"

End With
    
    
    
    
    
    Range("A1:AZ99999").Select
    Selection.Copy
    Sheets("2020").Select
    ActiveSheet.Paste
   

    Columns("L:X").Select
    Application.CutCopyMode = False
    Selection.Delete Shift:=xlToLeft
    Columns("J:J").Select
    Application.CutCopyMode = False
    Selection.Delete Shift:=xlToLeft
    
     

    Range("J1").Select
    ActiveCell.FormulaR1C1 = "yearp"
    
    Columns("J:J").Select
    Selection.Insert Shift:=xlToRight, CopyOrigin:=xlFormatFromLeftOrAbove
    Range("J1").Select
    ActiveCell.FormulaR1C1 = "year"
    Range("J2").Select
    ActiveCell.FormulaR1C1 = "2020"
    Selection.AutoFill Destination:=Range("J2:J" & [J2].CurrentRegion.Rows.Count)
    
    '''revise 當年度車價 年度column'''


    Sheets(1).Select
    Rng.AutoFilter
   '''end filter 2020'''
   
      
    Sheets(1).Select
    Rows("1:1").Select
    Selection.AutoFilter
   
    
    With Sheets(1)
        Set Rng = .UsedRange
        Rng.AutoFilter Field:=10, Criteria1:="<>"

End With
    
    
    
    
    
    Range("A1:AZ99999").Select
    Selection.Copy
    Sheets("2021").Select
    ActiveSheet.Paste
   

    Columns("K:X").Select
    Application.CutCopyMode = False
    Selection.Delete Shift:=xlToLeft
   

    Range("J1").Select
    ActiveCell.FormulaR1C1 = "yearp"
    
    Columns("J:J").Select
    Selection.Insert Shift:=xlToRight, CopyOrigin:=xlFormatFromLeftOrAbove
    Range("J1").Select
    ActiveCell.FormulaR1C1 = "year"
    Range("J2").Select
    ActiveCell.FormulaR1C1 = "2021"
    Selection.AutoFill Destination:=Range("J2:J" & [J2].CurrentRegion.Rows.Count)
    
    '''revise 當年度車價 年度column'''


    Sheets(1).Select
    Rng.AutoFilter
   '''end filter 2021'''
End Sub
    

