* Original SPSS syntax (2020-2021), exported for the portfolio. File paths replaced with placeholders.
* Encoding: UTF-8.
* FILE HANDLE myfile NAME='<DATA_DIR>\data'.
GET FILE='<DATA_DIR>\Toyota yaris 202010_133_cleaned.sav'.
DATASET NAME Toyotayaris202010 WINDOW=FRONT.
Dataset activate Toyotayaris202010 window=front.

GRAPH
  /SCATTERPLOT(MATRIX)=安全氣囊 ABS 防盜系統 倒車輔助 yearp
  /MISSING=LISTWISE.
*+安全、+倒車、-車齡,有符合常理線性關係

GRAPH
  /SCATTERPLOT(MATRIX)=yearp 定速 空力套件 耀黑風格車頭 輪圈
  /MISSING=LISTWISE.
*+定速 +空力套件 +輪圈 有符合常理線性關係

GRAPH
  /SCATTERPLOT(MATRIX)=yearp 免KEY 恆溫空調 DVD 座椅種類 燈光
  /MISSING=LISTWISE.
*+免KEY +座椅種類 +燈光 有符合常理線性關係
    
RECODE 座椅種類 (0=1)(1=1)(2=2).
RECODE 燈光 (1=2)(2=1)(3=3).
VALUE LABELS 座椅種類 '1' '皮椅' '2' '雙前座跑車座椅'.
VALUE LABELS 燈光 '1' 'HID' '2' '前霧燈' '3' '其他'.
RECODE gearbox ('自'=0)('手/自'=1) into gear.
RECODE super2 ('NCP150L-AHPGKR'=1)('NCP150L-AHPRKR'=2)('NCP150L-AHPVKR'=3)('NCP91L-AHPGKR'=4)('NCP91L-AHPRKR'=5)('NCP91L-AHPVKR'=6)('NSP151L-FHXGKR'=7)('NSP151L-FHXRKR'=8)('NSP151L-FHXVKR'=9) into super.
RECODE super (1=5)(2=4)(3=6)(4=3)(5=1)(6=2)(7=9)(8=7)(9=8) into s.
VALUE LABELS gear '0' '自' '1' '手/自'.
VALUE LABELS s '1' 'NCP91L-AHPRKR' '2' 'NCP91L-AHPVKR' '3' 'NCP91L-AHPGKR' '4' 'NCP150L-AHPRKR' '5' 'NCP150L-AHPGKR' '6' 'NCP150L-AHPVKR' '7' 'NSP151L-FHXRKR' '8' 'NSP151L-FHXVKR' '9' 'NSP151L-FHXGKR'.
*調整成 選項+yearp+

RECODE s (1=0)(2=1)(3=0)(4=0)(5=0)(6=0)(7=0)(8=0)(9=0) into s1.
RECODE s (1=0)(2=0)(3=1)(4=0)(5=0)(6=0)(7=0)(8=0)(9=0) into s2.
RECODE s (1=0)(2=0)(3=0)(4=1)(5=0)(6=0)(7=0)(8=0)(9=0) into s3.
RECODE s (1=0)(2=0)(3=0)(4=0)(5=1)(6=0)(7=0)(8=0)(9=0) into s4.
RECODE s (1=0)(2=0)(3=0)(4=0)(5=0)(6=1)(7=0)(8=0)(9=0) into s5.
RECODE s (1=0)(2=0)(3=0)(4=0)(5=0)(6=0)(7=1)(8=0)(9=0) into s6.
RECODE s (1=0)(2=0)(3=0)(4=0)(5=0)(6=0)(7=0)(8=1)(9=0) into s7.
RECODE s (1=0)(2=0)(3=0)(4=0)(5=0)(6=0)(7=0)(8=0)(9=1) into s8.

RECODE 安全氣囊 (2=0)(7=1)  into 安.
RECODE 輪圈 (1=0)(2=1)(3=0) into 輪1.
RECODE 輪圈 (1=0)(2=0)(3=1) into 輪2.
RECODE 座椅種類 (1=0)(2=1) into 椅.
RECODE 燈光 (1=0)(2=1)(3=0) into 燈1.
RECODE 燈光 (1=0)(2=0)(3=1) into 燈2.
*設虛擬變數
    
CORRELATIONS
  /VARIABLES=newp agem s1 s2 s3 s4 s5 s6 s7 s8 安 輪1 輪2 椅 燈1 燈2 gear
  /PRINT=TWOTAIL NOSIG FULL
  /MISSING=PAIRWISE.






REGRESSION
  /MISSING LISTWISE
  /STATISTICS COEFF OUTS R ANOVA COLLIN TOL CHANGE
  /CRITERIA=PIN(.05) POUT(.10)
  /NOORIGIN 
  /DEPENDENT yearp
  /METHOD=ENTER agem 安 輪1 輪2 椅 燈1 燈2 gear ABS 防盜系統 倒車輔助 定速 空力套件 耀黑風格車頭 免KEY 恆溫空調 DVD s1 s2 s3 s4 s5 s6 s7 s8.

