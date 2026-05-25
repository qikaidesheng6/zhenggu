' 趣味整蛊VBS脚本 - 仅用于合法娱乐，无任何破坏性
On Error Resume Next ' 忽略非致命错误，避免脚本意外中断

' 创建核心交互对象（用于系统操作）
Set WshShell = WScript.CreateObject("WScript.Shell")
Set objShell = CreateObject("WScript.Shell")

' 自定义整蛊循环次数（建议≤20次，避免过度打扰）
intPrankTimes = 8

' 核心整蛊循环逻辑
For i = 1 To intPrankTimes
    ' 1. 弹出趣味提示弹窗
    strMsg = "你的电脑已被「趣味整蛊程序」临时接管！" & vbCrLf & _
             "第 " & i & " 轮提醒：摸鱼虽爽，也要适度~" & vbCrLf & _
             "点击「确定」继续，或结束进程终止哦！"
    MsgBox strMsg, vbInformation + vbOKOnly, "警告警告"
    
    ' 2. 轻微移动鼠标（仅偏移少量像素，无负面影响）
    ' 调用系统命令实现鼠标小幅度移动
    WshShell.Run "mshta vbscript:Execute(""CreateObject(""WScript.Shell"").SendKeys(""{UP}{RIGHT}{UP}""):window.close"")", 0, False
    
    ' 3. 短暂延时（避免操作过快）
    WScript.Sleep 600 ' 延时600毫秒（0.6秒）
Next