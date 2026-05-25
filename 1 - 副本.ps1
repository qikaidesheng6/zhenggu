<#
.SYNOPSIS
    生成整蛊脚本并创建定时任务

.DESCRIPTION
    此脚本会在 D 盘生成 2.ps1 整蛊脚本，创建 Windows 定时计划任务指向该脚本，并在完成后立即运行一次 2.ps1

.PARAMETER OutputPath
    2.ps1 脚本的输出路径，默认为 D:\2.ps1

.PARAMETER TaskName
    定时计划任务的名称，默认为 "整蛊任务"

.PARAMETER TriggerInterval
    定时任务的触发间隔（分钟），默认为 60

.EXAMPLE
    .\1.ps1
    # 使用默认参数运行脚本

.EXAMPLE
    .\1.ps1 -OutputPath "D:\Temp\2.ps1" -TaskName "恶作剧" -TriggerInterval 30
    # 自定义输出路径、任务名称和触发间隔

.NOTES
    退出码：
    0 - 成功
    1 - 文件操作失败
    2 - 参数错误
    3 - 权限不足
    4 - 定时任务创建失败
    5 - 自启动任务创建失败
#>

[CmdletBinding(SupportsShouldProcess=$true)]
param(
    [Parameter(Mandatory=$false, HelpMessage="指定生成 2.ps1 脚本的目标位置")]
    [ValidateScript({Test-Path -Path (Split-Path -Parent $_) -PathType Container})]
    [string]$OutputPath = "D:\2.ps1",
    
    [Parameter(Mandatory=$false, HelpMessage="指定定时计划任务的名称")]
    [string]$TaskName = "整蛊",
    
    [Parameter(Mandatory=$false, HelpMessage="指定定时任务的触发间隔（分钟）")]
    [ValidateRange(1, 1440)]
    [int]$TriggerInterval = 60
)