輪1 gear

COMPUTE s1m=s1-0.172932.
COMPUTE s2m=s2-0.233083.
COMPUTE s3m=s3-0.022556.
COMPUTE s4m=s4-0.045113.
COMPUTE s5m=s5-0.030075.
COMPUTE s6m=s6-0.045113.
COMPUTE s7m=s7-0.082707.
COMPUTE s8m=s8-0.142857.
EXECUTE.
REGRESSION
  /MISSING LISTWISE
  /STATISTICS COEFF OUTS R ANOVA COLLIN TOL CHANGE
  /CRITERIA=PIN(.05) POUT(.10)
  /NOORIGIN 
  /DEPENDENT yearp
  /METHOD=ENTER newpm agemm 安m 輪1m 輪2m 椅m 燈1m 燈2m s1m s2m s3m s4m s5m s6m s7m s8m gearm.
*中心化




RECODE s (1=0)(2=0)(3=0)(4=1)(5=1)(6=1)(7=0)(8=0)(9=0) into ss1.
RECODE s (1=0)(2=0)(3=0)(4=0)(5=0)(6=0)(7=1)(8=1)(9=1) into ss2.
VARIABLE LABELS ss1 'NCP150L'.
VARIABLE LABELS ss2 'NSP151L'.
*監理刑式9種分3組

DATASET ACTIVATE 資料集1.
REGRESSION
  /MISSING LISTWISE
  /STATISTICS COEFF OUTS R ANOVA COLLIN TOL CHANGE
  /CRITERIA=PIN(.05) POUT(.10)
  /NOORIGIN 
  /DEPENDENT yearp
  /METHOD=ENTER newp agem 安 輪1 輪2 椅 燈1 燈2 ss1 ss2 gear.
* NSP151L變相被排除 和其他變項共線性大
 
COMPUTE newpm=newp - 59.481955.
COMPUTE agemm=agem -100.669173.
COMPUTE ss1m=ss1-0.097744.
COMPUTE ss2m=ss2-0.270677.
COMPUTE 安m=安-0.060150.
COMPUTE 輪1m=輪1-0.022556.
COMPUTE 輪2m=輪2-0.022556.
COMPUTE 椅m=椅-0.045113.
COMPUTE 燈1m=燈1-0.015038.
COMPUTE 燈2m=燈2-0.894737.
COMPUTE gearm=gear-0.368421.
EXECUTE.
*中心化
    
REGRESSION
  /MISSING LISTWISE
  /STATISTICS COEFF OUTS R ANOVA COLLIN TOL CHANGE
  /CRITERIA=PIN(.05) POUT(.10)
  /NOORIGIN 
  /DEPENDENT yearp
  /METHOD=ENTER newpm agemm 安m 輪1m 輪2m 椅m 燈1m 燈2m ss1m ss2m gearm.

* 中心化後NSP151L變相依然被排除 和其他變項共線性大



RECODE s (1=0)(2=0)(3=0)(4=1)(5=1)(6=1)(7=1)(8=1)(9=1) into sss.
*分兩組
  
 REGRESSION
  /MISSING LISTWISE
  /STATISTICS COEFF OUTS R ANOVA COLLIN TOL CHANGE
  /CRITERIA=PIN(.05) POUT(.10)
  /NOORIGIN 
  /DEPENDENT yearp
  /METHOD=ENTER newp agem 安 輪1 輪2 椅 燈1 燈2 sss gear.
COMPUTE sssm=sss-0.368421.
EXECUTE.

REGRESSION
  /MISSING LISTWISE
  /STATISTICS COEFF OUTS R ANOVA COLLIN TOL CHANGE
  /CRITERIA=PIN(.05) POUT(.10)
  /NOORIGIN 
  /DEPENDENT yearp
  /METHOD=ENTER newpm agemm 安m 輪1m 輪2m 椅m 燈1m 燈2m sssm gearm.


COMPUTE allvar=0.002 - 0.142 * agem - 0.062 * s1 - 0.472 * s2 + 2.77 * s3 + 2.705 * s4 + 2.656 * s5 
    + 6.413 * s6 + 5.263 * s7 + 5.78 * s8 + 0.696 * newp + 1.537 * 安 - 1.405 * 椅 + 0.821 * 輪2 + 0.91 * 
    燈1 + 0.382 * 燈2.
EXECUTE.

COMPUTE sys=41.748 - 0.167 * agem + 4.716  * s1 + 2.289 * s2 + 1.796 * s3 + 4.796 * s4 + 5.292 * s5 
    + 6.273 * s6 + 11.050 * s7 + 9.456 * s8. 
