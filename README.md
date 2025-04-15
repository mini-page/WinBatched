# 🚀 WinBatched – Windows Batch Scripts Toolkit

<div align="center">

![CMD](https://img.shields.io/badge/CMD-black?style=for-the-badge&logo=windows-terminal&logoColor=white)
![PowerShell](https://img.shields.io/badge/PowerShell-5391FE?style=for-the-badge&logo=powershell&logoColor=white)
![Batch](https://img.shields.io/badge/Batch-4D4D4D?style=for-the-badge&logo=windows&logoColor=white)

[![GitHub stars](https://img.shields.io/github/stars/yourusername/WinBatched?style=social)](https://github.com/yourusername/WinBatched/stargazers)
[![GitHub forks](https://img.shields.io/github/forks/yourusername/WinBatched?style=social)](https://github.com/yourusername/WinBatched/network/members)
[![GitHub issues](https://img.shields.io/github/issues/yourusername/WinBatched)](https://github.com/yourusername/WinBatched/issues)
[![License](https://img.shields.io/github/license/yourusername/WinBatched)](https://github.com/yourusername/WinBatched/blob/main/LICENSE)

A curated collection of useful and beginner-friendly Windows `.bat` scripts to automate common tasks. Perfect for system admins, power users, and anyone looking to make Windows life easier.

<img src="/api/placeholder/800/400" alt="WinBatched Banner" />

</div>

## 🧰 What's Inside?

<table>
  <tr>
    <th>Category</th>
    <th>Description</th>
    <th>Popular Scripts</th>
  </tr>
  <tr>
    <td><code>cleanup</code></td>
    <td>Scripts to remove temporary files, free up space, etc.</td>
    <td>
      • disk-cleanup.bat<br>
      • temp-file-nuker.bat<br>
      • log-file-cleanup.bat
    </td>
  </tr>
  <tr>
    <td><code>networking</code></td>
    <td>Check internet connectivity, IP info, manage Wi-Fi, etc.</td>
    <td>
      • wifi-password-manager.bat<br>
      • connection-tester.bat<br>
      • ip-config-viewer.bat
    </td>
  </tr>
  <tr>
    <td><code>system</code></td>
    <td>Display system specs and other diagnostics</td>
    <td>
      • sys-info-reporter.bat<br>
      • drivers-backup.bat<br>
      • scheduled-restart.bat
    </td>
  </tr>
  <tr>
    <td><code>user-management</code></td>
    <td>Scripts for managing users locally</td>
    <td>
      • bulk-user-creator.bat<br>
      • password-reset.bat<br>
      • account-auditor.bat
    </td>
  </tr>
  <tr>
    <td><code>utils</code></td>
    <td>Utility helpers for various tasks</td>
    <td>
      • elevate-to-admin.bat<br>
      • file-renamer.bat<br>
      • folder-sync.bat
    </td>
  </tr>
</table>

## 🚀 Quick Start

1. **Clone the repo**
   ```bash
   git clone https://github.com/yourusername/WinBatched.git
   cd WinBatched
   ```

2. **Run a script**
   - Double-click the `.bat` file, or...
   - Right-click > "Run as administrator" (for scripts that require elevated privileges)
   - From command line: `.\path\to\script.bat`

3. **Create a shortcut**
   - Right-click script > Send to > Desktop (create shortcut)
   - Add to your StartUp folder to run on boot

## 📜 Sample Scripts

Here are a few highlights with examples:

### ✅ Test Internet Connection
```bat
@echo off
echo ===================================
echo    INTERNET CONNECTION CHECKER
echo ===================================
echo.
echo Testing connection to Google DNS...
ping -n 4 8.8.8.8 | find "TTL="
if %errorlevel% == 0 (
    echo [SUCCESS] Internet connection is working!
) else (
    echo [FAILED] No internet connection detected.
)
pause
```

### 🗑️ Clear Temporary Files
```bat
@echo off
echo ===================================
echo       TEMP FILE CLEANER
echo ===================================
echo.
echo Cleaning Windows temp files...
del /q /f /s %TEMP%\*
echo Cleaning user temp files...
del /q /f /s %USERPROFILE%\AppData\Local\Temp\*
echo.
echo Temporary files cleaned successfully!
pause
```

### 🛡️ Run As Admin
```bat
@echo off
:: Check for admin rights
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Requesting administrative privileges...
    powershell -Command "Start-Process '%~f0' -Verb runAs"
    exit /b
)
echo You are now running with administrative privileges!
pause
```

## 🔄 Common Use Cases

- **System Maintenance**: Schedule cleanup scripts to run weekly
- **Network Troubleshooting**: Quickly diagnose connectivity issues
- **Deployment**: Set up new Windows machines with standard configurations
- **Automation**: Create task sequences for repetitive administrative tasks
- **User Support**: Create simple menus for non-technical users to run complex tasks

## 🛡️ Admin Rights

Some scripts (like creating users or cleaning system files) require **Administrator privileges**. 

<div align="center">
<img src="/api/placeholder/600/300" alt="Admin elevation prompt" />
</div>

Look for these indicators:
- 🔒 Script comment header saying "Requires admin rights"
- Use `utils/elevate-to-admin.bat` to auto-prompt for elevation
- Scripts that modify system files or registry

## 📚 Best Practices

- **Always** create a backup before using destructive scripts
- Test scripts in a controlled environment before running in production
- Add comments to explain what each section does
- Use `@echo off` to make output cleaner
- Add `pause` at the end of scripts to see results before the window closes

## 🤝 Contributing

Pull requests are welcome! If you have a handy batch script or improvement to share:

1. Fork the repo
2. Add your script under the right folder
3. Include a header comment explaining what it does
4. Test your script thoroughly
5. Open a PR with a short description

## 📋 Script Guidelines

All scripts should:
- Have clear, descriptive filenames
- Include comments explaining their purpose and usage
- Handle errors gracefully
- Provide user feedback during execution
- Be tested on multiple Windows versions when possible

## 📝 License

MIT License — free to use, modify, and distribute.

## 💬 Support

- **Report Issues**: Use the GitHub issue tracker
- **Questions**: Open a discussion thread
- **Feature Requests**: Submit with the "enhancement" tag

## 🌟 Credits

Crafted with care for all Windows tinkerers ❤️

<div align="center">
<img src="/api/placeholder/800/200" alt="Windows Command Line Banner" />

**Made with the power of batch scripting!**
</div>
