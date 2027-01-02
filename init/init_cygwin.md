```powershell
# -n ： 不创建 开始菜单和 桌面快捷方式
# -q ：命令行安装
# -B : 不查管理员
# --no-write-registry：不安装注册表：影响后续gui管理
# -O : 只用 -s 的镜像列表

F:\xiazai\setup-x86_64.exe -t -q -n -O -s https://mirrors.tuna.tsinghua.edu.cn/sourceware/cygwin/ -R F:\cygwin -l F:\cygwin\setup-cache -P git,file,openssh,ca-certificates,vim,tar,gzip,xz,bzip2,diffutils,xxd,gdb,util-linux,gawk,tmux,less,zstd,wget,curl,rpm,cpio,ping,bind-utils,make,patch,nano,zip,unzip,sshpass,ninja,autoconf,automake,cmake,git-email,perl-MailTools,perl-Authen-SASL,e2fsprogs,p7zip,screen,python3-xlrd,python3-pandas,python3-zstandard,jq,clang,gcc-g++,gcc-core,netcat,mingw64-x86_64-gcc-core,mingw64-x86_64-gcc-g++,mingw64-x86_64-clang

# 安装下面 pip3 的依赖
F:\xiazai\setup-x86_64.exe -t -q -n -O -s https://mirrors.tuna.tsinghua.edu.cn/sourceware/cygwin/ -R F:\cygwin -l F:\cygwin\setup-cache -P python3-pip,python3-lxml,python3-imaging
```

```bash
pip3 install python-docx openpyxl XlsxWriter python-pptx pydicom -i https://mirrors.huaweicloud.com/repository/pypi/simple --no-build-isolation

cat > /etc/vimrc.local << EOF
source \$VIMRUNTIME/defaults.vim
let g:skip_defaults_vim = 1
set mouse-=a
"set expandtab
set tabstop=8
set shiftwidth=8
set softtabstop=8
set autoindent
set smartindent
set cindent
set cinoptions+=g0
set hlsearch
"set number
EOF

sed -i 's/cygdrive binary,posix=0,user/cygdrive binary,posix=0,noacl,user/g' /etc/fstab
```
