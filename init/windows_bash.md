1. shell F:\\msys2\\usr\\bin\\bash.exe ，根据 \usr\bin\msys-2.0.dll 确定根的位置，msys-2.0.dll模拟 /proc /dev
2. .opencode/opencode.json  →  "shell": "F:\\msys2\\usr\\bin\\bash.exe"

dsh:
```yaml
- id: pwsh-sandbox
  config:
    pwshPath: 'C:\Users\ig\.dsh\profiles\dsh-tui\bash_patch.exe'
```
+bash包装器
4. setx BASH_ENV=/home/ig/.bashenv
```
export CHERE_INVOKING=1 # 不触发 cd /home/ig
export MSYSTEM=UCRT64
export MSYS2_PATH_TYPE=inherit
. /etc/profile
```
AGENTS.md
```
本harness的 shell 工具已直接指向 MSYS2 的 bash，**不再经过 PowerShell**，写命令**一律用 bash 语法**
```
`C:\Users\xxx\AppData\Roaming\npm\node_modules\@deepseek-ai\dsh\node_modules\@deepseek-ai\dsh-tool-pwsh\lib\index.js`
pwshDescription

ctx.systemPrompt.section({
		name: "tool:pwsh",

    <img width="3708" height="1398" alt="image" src="https://github.com/user-attachments/assets/a9d4f0f6-a139-49b3-afe4-2490e7de7168" />

