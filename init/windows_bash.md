1. shell F:\\msys2\\usr\\bin\\bash.exe ，根据 \usr\bin\msys-2.0.dll 确定根的位置，msys-2.0.dll模拟 /proc /dev
2. .opencode/opencode.json  →  "shell": "F:\\msys2\\usr\\bin\\bash.exe"

dsh:
```yaml
- id: pwsh-sandbox
  config:
    pwshPath: 'C:\Users\ig\.dsh\profiles\dsh-tui\bash_patch.exe'
```
+bash包装器
4. setx BASH_ENV '~/.bashenv'
```
export CHERE_INVOKING=1 # 不触发 cd /home/ig
export MSYSTEM=UCRT64
# export MSYSTEM=MSYS
export MSYS2_PATH_TYPE=inherit
. /etc/profile
. ~/.bash_profile
. ~/.bashrc
```
```
export CHERE_INVOKING=1
. /etc/profile
. ~/.bash_profile
. ~/.bashrc
```
AGENTS.md
```
本harness的 shell 工具已直接指向 MSYS2 的 bash，**不再经过 PowerShell**，写命令**一律用 bash 语法**
```
`C:\Users\xxx\AppData\Roaming\npm\node_modules\@deepseek-ai\dsh\node_modules\@deepseek-ai\dsh-tool-pwsh\lib\index.js`
pwshDescription