COMPUTE sysaddspec=39.879 - 0.157 * agem + 4.113  * s1 + 2.718 * s2 + 3.371 * s3 + 5.069 * s4 + 6.931 * s5 
    + 8.234 * s6 + 14.078 * s7 + 12.480 * s8 - 0.724 * 安 - 0.598 * 輪2 + 1.476 * 椅 + 5.384 * 
    燈1 - 0.447 * 燈2 - 0.472 * ABSs - 4.359 * 倒車輔助 + 0.580 * 耀黑風格車頭 - 0.170 * 免KEY + 2.603 * 恆溫空調 + 0.126 * DVD. 
EXECUTE.

*************************兩種配備跑法

GET DATA
  /TYPE=XLSX
  /FILE='<DATA_DIR>\Toyota yaris 202010_133_兩種配備跑法.xlsx'
  /SHEET=name 'Toyota yaris 202010'
  /CELLRANGE=FULL
  /READNAMES=ON
  /DATATYPEMIN PERCENTAGE=95.0
  /HIDDEN IGNORE=YES.
EXECUTE.

GET FILE='<DATA_DIR>\Toyota yaris 2697.sav'.
DATASET NAME bible WINDOW=FRONT.
Dataset activate bible window=front.

RECODE super2 ('NCP91L-AHPRKR'=1)('NCP91L-AHPVKR'=2)('NCP91L-AHPGKR'=3)('NCP150L-AHPRKR'=4)('NCP150L-AHPGKR'=5)('NCP150L-AHPVKR'=6) into s.
RECODE super2 ('NSP151L-AHXRKR'=7)('NSP151L-AHXGKR'=8)('NSP151L-FHXRKR'=9)('NSP151L-AHXVKR'=10)('NSP151L-FHXGKR'=11)('NSP151L-FHXVKR'=12) into s.
VALUE LABELS s 1 'NCP91L-AHPRKR' 2 'NCP91L-AHPVKR' 3 'NCP91L-AHPGKR' 4 'NCP150L-AHPRKR' 5 'NCP150L-AHPGKR' 6 'NCP150L-AHPVKR' 7 'NSP151L-AHXRKR' 8 'NSP151L-AHXGKR' 9 'NSP151L-FHXRKR' 10 'NSP151L-AHXVKR' 11 'NSP151L-FHXGKR' 12 'NSP151L-FHXVKR'.      
VARIABLE LABELS s "監理型式".
EXECUTE.



RECODE s (1=0)(2=1)(3=0)(4=0)(5=0)(6=0)(7=0)(8=0)(9=0)(10=0)(11=0)(12=0) into s1.
RECODE s (1=0)(2=0)(3=1)(4=0)(5=0)(6=0)(7=0)(8=0)(9=0)(10=0)(11=0)(12=0) into s2.
RECODE s (1=0)(2=0)(3=0)(4=1)(5=0)(6=0)(7=0)(8=0)(9=0)(10=0)(11=0)(12=0) into s3.
RECODE s (1=0)(2=0)(3=0)(4=0)(5=1)(6=0)(7=0)(8=0)(9=0)(10=0)(11=0)(12=0) into s4.
RECODE s (1=0)(2=0)(3=0)(4=0)(5=0)(6=1)(7=0)(8=0)(9=0)(10=0)(11=0)(12=0) into s5.
RECODE s (1=0)(2=0)(3=0)(4=0)(5=0)(6=0)(7=1)(8=0)(9=0)(10=0)(11=0)(12=0) into s6.
RECODE s (1=0)(2=0)(3=0)(4=0)(5=0)(6=0)(7=0)(8=1)(9=0)(10=0)(11=0)(12=0) into s7.
RECODE s (1=0)(2=0)(3=0)(4=0)(5=0)(6=0)(7=0)(8=0)(9=1)(10=0)(11=0)(12=0) into s8.
RECODE s (1=0)(2=0)(3=0)(4=0)(5=0)(6=0)(7=0)(8=0)(9=0)(10=1)(11=0)(12=0) into s9.
RECODE s (1=0)(2=0)(3=0)(4=0)(5=0)(6=0)(7=0)(8=0)(9=0)(10=0)(11=1)(12=0) into s10.
RECODE s (1=0)(2=0)(3=0)(4=0)(5=0)(6=0)(7=0)(8=0)(9=0)(10=0)(11=0)(12=1) into s11.
EXECUTE.
VARIABLE LABELS s1 "NCP91L-AHPVKR".
VARIABLE LABELS s2 "NCP91L-AHPGKR".
VARIABLE LABELS s3 "NCP150L-AHPRKR".
VARIABLE LABELS s4 "NCP150L-AHPGKR".
VARIABLE LABELS s5 "NCP150L-AHPVKR".
VARIABLE LABELS s6 "NSP151L-AHXRKR".
VARIABLE LABELS s7 "NSP151L-AHXGKR".
VARIABLE LABELS s8 "NSP151L-FHXRKR".
VARIABLE LABELS s9 "NSP151L-AHXVKR".
VARIABLE LABELS s10 "NSP151L-FHXGKR".
VARIABLE LABELS s11 "NSP151L-FHXVKR".