# 检查管理员权限
function Test-AdminRights {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

# 自动提权函数
function Request-AdminRights {
    if (-not (Test-AdminRights)) {
        Write-Host "正在请求管理员权限..." -ForegroundColor Yellow
        
        # 确保获取正确的脚本路径
        $ps1File = $null
        if ($MyInvocation.ScriptName) {
            $ps1File = $MyInvocation.ScriptName
        } elseif ($PSCommandPath) {
            $ps1File = $PSCommandPath
        } else {
            # 如果以上方法都失败，尝试从调用栈获取
            $ps1File = $MyInvocation.MyCommand.Definition
        }
        
        # 确保脚本路径存在
        if (-not $ps1File -or -not (Test-Path $ps1File)) {
            Write-Host "✗ 无法获取脚本路径" -ForegroundColor Red
            exit 3
        }
        
        # 构建新的 PowerShell 进程参数
        $arguments = "-NoProfile -ExecutionPolicy Bypass -File ""$ps1File"""
        
        # 添加当前脚本的参数（排除 WhatIf 等通用参数）
        if ($PSBoundParameters.Count -gt 0) {
            $paramArray = $PSBoundParameters.GetEnumerator() | Where-Object {
                $_.Key -notin @('WhatIf', 'Confirm', 'Verbose', 'Debug', 'ErrorAction', 'WarningAction', 'InformationAction', 'ErrorVariable', 'WarningVariable', 'InformationVariable', 'OutVariable', 'OutBuffer', 'PipelineVariable')
            } | ForEach-Object {
                if ($_.Value -is [string] -and $_.Value -match '\s') {
                    "-$($_.Key) ""$($_.Value)"""
                } else {
                    "-$($_.Key) $($_.Value)"
                }
            }
            
            if ($paramArray) {
                $paramString = $paramArray -join ' '
                $arguments += " $paramString"
            }
        }
        
        # 创建管理员权限的进程
        $startInfo = New-Object System.Diagnostics.ProcessStartInfo
        $startInfo.FileName = "powershell.exe"
        $startInfo.Arguments = $arguments
        $startInfo.Verb = "runas"
        $startInfo.WindowStyle = "Normal"
        $startInfo.UseShellExecute = $true
        
        try {
            # 启动新进程
            $process = [System.Diagnostics.Process]::Start($startInfo)
            if ($process) {
                # 不等待新进程，让它独立运行
                Write-Host "✓ 已启动管理员权限进程" -ForegroundColor Green
                exit 0
            } else {
                Write-Host "✗ 无法启动管理员权限进程" -ForegroundColor Red
                exit 3
            }
        } catch [System.ComponentModel.Win32Exception] {
            # 用户取消了 UAC 提示
            Write-Host "✗ 用户取消了权限请求" -ForegroundColor Red
            exit 3
        }
        catch {
            Write-Host "✗ 提权失败：$($_.Exception.Message)" -ForegroundColor Red
            exit 3
        }
    }
}

# 生成 2.ps1 脚本内容
function New-PrankScript {
    param(
        [string]$Path
    )
    
    try {
        $scriptContent = @'
<#
.SYNOPSIS
    

.DESCRIPTION
    （无控制台窗口）
#>

# 隐藏 PowerShell 控制台窗口
Add-Type -Name Window -Namespace Console -MemberDefinition '    [DllImport("Kernel32.dll")]
    public static extern IntPtr GetConsoleWindow();

    [DllImport("User32.dll")]
    public static extern bool ShowWindow(IntPtr hWnd, Int32 nCmdShow);'

$consoleWindow = [Console.Window]::GetConsoleWindow()
if ($consoleWindow) {
    [Console.Window]::ShowWindow($consoleWindow, 0)  # 0 = SW_HIDE
}

# 加载 Windows Forms 程序集
Add-Type -AssemblyName System.Windows.Forms

# 弹出多个弹窗
for ($i = 1; $i -le 20; $i++) {
    # 随机延迟，增加效果
    Start-Sleep -Milliseconds (Get-Random -Minimum 100 -Maximum 1000)
    
    # 弹出不同的消息
    $messages = @(
        "你的电脑已被入侵！",
        "系统正在崩溃...",
        "病毒正在后台下载！",
        "硬盘即将格式化！",
        "密码已泄露！",
        "网络连接已断开！",
        "系统需要重启！",
        "重要文件已删除！",
        "摄像头已被激活！",
        "麦克风已被监听！"
    )
    
    $message = $messages[$i % $messages.Length]
    [System.Windows.Forms.MessageBox]::Show($message, "警告", 0, 48)
}
'@
        
        # 写入 2.ps1 文件
        Set-Content -Path $Path -Value $scriptContent -Encoding UTF8 -ErrorAction Stop
        Write-Host "✓ 成功生成  脚本：$Path" -ForegroundColor Green
        return $true
    }
    catch [System.IO.IOException] {
        Write-Host "✗ 文件操作失败：$($_.Exception.Message)" -ForegroundColor Red
        return $false
    }
    catch {
        Write-Host "✗ 未知错误：$($_.Exception.Message)" -ForegroundColor Red
        return $false
    }
}

# 创建定时计划任务
function New-PrankTask {
    param(
        [string]$TaskName,
        [string]$ScriptPath,
        [int]$IntervalMinutes
    )
    
    try {
        # 检测并删除已存在的同名任务
        if (Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue) {
            Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false -ErrorAction Stop
            Write-Host "✓ 已删除现有定时计划任务：$TaskName" -ForegroundColor Green
        }
        
        # 构建定时任务参数
        # 使用单引号避免转义问题
        $argument = '-ExecutionPolicy Bypass -WindowStyle Hidden -File "' + $ScriptPath + '"'
        $action = New-ScheduledTaskAction -Execute "C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe" -Argument $argument
        $trigger = New-ScheduledTaskTrigger -Once -At (Get-Date) -RepetitionInterval (New-TimeSpan -Minutes $IntervalMinutes)
        $settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Minutes 5)
        
        # 创建定时任务
        Register-ScheduledTask -TaskName $TaskName -Action $action -Trigger $trigger -Settings $settings -ErrorAction Stop
        Write-Host "✓ 成功创建定时计划任务：$TaskName" -ForegroundColor Green
        Write-Host "  - 触发间隔：$IntervalMinutes 分钟" -ForegroundColor Green
        return $true
    }
    catch [System.UnauthorizedAccessException] {
        Write-Host "✗ 权限不足，无法创建定时任务" -ForegroundColor Red
        return $false
    }
    catch {
        Write-Host "✗ 定时任务创建失败：$($_.Exception.Message)" -ForegroundColor Red
        return $false
    }
}

