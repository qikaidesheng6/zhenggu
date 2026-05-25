<#
.SYNOPSIS
    生成多个弹出弹窗的整蛊 PowerShell 脚本

.DESCRIPTION
    该脚本使用 WScript.Shell 的 Popup 方法生成多个消息弹窗，支持自定义弹窗数量、间隔时间、随机内容和超时时间，可作为整蛊工具使用。

.PARAMETER Message
    弹窗显示的消息内容（如果启用随机模式则忽略）

.PARAMETER Title
    弹窗的标题栏文本（如果启用随机模式则忽略）

.PARAMETER Count
    弹窗的数量，默认为 10

.PARAMETER Interval
    每个弹窗之间的间隔时间（秒），默认为 1

.PARAMETER Buttons
    弹窗显示的按钮组合，默认为 0（确定按钮）
    0: 确定按钮
    1: 确定 + 取消按钮
    2: 终止 + 重试 + 忽略按钮
    3: 是 + 否 + 取消按钮
    4: 是 + 否按钮
    5: 重试 + 取消按钮

.PARAMETER Icon
    弹窗显示的图标，默认为 0（无图标）
    0: 无图标
    16: 错误图标
    32: 警告图标
    48: 信息图标
    64: 询问图标

.PARAMETER Timeout
    单个弹窗自动关闭的超时时间（秒），默认为 0（不自动关闭）

.PARAMETER Random
    启用随机模式，弹窗内容和标题将从预设列表中随机选择

.PARAMETER Quiet
    静默模式，不显示控制台输出

.EXAMPLE
    # 显示 10 个默认弹窗，间隔 1 秒
    .\3.PS1 -Message "你被整蛊了！" -Title "警告"

.EXAMPLE
    # 显示 20 个随机内容的弹窗，间隔 0.5 秒，使用静默模式
    .\3.PS1 -Count 20 -Interval 0.5 -Random -Quiet

.EXAMPLE
    # 显示 5 个带有错误图标的弹窗，每个弹窗 5 秒后自动关闭
    .\3.PS1 -Message "系统错误" -Title "错误" -Count 5 -Icon 16 -Timeout 5

.NOTES
    退出码：
    0: 成功
    1: 文件缺失
    2: 参数错误
    3: 访问被拒绝

    弹窗返回值：
    1: 确定
    2: 取消
    3: 终止
    4: 重试
    5: 忽略
    6: 是
    7: 否

    整蛊提示：
    - 使用 -Random 参数可增加弹窗内容的随机性
    - 减小 -Interval 值可加快弹窗出现速度
    - 增加 -Count 值可延长整蛊时间
#>

param(
    [Parameter(HelpMessage="弹窗显示的消息内容（如果启用随机模式则忽略）")]
    [string]$Message = '你被整蛊了！'
    ,
    [Parameter(HelpMessage="弹窗的标题栏文本（如果启用随机模式则忽略）")]
    [string]$Title = '警告'
    ,
    [Parameter(HelpMessage="弹窗的数量")]
    [ValidateRange(1, 1000)]
    [int]$Count = 10
    ,
    [Parameter(HelpMessage="每个弹窗之间的间隔时间（秒）")]
    [ValidateRange(0.1, 10)]
    [double]$Interval = 1
    ,
    [Parameter(HelpMessage="弹窗显示的按钮组合")]
    [ValidateSet(0, 1, 2, 3, 4, 5)]
    [int]$Buttons = 0
    ,
    [Parameter(HelpMessage="弹窗显示的图标")]
    [ValidateSet(0, 16, 32, 48, 64)]
    [int]$Icon = 0
    ,
    [Parameter(HelpMessage="单个弹窗自动关闭的超时时间（秒）")]
    [ValidateRange(0, 3600)]
    [int]$Timeout = 0
    ,
    [Parameter(HelpMessage="启用随机模式，弹窗内容和标题将从预设列表中随机选择")]
    [switch]$Random
    ,
    [Parameter(HelpMessage="静默模式，不显示控制台输出")]
    [switch]$Quiet
)

try {
    # 预设随机消息和标题列表
    $randomMessages = @(
        "你被整蛊了！",
        "系统错误，请联系管理员",
        "电脑即将重启...",
        "病毒检测到！",
        "内存不足，请关闭程序",
        "网络连接中断",
        "文件损坏，需要修复",
        "密码错误，请重新输入",
        "系统更新中...",
        "硬盘空间不足",
        "请插入USB设备",
        "软件需要激活",
        "防火墙已关闭",
        "远程连接已建立",
        "摄像头已启用"
    )
    
    $randomTitles = @(
        "警告",
        "错误",
        "系统通知",
        "重要信息",
        "紧急情况",
        "提示",
        "确认",
        "问题",
        "通知",
        "警报"
    )
    
    # 显示开始信息（非静默模式）
    if (-not $Quiet) {
        Write-Host "开始生成 $Count 个弹窗，间隔 $Interval 秒" -ForegroundColor Yellow
    }
    
    # 循环生成弹窗
    for ($i = 1; $i -le $Count; $i++) {
        # 确定当前弹窗的内容和标题
        if ($Random) {
            $currentMessage = $randomMessages | Get-Random
            $currentTitle = $randomTitles | Get-Random
        } else {
            $currentMessage = $Message
            $currentTitle = $Title
        }
        
        # 清理输入以防止注入
        $cleanMessage = $currentMessage -replace '[<>&"|]', ''
        $cleanTitle = $currentTitle -replace '[<>&"|]', ''
        
        # 创建 WScript.Shell 对象
        $wshell = New-Object -ComObject WScript.Shell -ErrorAction Stop
        
        # 显示弹窗并获取返回值
        $result = $wshell.Popup($cleanMessage, $Timeout, "$cleanTitle ($i/$Count)", $Buttons + $Icon)
        
        # 显示当前进度（非静默模式）
        if (-not $Quiet) {
            Write-Host "已生成第 $i 个弹窗，返回值: $result" -ForegroundColor Green
        }
        
        # 等待指定间隔时间（最后一个弹窗不需要等待）
        if ($i -lt $Count) {
            Start-Sleep -Seconds $Interval
        }
    }
    
    # 显示完成信息（非静默模式）
    if (-not $Quiet) {
        Write-Host "所有弹窗已生成完成" -ForegroundColor Green
    }
    
    # 返回成功退出码
    exit 0
}
catch [System.IO.IOException] {
    if (-not $Quiet) {
        Write-Host "错误: 文件操作失败 - $($_.Exception.Message)" -ForegroundColor Red
    }
    exit 1
}
catch [System.UnauthorizedAccessException] {
    if (-not $Quiet) {
        Write-Host "错误: 访问被拒绝 - $($_.Exception.Message)" -ForegroundColor Red
    }
    exit 3
}
catch {
    if (-not $Quiet) {
        Write-Host "错误: $($_.Exception.Message)" -ForegroundColor Red
    }
    exit 2
}