IF  (specall = "2安") specallc=1.
IF  (specall = "ABS、2安") specallc=2.
IF  (specall = "ABS、HID、皮椅、2安、恆溫") specallc=3.
IF  (specall = "ABS、HID、皮椅、2安、恆溫、DVD") specallc=4.
IF  (specall = "ABS、皮椅、2安") specallc=5.
IF  (specall = "ABS、皮椅、免KEY、2安") specallc=6.
IF  (specall = "ABS、皮椅、免KEY、恆溫、DVD、2安") specallc=7.
IF  (specall = "ABS、恆溫、免KEY、2安") specallc=8.
IF  (specall = "皮椅、鋁圈、2安") specallc=9.
IF  (specall = "免KEY、防盜系統、2安") specallc=10.
IF  (specall = "空力套件、2安") specallc=11.
IF  (specall = "前霧燈、免KEY、定速、7安") specallc=12.
IF  (specall = "恆溫、免KEY、7安") specallc=13.
IF  (specall = "恆溫、免KEY、7安、雙色鋁圈、S版套件、定速") specallc=14.
IF  (specall = "恆溫、鋁圈、2安") specallc=15.
IF  (specall = "恆溫、鋁圈、皮椅、2安") specallc=16.
IF  (specall = "恆溫、鋁圈、皮椅、免KEY、2安") specallc=17.
IF  (specall = "恆溫、鋁圈、免KEY、HID、2安") specallc=18.
IF  (specall = "恆溫空調、2安") specallc=19.
IF  (specall = "鋁圈、2安") specallc=20.
IF  (specall = "鋁圈、蜂鳴式倒車輔助、2安") specallc=21.
IF  (specall = "鋁圈、蜂鳴式倒車輔助、耀黑風格車頭、2安") specallc=22.
IF  (specall = "鋁圈、蜂鳴式倒車輔助、耀黑風格車頭、空力套件、雙前座跑車座椅、2安") specallc=23.
IF  (specall = "鋁圈、蜂鳴式倒車輔助、耀黑風格車頭、恆溫、免KEY、2安") specallc=24.
IF  (specall = "鋁圈、蜂鳴式倒車輔助、耀黑風格車頭、恆溫、免KEY、空力套件、雙前座跑車座椅、2安") specallc=25.
IF  (specall = "鐵圈、2安") specallc=26.
EXECUTE.
VARIABLE LABELS specall "配備組合".
VARIABLE LABELS specallc "配備組合代碼".

VALUE LABELS specallc '1' '2安' '2' 'ABS、2安' '3' 'ABS、HID、皮椅、2安、恆溫' '4' 'ABS、HID、皮椅、2安、恆溫、DVD' '5' 'ABS、皮椅、2安' '6' 'ABS、皮椅、免KEY、2安' '7' 'ABS、皮椅、免KEY、恆溫、DVD、2安'
'8' 'ABS、恆溫、免KEY、2安' '9' '皮椅、鋁圈、2安' '10' '免KEY、防盜系統、2安' '11' '空力套件、2安' '12' '前霧燈、免KEY、定速、7安' '13' '恆溫、免KEY、7安' '14' '恆溫、免KEY、7安、雙色鋁圈、S版套件、定速' '15' '恆溫、鋁圈、2安' 
'16' '恆溫、鋁圈、皮椅、2安' '17' '恆溫、鋁圈、皮椅、免KEY、2安' '18' '恆溫、鋁圈、免KEY、HID、2安' '19' '恆溫空調、2安' '20' '鋁圈、2安' '21' '鋁圈、蜂鳴式倒車輔助、2安'
'22' '鋁圈、蜂鳴式倒車輔助、耀黑風格車頭、2安' '23' '鋁圈、蜂鳴式倒車輔助、耀黑風格車頭、空力套件、雙前座跑車座椅、2安' '24' '鋁圈、蜂鳴式倒車輔助、耀黑風格車頭、恆溫、免KEY、2安' '25' '鋁圈、蜂鳴式倒車輔助、耀黑風格車頭、恆溫、免KEY、空力套件、雙前座跑車座椅、2安'
'26' '鐵圈、2安'.
**************************************加入所有虛擬變相的labels