ctx.systemPrompt.section({
		name: "tool:pwsh",

<img width="3708" height="1398" alt="image" src="https://github.com/user-attachments/assets/382d6b40-79a9-4b3d-ab34-ca5579966c00" />


```c
/*
 * bash_patch.c - make DSH's pwsh-sandbox executor actually run bash.
 *
 * DSH invokes us with exactly this Windows argv (argv[0] is this exe):
 *
 *   argv[0] = bash_patch.exe
 *   argv[1] = -NoLogo
 *   argv[2] = -NoProfile
 *   argv[3] = -NonInteractive
 *   argv[4] = -Command
 *   argv[5] = ENCODING_PREAMBLE + 用户命令
 *
 * We take argv[5], remove the fixed PowerShell encoding preamble from its
 * start, and run the remainder as-is with:  bash.exe -c <remainder>
 *
 * Build (MSYS2 UCRT64 gcc):
 *   gcc -O2 -static -Wall -Wextra -municode -o bash_patch.exe bash_patch.c
 *
 * Change BASH_EXE to the MSYS2 bash.exe path on the new machine.
 * bash_patch.sh is NOT needed by this C version.
 */
#define WIN32_LEAN_AND_MEAN
#ifndef UNICODE
#define UNICODE
#endif
#ifndef _UNICODE
#define _UNICODE
#endif
#include <windows.h>
#include <stdio.h>
#include <stdlib.h>
#include <wchar.h>

#define BASH_EXE L"F:\\cygwin\\bin\\bash.exe"

/* Exactly the string dsh-pwsh-local prepends to every -Command payload
 * (ENCODING_PREAMBLE in dsh-pwsh-local/src/index.ts), including its last space. */
static const wchar_t PREAMBLE[] =
    L"[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false); "
    L"$OutputEncoding = [System.Text.UTF8Encoding]::new($false); ";

/*
 * Quote ONE argument so Windows will parse it back as exactly one argv
 * element. This is the usual CommandLineToArgvW / MSVC CRT rule:
 * wrap in double quotes, escape inner quotes, and double backslashes that
 * precede a quote or the closing quote.
 */
static wchar_t *quote_arg(const wchar_t *arg)
{
    size_t length = wcslen(arg);
    wchar_t *out = (wchar_t *)malloc((length * 2 + 3) * sizeof(wchar_t));
    wchar_t *dst;
    size_t backslashes = 0;
    const wchar_t *src;

    if (out == NULL)
        return NULL;

    dst = out;
    *dst++ = L'"';
    for (src = arg; *src != L'\0'; src++) {
        size_t i;
        if (*src == L'\\') {
            backslashes++;
        } else if (*src == L'"') {
            for (i = 0; i < backslashes * 2 + 1; i++) *dst++ = L'\\';
            *dst++ = L'"';
            backslashes = 0;
        } else {
            for (i = 0; i < backslashes; i++) *dst++ = L'\\';
            backslashes = 0;
            *dst++ = *src;
        }
    }
    {
        size_t i;
        for (i = 0; i < backslashes * 2; i++) *dst++ = L'\\';
    }
    *dst++ = L'"';
    *dst = L'\0';
    return out;
}

/* "arg0" "arg1" ... -> one Windows command line string. */
static wchar_t *build_command_line(wchar_t **args, int count)
{
    wchar_t **quoted = (wchar_t **)calloc((size_t)count, sizeof(wchar_t *));
    size_t total = 1;
    wchar_t *line;
    int i;

    if (quoted == NULL)
        return NULL;

    for (i = 0; i < count; i++) {
        quoted[i] = quote_arg(args[i]);
        if (quoted[i] == NULL) {
            for (int j = 0; j < i; j++) free(quoted[j]);
            free(quoted);
            return NULL;
        }
        total += wcslen(quoted[i]) + 1;
    }

    line = (wchar_t *)calloc(total, sizeof(wchar_t));
    if (line != NULL) {
        for (i = 0; i < count; i++) {
            if (i != 0) wcscat(line, L" ");
            wcscat(line, quoted[i]);
        }
    }

    for (i = 0; i < count; i++) free(quoted[i]);
    free(quoted);
    return line;
}

int wmain(int argc, wchar_t **argv)
{
    const wchar_t *payload;
    size_t preamble_len = wcslen(PREAMBLE);
    wchar_t *child_args[4];
    wchar_t *command_line;
    STARTUPINFOW startup;
    PROCESS_INFORMATION process;
    DWORD exit_code = 125;

    if (argc < 6 || wcscmp(argv[4], L"-Command") != 0) {
        fwprintf(stderr, L"bash_patch: unexpected argv (expected ... -Command <payload>)\n");
        return 64;
    }

    /* argv[5] = PowerShell encoding preamble + the DSH command string.
     * Remove only the fixed prefix; leave every other character untouched. */
    payload = argv[5];
    if (wcsncmp(payload, PREAMBLE, preamble_len) == 0)
        payload += preamble_len;

    /* This is all we need to run: bash.exe -c <payload>. */
    child_args[0] = (wchar_t *)BASH_EXE;
    child_args[1] = (wchar_t *)L"-c";
    child_args[2] = (wchar_t *)payload;
    child_args[3] = NULL;

    command_line = build_command_line(child_args, 3);
    if (command_line == NULL) {
        fwprintf(stderr, L"bash_patch: out of memory\n");
        return 125;
    }

    ZeroMemory(&startup, sizeof(startup));
    startup.cb = sizeof(startup);
    startup.dwFlags = STARTF_USESTDHANDLES;
    startup.hStdInput = GetStdHandle(STD_INPUT_HANDLE);
    startup.hStdOutput = GetStdHandle(STD_OUTPUT_HANDLE);
    startup.hStdError = GetStdHandle(STD_ERROR_HANDLE);

    if (!CreateProcessW(BASH_EXE, command_line, NULL, NULL, TRUE, 0,
                        NULL, NULL, &startup, &process)) {
        fwprintf(stderr, L"bash_patch: CreateProcessW failed (win32 error %lu)\n",
                 (unsigned long)GetLastError());
        exit_code = 126;
    } else {
        WaitForSingleObject(process.hProcess, INFINITE);
        if (!GetExitCodeProcess(process.hProcess, &exit_code))
            exit_code = 125;
        CloseHandle(process.hThread);
        CloseHandle(process.hProcess);
    }

    free(command_line);
    return (int)exit_code;
}
```


```bash
cat > ~/.bashenv << EOF
export CHERE_INVOKING=1
. /etc/profile
. ~/.bash_profile
. ~/.bashrc
EOF

home="$(cygpath -u "$USERPROFILE")"
dsh_dir="${home}/AppData/Roaming/npm/node_modules/@deepseek-ai/dsh/node_modules/@deepseek-ai/"

x86_64-w64-mingw32-clang -O2 -Wall -municode ~/winbash.c -o "$home/.dsh/winbash.exe" -static

vim "$home"/.dsh/cordis.patch.yml
- id: pwsh-sandbox ++
  config:
    pwshPath: 'C:\Users\ig\.dsh\winbash.exe'

cat >> "$home"/.dsh/AGENTS.md <<EOF
- 本harness的bash工具由cygwin提供（F:\\cygwin）：命令用bash语法，但workdir参数（若填）路径用windows格式；默认PATH中的python是cygwin原生应用，nodejs及其软件包是windows原生应用，使用需注意路径格式
EOF

sed -i 's/cygdrive binary,posix=0,user/cygdrive binary,posix=0,noacl,user/g' /etc/fstab

setx BASH_ENV '~/.bashenv'
```

