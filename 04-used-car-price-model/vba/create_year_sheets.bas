Attribute VB_Name = "Module2"
Sub allsheets07to21()
Attribute allsheets07to21.VB_ProcData.VB_Invoke_Func = "z\n14"

'
' 快速鍵: Ctrl+z
'
For i = 1 To 15
    Sheets.Add after:=Sheets(Sheets.Count)
    Sheets(Sheets.Count).Name = Sheets("年").Cells(i, "A")
    Next
'''add 21-7 years sheets'''

       
End Sub


Sub allsheets06to20()

'

' 快速鍵: Ctrl+N
'
For i = 17 To 31
    Sheets.Add after:=Sheets(Sheets.Count)
    Sheets(Sheets.Count).Name = Sheets("年").Cells(i, "A")
    Next


       
End Sub

Sub allsheets05to19()


'
For i = 33 To 47
    Sheets.Add after:=Sheets(Sheets.Count)
    Sheets(Sheets.Count).Name = Sheets("年").Cells(i, "A")
    Next


       
End Sub