RECODE specallc (1=0)(2=1)(3=0)(4=0)(5=0)(6=0)(7=0)(8=0)(9=0)(10=0)(11=0)(12=0)(13=0)(14=0)(15=0)(16=0)(17=0)(18=0)(19=0)(20=0)(21=0)(22=0)(23=0)(24=0)(25=0)(26=0) into p1.
RECODE specallc (1=0)(2=0)(3=1)(4=0)(5=0)(6=0)(7=0)(8=0)(9=0)(10=0)(11=0)(12=0)(13=0)(14=0)(15=0)(16=0)(17=0)(18=0)(19=0)(20=0)(21=0)(22=0)(23=0)(24=0)(25=0)(26=0) into p2.
RECODE specallc (1=0)(2=0)(3=0)(4=1)(5=0)(6=0)(7=0)(8=0)(9=0)(10=0)(11=0)(12=0)(13=0)(14=0)(15=0)(16=0)(17=0)(18=0)(19=0)(20=0)(21=0)(22=0)(23=0)(24=0)(25=0)(26=0) into p3.
RECODE specallc (1=0)(2=0)(3=0)(4=0)(5=1)(6=0)(7=0)(8=0)(9=0)(10=0)(11=0)(12=0)(13=0)(14=0)(15=0)(16=0)(17=0)(18=0)(19=0)(20=0)(21=0)(22=0)(23=0)(24=0)(25=0)(26=0) into p4.
RECODE specallc (1=0)(2=0)(3=0)(4=0)(5=0)(6=1)(7=0)(8=0)(9=0)(10=0)(11=0)(12=0)(13=0)(14=0)(15=0)(16=0)(17=0)(18=0)(19=0)(20=0)(21=0)(22=0)(23=0)(24=0)(25=0)(26=0) into p5.
RECODE specallc (1=0)(2=0)(3=0)(4=0)(5=0)(6=0)(7=1)(8=0)(9=0)(10=0)(11=0)(12=0)(13=0)(14=0)(15=0)(16=0)(17=0)(18=0)(19=0)(20=0)(21=0)(22=0)(23=0)(24=0)(25=0)(26=0) into p6.
RECODE specallc (1=0)(2=0)(3=0)(4=0)(5=0)(6=0)(7=0)(8=1)(9=0)(10=0)(11=0)(12=0)(13=0)(14=0)(15=0)(16=0)(17=0)(18=0)(19=0)(20=0)(21=0)(22=0)(23=0)(24=0)(25=0)(26=0) into p7.
RECODE specallc (1=0)(2=0)(3=0)(4=0)(5=0)(6=0)(7=0)(8=0)(9=1)(10=0)(11=0)(12=0)(13=0)(14=0)(15=0)(16=0)(17=0)(18=0)(19=0)(20=0)(21=0)(22=0)(23=0)(24=0)(25=0)(26=0) into p8.
RECODE specallc (1=0)(2=0)(3=0)(4=0)(5=0)(6=0)(7=0)(8=0)(9=0)(10=1)(11=0)(12=0)(13=0)(14=0)(15=0)(16=0)(17=0)(18=0)(19=0)(20=0)(21=0)(22=0)(23=0)(24=0)(25=0)(26=0) into p9.
RECODE specallc (1=0)(2=0)(3=0)(4=0)(5=0)(6=0)(7=0)(8=0)(9=0)(10=0)(11=1)(12=0)(13=0)(14=0)(15=0)(16=0)(17=0)(18=0)(19=0)(20=0)(21=0)(22=0)(23=0)(24=0)(25=0)(26=0) into p10.
RECODE specallc (1=0)(2=0)(3=0)(4=0)(5=0)(6=0)(7=0)(8=0)(9=0)(10=0)(11=0)(12=1)(13=0)(14=0)(15=0)(16=0)(17=0)(18=0)(19=0)(20=0)(21=0)(22=0)(23=0)(24=0)(25=0)(26=0) into p11.
RECODE specallc (1=0)(2=0)(3=0)(4=0)(5=0)(6=0)(7=0)(8=0)(9=0)(10=0)(11=0)(12=0)(13=1)(14=0)(15=0)(16=0)(17=0)(18=0)(19=0)(20=0)(21=0)(22=0)(23=0)(24=0)(25=0)(26=0) into p12.
RECODE specallc (1=0)(2=0)(3=0)(4=0)(5=0)(6=0)(7=0)(8=0)(9=0)(10=0)(11=0)(12=0)(13=0)(14=1)(15=0)(16=0)(17=0)(18=0)(19=0)(20=0)(21=0)(22=0)(23=0)(24=0)(25=0)(26=0) into p13.
RECODE specallc (1=0)(2=0)(3=0)(4=0)(5=0)(6=0)(7=0)(8=0)(9=0)(10=0)(11=0)(12=0)(13=0)(14=0)(15=1)(16=0)(17=0)(18=0)(19=0)(20=0)(21=0)(22=0)(23=0)(24=0)(25=0)(26=0) into p14.
RECODE specallc (1=0)(2=0)(3=0)(4=0)(5=0)(6=0)(7=0)(8=0)(9=0)(10=0)(11=0)(12=0)(13=0)(14=0)(15=0)(16=1)(17=0)(18=0)(19=0)(20=0)(21=0)(22=0)(23=0)(24=0)(25=0)(26=0) into p15.
RECODE specallc (1=0)(2=0)(3=0)(4=0)(5=0)(6=0)(7=0)(8=0)(9=0)(10=0)(11=0)(12=0)(13=0)(14=0)(15=0)(16=0)(17=1)(18=0)(19=0)(20=0)(21=0)(22=0)(23=0)(24=0)(25=0)(26=0) into p16.
RECODE specallc (1=0)(2=0)(3=0)(4=0)(5=0)(6=0)(7=0)(8=0)(9=0)(10=0)(11=0)(12=0)(13=0)(14=0)(15=0)(16=0)(17=0)(18=1)(19=0)(20=0)(21=0)(22=0)(23=0)(24=0)(25=0)(26=0) into p17.
RECODE specallc (1=0)(2=0)(3=0)(4=0)(5=0)(6=0)(7=0)(8=0)(9=0)(10=0)(11=0)(12=0)(13=0)(14=0)(15=0)(16=0)(17=0)(18=0)(19=1)(20=0)(21=0)(22=0)(23=0)(24=0)(25=0)(26=0) into p18.
RECODE specallc (1=0)(2=0)(3=0)(4=0)(5=0)(6=0)(7=0)(8=0)(9=0)(10=0)(11=0)(12=0)(13=0)(14=0)(15=0)(16=0)(17=0)(18=0)(19=0)(20=1)(21=0)(22=0)(23=0)(24=0)(25=0)(26=0) into p19.
RECODE specallc (1=0)(2=0)(3=0)(4=0)(5=0)(6=0)(7=0)(8=0)(9=0)(10=0)(11=0)(12=0)(13=0)(14=0)(15=0)(16=0)(17=0)(18=0)(19=0)(20=0)(21=1)(22=0)(23=0)(24=0)(25=0)(26=0) into p20.
RECODE specallc (1=0)(2=0)(3=0)(4=0)(5=0)(6=0)(7=0)(8=0)(9=0)(10=0)(11=0)(12=0)(13=0)(14=0)(15=0)(16=0)(17=0)(18=0)(19=0)(20=0)(21=0)(22=1)(23=0)(24=0)(25=0)(26=0) into p21.
RECODE specallc (1=0)(2=0)(3=0)(4=0)(5=0)(6=0)(7=0)(8=0)(9=0)(10=0)(11=0)(12=0)(13=0)(14=0)(15=0)(16=0)(17=0)(18=0)(19=0)(20=0)(21=0)(22=0)(23=1)(24=0)(25=0)(26=0) into p22.
RECODE specallc (1=0)(2=0)(3=0)(4=0)(5=0)(6=0)(7=0)(8=0)(9=0)(10=0)(11=0)(12=0)(13=0)(14=0)(15=0)(16=0)(17=0)(18=0)(19=0)(20=0)(21=0)(22=0)(23=0)(24=1)(25=0)(26=0) into p23.
RECODE specallc (1=0)(2=0)(3=0)(4=0)(5=0)(6=0)(7=0)(8=0)(9=0)(10=0)(11=0)(12=0)(13=0)(14=0)(15=0)(16=0)(17=0)(18=0)(19=0)(20=0)(21=0)(22=0)(23=0)(24=0)(25=1)(26=0) into p24.
RECODE specallc (1=0)(2=0)(3=0)(4=0)(5=0)(6=0)(7=0)(8=0)(9=0)(10=0)(11=0)(12=0)(13=0)(14=0)(15=0)(16=0)(17=0)(18=0)(19=0)(20=0)(21=0)(22=0)(23=0)(24=0)(25=0)(26=1) into p25.
EXECUTE.

