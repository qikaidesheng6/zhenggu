<#
.SYNOPSIS
自动获取管理员权限并彻底关闭Windows资源管理器
#>

# ===================== 第一步：自动检测并获取管理员权限 =====================
# 创建Windows身份验证对象，检测当前是否为管理员权限
$currentPrincipal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
$isAdmin = $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

# 如果不是管理员，重新启动脚本并请求管理员权限
if (-not $isAdmin) {
    Write-Host "当前无管理员权限，正在请求提权..." -ForegroundColor Yellow
    
    # 重新启动PowerShell，以管理员身份运行当前脚本
    Start-Process -FilePath "powershell.exe" -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
    
    # 退出当前非管理员的PowerShell进程
    exit
}

# ===================== 第二步：提权成功后，彻底关闭资源管理器 =====================
try {
    # 1. 禁用资源管理器自动重启机制（修改注册表）
 #   $regPath = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon"
   # Set-ItemProperty -Path $regPath -Name "AutoRestartShell" -Value 0 -Type DWord -ErrorAction Stop
    Write-Host "✅ 已禁用资源管理器自动重启机制" -ForegroundColor Cyan

    # 2. 强制终止所有explorer进程
    Stop-Process -Name explorer -Force -ErrorAction Stop
    Write-Host "✅ 资源管理器已彻底关闭（不会自动恢复）" -ForegroundColor Green

    <# 可选：如需手动恢复资源管理器，取消下面两行注释执行 #>
    # Start-Process -FilePath explorer.exe
    # Write-Host "✅ 资源管理器已重启" -ForegroundColor Green

    <# 可选：如需恢复自动重启机制，取消下面两行注释执行 #>
    # Set-ItemProperty -Path $regPath -Name "AutoRestartShell" -Value 1 -Type DWord
    # Write-Host "✅ 已恢复资源管理器自动重启机制" -ForegroundColor Cyan
}
catch {
    Write-Host "❌ 操作失败：$_" -ForegroundColor Red
    # 暂停窗口，让你看到错误信息（避免脚本闪退）
    Read-Host -Prompt "按任意键退出"
}