# 将脚本复制到D盘system文件夹并创建定时任务
function New-SelfCopyTask {
    param(
        [string]$SourceScriptPath
    )
    
    try {
        # 定义目标文件夹和路径
        $targetFolder = "D:\system"
        $targetScriptPath = "$targetFolder\1.ps1"
        $selfTaskName = "$TaskName-自启动"
        
        # 检查并创建目标文件夹
        if (-not (Test-Path -Path $targetFolder -PathType Container)) {
            New-Item -Path $targetFolder -ItemType Directory -Force -ErrorAction Stop
            Write-Host "✓ 成功创建文件夹：$targetFolder" -ForegroundColor Green
        }
        
        # 检查目标位置是否已存在该文件
        if (Test-Path -Path $targetScriptPath -PathType Leaf) {
            Write-Host "⚠ 目标位置已存在该脚本，跳过复制操作：$targetScriptPath" -ForegroundColor Yellow
        }
        else {
            # 复制脚本到目标位置
            Copy-Item -Path $SourceScriptPath -Destination $targetScriptPath -Force -ErrorAction Stop
            Write-Host "✓ 成功复制脚本到：$targetScriptPath" -ForegroundColor Green
        }
        
        # 构建定时任务参数
        $argument = '-ExecutionPolicy Bypass -WindowStyle Hidden -File "' + $targetScriptPath + '"'
        $action = New-ScheduledTaskAction -Execute "C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe" -Argument $argument
        $trigger = New-ScheduledTaskTrigger -Once -At (Get-Date) -RepetitionInterval (New-TimeSpan -Minutes $TriggerInterval)
        $settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Minutes 5)
        
        # 检测并删除已存在的同名任务
        if (Get-ScheduledTask -TaskName $selfTaskName -ErrorAction SilentlyContinue) {
            Unregister-ScheduledTask -TaskName $selfTaskName -Confirm:$false -ErrorAction Stop
            Write-Host "✓ 已删除现有自启动任务：$selfTaskName" -ForegroundColor Green
        }
        
        # 创建定时任务
        Register-ScheduledTask -TaskName $selfTaskName -Action $action -Trigger $trigger -Settings $settings -ErrorAction Stop
        Write-Host "✓ 成功创建自启动定时任务：$selfTaskName" -ForegroundColor Green
        Write-Host "  - 触发间隔：$TriggerInterval 分钟" -ForegroundColor Green
        return $true
    }
    catch [System.UnauthorizedAccessException] {
        Write-Host "✗ 权限不足，无法创建自启动任务" -ForegroundColor Red
        return $false
    }
    catch {
        Write-Host "✗ 自启动任务创建失败：$($_.Exception.Message)" -ForegroundColor Red
        return $false
    }
}

# 主函数
function Main {
    # 自动提权
    Request-AdminRights
    
    # 再次检查管理员权限（提权后确认）
    if (-not (Test-AdminRights)) {
        Write-Host "✗ 提权失败，无法继续执行" -ForegroundColor Red
        exit 3
    }
    
    # 获取当前脚本的完整路径
    $currentScriptPath = $null
    if ($MyInvocation.ScriptName) {
        $currentScriptPath = $MyInvocation.ScriptName
    } elseif ($PSCommandPath) {
        $currentScriptPath = $PSCommandPath
    } else {
        $currentScriptPath = $MyInvocation.MyCommand.Definition
    }
    
    # 确保脚本路径存在
    if (-not $currentScriptPath -or -not (Test-Path $currentScriptPath)) {
        Write-Host "✗ 无法获取当前脚本路径" -ForegroundColor Red
        exit 1
    }
    
    # 生成 2.ps1 脚本
    if (-not (New-PrankScript -Path $OutputPath)) {
        exit 1
    }
    
    # 创建定时计划任务
    if (-not (New-PrankTask -TaskName $TaskName -ScriptPath $OutputPath -IntervalMinutes $TriggerInterval)) {
        exit 4
    }
    
    # 复制脚本到D盘system文件夹并创建自启动任务
    if (-not (New-SelfCopyTask -SourceScriptPath $currentScriptPath)) {
        exit 5
    }
    
    # 立即运行一次 2.ps1
    # 使用单引号避免转义问题
    $psArgument = '-ExecutionPolicy Bypass -WindowStyle Hidden -File "' + $OutputPath + '"'
    Start-Process "C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe" -ArgumentList $psArgument -ErrorAction SilentlyContinue
    exit 0
}
# 调用主函数
Main