VARIABLE LABELS p1 "ABS、2安".
VARIABLE LABELS p2 "ABS、HID、皮椅、2安、恆溫".
VARIABLE LABELS p3 "ABS、HID、皮椅、2安、恆溫、DVD".
VARIABLE LABELS p4 "ABS、皮椅、2安".
VARIABLE LABELS p5 "ABS、皮椅、免KEY、2安".
VARIABLE LABELS p6 "ABS、皮椅、免KEY、恆溫、DVD、2安".
VARIABLE LABELS p7 "ABS、恆溫、免KEY、2安".
VARIABLE LABELS p8 "皮椅、鋁圈、2安".
VARIABLE LABELS p9 "免KEY、防盜系統、2安".
VARIABLE LABELS p10 "空力套件、2安".
VARIABLE LABELS p11 "前霧燈、免KEY、定速、7安".
VARIABLE LABELS p12 "恆溫、免KEY、7安".
VARIABLE LABELS p13 "恆溫、免KEY、7安、雙色鋁圈、S版套件、定速".
VARIABLE LABELS p14 "恆溫、鋁圈、2安".
VARIABLE LABELS p15 "恆溫、鋁圈、皮椅、2安".
VARIABLE LABELS p16 "恆溫、鋁圈、皮椅、免KEY、2安".
VARIABLE LABELS p17 "恆溫、鋁圈、免KEY、HID、2安".
VARIABLE LABELS p18 "恆溫空調、2安".
VARIABLE LABELS p19 "鋁圈、2安".
VARIABLE LABELS p20 "鋁圈、蜂鳴式倒車輔助、2安".
VARIABLE LABELS p21 "鋁圈、蜂鳴式倒車輔助、耀黑風格車頭、2安".
VARIABLE LABELS p22 "鋁圈、蜂鳴式倒車輔助、耀黑風格車頭、空力套件、雙前座跑車座椅、2安".
VARIABLE LABELS p23 "鋁圈、蜂鳴式倒車輔助、耀黑風格車頭、恆溫、免KEY、2安".
VARIABLE LABELS p24 "鋁圈、蜂鳴式倒車輔助、耀黑風格車頭、恆溫、免KEY、空力套件、雙前座跑車座椅、2安".
VARIABLE LABELS p25 "鐵圈、2安".

