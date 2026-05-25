<#
.SYNOPSIS
将ps1脚本配置为「定时自动执行」（每天8:00运行）并支持复制自身到另一个位置运行

.DESCRIPTION
该脚本具有以下功能：
1. 检测并获取管理员权限
2. 配置自身为每天8:00自动运行的定时任务
3. 可选择复制自身到指定位置并在新位置运行

.PARAMETER TargetPath
指定复制脚本到的目标位置（可选）

.EXAMPLE
# 仅配置定时任务
.\8.ps1

.EXAMPLE
# 配置定时任务并复制到D盘根目录运行
.\8.ps1 -TargetPath "D:\backup_script.ps1"

.NOTES
- 退出码：0=成功，1=文件操作失败，2=参数错误
#>

param(
    [Parameter(Mandatory=$false, HelpMessage="指定复制脚本到的目标位置")]
    [string]$TargetPath
)

# 检测管理员权限
$currentPrincipal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Start-Process powershell.exe "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`" -TargetPath `"$TargetPath`"" -Verb RunAs
    exit
}

# 定义参数（按需修改）
$scriptPath = $PSCommandPath  # 当前脚本路径
$taskName = "AutoRunMyScriptTask"  # 任务名称（自定义）
$triggerTime = "08:00"  # 每天执行时间（24小时制）

try {
    # 1. 创建触发器：每天指定时间执行
    $trigger = New-ScheduledTaskTrigger -Daily -At $triggerTime
    
    # 2. 创建执行动作：运行PowerShell并执行脚本
    $action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-NoProfile -ExecutionPolicy Bypass -File `"$scriptPath`""
    
    # 3. 设置任务权限：最高权限运行，不登录也执行
    $principal = New-ScheduledTaskPrincipal -UserId "SYSTEM" -LogonType ServiceAccount -RunLevel Highest
    
    # 4. 注册任务到系统
    Register-ScheduledTask -TaskName $taskName -Trigger $trigger -Action $action -Principal $principal -Force -ErrorAction Stop
    
    Write-Host "✅ 定时任务创建成功！" -ForegroundColor Green
    Write-Host "📌 任务名称：$taskName | 执行时间：每天$triggerTime | 脚本路径：$scriptPath" -ForegroundColor Cyan
    Write-Host "🔧 管理任务：按下Win+S输入「任务计划程序」可查看/修改/删除" -ForegroundColor Cyan
    
    # 5. 如果指定了目标路径，复制自身到目标位置并运行
    if ($TargetPath) {
        Write-Host "📋 正在复制脚本到目标位置：$TargetPath" -ForegroundColor Yellow
        
        # 确保目标目录存在
        $targetDir = Split-Path -Path $TargetPath -Parent
        if (-not (Test-Path -Path $targetDir)) {
            New-Item -ItemType Directory -Path $targetDir -Force -ErrorAction Stop
        }
        
        # 复制脚本到目标位置
        Copy-Item -Path $scriptPath -Destination $TargetPath -Force -ErrorAction Stop
        Write-Host "✅ 脚本复制成功！" -ForegroundColor Green
        
        # 在新位置运行脚本
        Write-Host "🚀 正在在新位置运行脚本..." -ForegroundColor Yellow
        Start-Process powershell.exe "-NoProfile -ExecutionPolicy Bypass -File `"$TargetPath`"" -Verb RunAs
        Write-Host "✅ 脚本已在新位置启动运行！" -ForegroundColor Green
    }
}
catch {
    Write-Host "❌ 操作失败：$_" -ForegroundColor Red
    exit 1
}

<# 可选：删除定时任务 #>
# Unregister-ScheduledTask -TaskName $taskName -Confirm:$false -ErrorAction SilentlyContinue
# Write-Host "已删除定时任务：$taskName" -ForegroundColor Yellow