REGRESSION
  /MISSING LISTWISE
  /STATISTICS COEFF OUTS R ANOVA
  /CRITERIA=PIN(.05) POUT(.10)
  /NOORIGIN 
  /DEPENDENT yearp
  /METHOD=ENTER agey s1 s2 s3 s4 s5 s6 s7 s8 s9 s10 s11
  /SCATTERPLOT=(*ZRESID ,*ZPRED)
  /RESIDUALS DURBIN HISTOGRAM(ZRESID) NORMPROB(ZRESID)
  /SAVE PRED ZPRED RESID ZRESID.
*無配備

REGRESSION
  /MISSING LISTWISE
  /STATISTICS COEFF OUTS R ANOVA
  /CRITERIA=PIN(.05) POUT(.10)
  /NOORIGIN 
  /DEPENDENT yearp
  /METHOD=ENTER agey s1 s2 s3 s4 s5 s6 s7 s8 s9 s10 s11 p1 p2 p3 p4 p5 p6 p7 p8 p9 p10 p11 p12 p13 p14 p15 p16 
    p17 p18 p19 p20 p21 p22 p23 p24 p25.
*配備組合 

CORRELATIONS
  /VARIABLES=yearp s3 s5 s7 s11 p1 p2 p3 p4 p5 p6 p7 p8 p9 p10 p11 p12 p13 p14 p15 p16 p17 p18 
    p19 p20 p21 p22 p23 p24 p25 
  /PRINT=TWOTAIL NOSIG FULL
  /MISSING=PAIRWISE.
*查為何 排s3 5 7 11

REGRESSION
  /MISSING LISTWISE
  /STATISTICS COEFF OUTS R ANOVA
  /CRITERIA=PIN(.05) POUT(.10)
  /NOORIGIN 
  /DEPENDENT yearp
  /METHOD=ENTER agey s1 s2 s3 s4 s5 s6 s7 s8 s9 s10 s11 p1 p2 p3 p4 p5 p6 p7 p8 p9 p11 p12 p14 p15 p16 
    p17 p18 p19 p20 p22 p23 p24.
*配備組合排p10,13,21,25

REGRESSION
  /MISSING LISTWISE
  /STATISTICS COEFF OUTS R ANOVA
  /CRITERIA=PIN(.05) POUT(.10)
  /NOORIGIN 
  /DEPENDENT yearp
  /METHOD=ENTER agey s1 s2 s3 s4 s5 s6 s7 s8 s9 s10 s11 specn.
*配備個數

*agey s1 s2 s3 s4 s5 s6 s7 s8 s9 s10 s11
*agey s1 s2 s3 s4 s5 s6 s7 s8 s9 s10 s11 p1 p2 p3 p4 p5 p6 p7 p8 p9 p11 p12 p14 p15 p16 
    p17 p18 p19 p20 p22 p23 p24
*agey s1 s2 s3 s4 s5 s6 s7 s8 s9 s10 s11 specn
*天書*驗證殘差圖

REGRESSION
  /MISSING LISTWISE
  /CRITERIA=PIN(.05) POUT(.10)
  /NOORIGIN 
  /DEPENDENT yearp
  /METHOD=ENTER agey s1 s2 s3 s4 s5 s6 s7 s8 s9 s10 s11
  /SCATTERPLOT=(*ZRESID ,*ZPRED)
  /RESIDUALS DURBIN HISTOGRAM(ZRESID) NORMPROB(ZRESID)
  /SAVE PRED ZPRED RESID ZRESID.

REGRESSION
  /MISSING LISTWISE
  /CRITERIA=PIN(.05) POUT(.10)
  /NOORIGIN 
  /DEPENDENT yearp
  /METHOD=ENTER agey s1 s2 s3 s4 s5 s6 s7 s8 s9 s10 s11 specn
  /SCATTERPLOT=(*ZRESID ,*ZPRED)
  /RESIDUALS DURBIN HISTOGRAM(ZRESID) NORMPROB(ZRESID)
  /SAVE PRED ZPRED RESID ZRESID.

REGRESSION
  /MISSING LISTWISE
  /CRITERIA=PIN(.05) POUT(.10)
  /NOORIGIN 
  /DEPENDENT yearp
  /METHOD=ENTER agey s1 s2 s3 s4 s5 s6 s7 s8 s9 s10 s11 p1 p2 p3 p4 p5 p6 p7 p8 p9 p11 p12 p14 p15 
    p16 p17 p18 p19 p20 p22 p23 p24
  /SCATTERPLOT=(*ZRESID ,*ZPRED)
  /RESIDUALS DURBIN HISTOGRAM(ZRESID) NORMPROB(ZRESID)
  /SAVE PRED ZPRED RESID ZRESID.



*天書**驗證相依T檢定

T-TEST PAIRS=yearp WITH PRE_1 (PAIRED)
  /ES DISPLAY(TRUE) STANDARDIZER(SD)
  /CRITERIA=CI(.9500)
  /MISSING=ANALYSIS.

T-TEST PAIRS=yearp WITH PRE_2 (PAIRED)
  /ES DISPLAY(TRUE) STANDARDIZER(SD)
  /CRITERIA=CI(.9500)
  /MISSING=ANALYSIS.

T-TEST PAIRS=yearp WITH PRE_3 (PAIRED)
  /ES DISPLAY(TRUE) STANDARDIZER(SD)
  /CRITERIA=CI(.9500)
  /MISSING=ANALYSIS.

*系統**驗證殘差

COMPUTE predyearp1=41.9263074480818 -1.99980931285797 * agey + 4.68419365368055 * s1 + 
    2.70165668426801 * s2 + 2.64422216967713 * s3 + 5.64422216967742 * s4 + 6.14431751324843 * s5 + 
    4.88269878205638 * s6 + 6.88269878205658 * s7 + 6.55349805103337 * s8 + 10.3826749461641 * s9 + 
    11.1110352350263 * s10 + 12.4334980510334 * s11.
EXECUTE.
COMPUTE residual=yearp - predyearp.
COMPUTE sst=(yearp - 33.2065111758989) ** 2.
COMPUTE sse=(yearp - predyearp) ** 2.
COMPUTE R平方=(195183.2327502430 - 19670.90807922090)/195183.2327502430.
EXECUTE.

*系統**驗證相依T檢定

T-TEST PAIRS=yearp WITH predyearp (PAIRED)
  /ES DISPLAY(TRUE) STANDARDIZER(SD)
  /CRITERIA=CI(.9500)
  /MISSING=ANALYSIS.

*系統**驗證加配備
 
RECODE specn (0=SYSMIS).



COMPUTE predyearp2=41.4361783437183 - 2.13432050232479 * agey + 4.04796664033303 * s1 + 
    2.30048194142097 * s2 + 2.37852549367555 * s3 + 5.72601298349589 * s4 + 5.81136524251346 * s5 + 
    5.04295470676121 * s6 + 4.72637144129453 * s7 + 6.48585358901299 * s8 + 7.08486987135187 * s9 + 
    10.1918783027373 * s10 + 8.89097869081273 * s11 + 0.694974979640055 * specn.
EXECUTE.

T-TEST PAIRS=yearp WITH predyearp2(PAIRED)
  /ES DISPLAY(TRUE) STANDARDIZER(SD)
  /CRITERIA=CI(.9500)
  /MISSING=ANALYSIS.

COMPUTE residual2=yearp - predyearp2.
COMPUTE sst2=(yearp - 33.2065111758989) ** 2.
COMPUTE sse2=(yearp - predyearp2) ** 2.
COMPUTE Rsq2=(194821.495480 - 20909.382135)/194821.495480.
EXECUTE.


COMPUTE predyearp3=41.5905500987453 -2.09229763212555 * agey + 6.11436632197306 * s1 + 
    3.54944991453919 * s2 + 3.41599588127503 * s3 + 5.41599588127547 * s4 + 6.86984706521256 * s5 + 
    5.46949585511912 * s6 + 7.46949585511931 * s7 + 6.98359348602279 * s8 + 10.5156446711822 * s9 + 
    10.023095447759 * s10 + 12.8635934860228 * s11 + 0.0814154651056942 * p1 + 1.59908896461152 * p2 +
    2.59908896461151 * p3 - 1.11845283167158 * p4 + 0.164005372045498 * p5 + 1.7906986997632 * p6 +
    1.8474329565042 * p7 + 0.60059114552623 * p8 + 0.0511412309870538 * p9 + 4.93250326955832 *  p11 +
    1.8404980382634 * p12 + 1.93847808298293 * p14 + 2.62895427345911 * p15 + 3.93847808298296 * p16 - 
    0.175888238989949 * p17 + 1.99999999999982 * p18 - 3.17588823899004 * p19 - 0.999999999999965 * p20 +
    1.00000000000014 * p22 - 0.0461488160624761 * p23 + 1.95385118393743 * p24.
 EXECUTE.   
    .
T-TEST PAIRS=yearp WITH predyearp3(PAIRED)
  /ES DISPLAY(TRUE) STANDARDIZER(SD)
  /CRITERIA=CI(.9500)
  /MISSING=ANALYSIS.

COMPUTE residual3=yearp - predyearp3.
COMPUTE sst3=(yearp - 33.1922141119221) ** 2.
COMPUTE sse3=(yearp - predyearp3) ** 2.
COMPUTE Rsq3=(194821.075426 - 22128.389006)/194821.075426.
EXECUTE.

RECODE specn (1.99999999999982=2).




