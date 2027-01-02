cat > /etc/apt/sources.list.d/debian.sources << EOF
Types: deb
# http://snapshot.debian.org/archive/debian/20261027T000000Z
URIs: http://mirrors.tuna.tsinghua.edu.cn/debian
Suites: testing testing-updates
Components: main
Signed-By: /usr/share/keyrings/debian-archive-keyring.pgp

Types: deb
# http://snapshot.debian.org/archive/debian-security/20261027T000000Z
URIs: http://mirrors.tuna.tsinghua.edu.cn/debian-security
Suites: testing-security
Components: main
Signed-By: /usr/share/keyrings/debian-archive-keyring.pgp

Types: deb
URIs: http://mirrors.tuna.tsinghua.edu.cn/debian/
Suites: sid
Components: main contrib non-free non-free-firmware
Signed-By: /usr/share/keyrings/debian-archive-keyring.gpg
EOF

cat > /etc/apt/preferences.d/99me << EOF
Package: *
Pin: release a=unstable
Pin-Priority: 1
EOF
apt update

clang_version="23"
gcc_version="17"

# 常用操作
apt --no-install-recommends -y install sudo git git-lfs file openssh-client wget curl ca-certificates vim tar gzip xz-utils bzip2 lzma rpm2cpio cpio apt-file dpkg-dev iputils-ping bind9-dnsutils make diffutils patch gdb gdb-multiarch nano xxd bsdextrautils zip unzip iproute2 net-tools patchelf gawk sshpass ninja-build autoconf automake cmake git-email libmailtools-perl libauthen-sasl-perl e2fsprogs tmux device-tree-compiler 7zip less fdisk gdisk parted screen python3-docx pandoc python3-openpyxl python3-xlrd python3-xlsxwriter python3-pandas python3-pip python3-zstandard python3-pydicom fq jq zstd node-typescript netcat-openbsd
apt-file update
pip3 install python-pptx --break-system-packages -i https://mirrors.huaweicloud.com/repository/pypi/simple

cat >> /etc/vim/vimrc.local <<EOF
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

# .bashrc
useradd -rms /bin/bash xyb
================= user ====================
alias ll='ls -alF'
# enable color support of ls and also add handy aliases
if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    alias ls='ls --color=auto'
    #alias dir='dir --color=auto'
    #alias vdir='vdir --color=auto'

    alias grep='grep --color=auto'
    alias fgrep='fgrep --color=auto'
    alias egrep='egrep --color=auto'
fi

sed -i '/^HISTSIZE=/d' ~/.bashrc
sed -i '/^HISTFILESIZE=/d' ~/.bashrc
sed -i '/^HISTTIMEFORMAT=/d' ~/.bashrc
cat >> ~/.bashrc << EOF

HISTSIZE=-1
HISTFILESIZE=-1
HISTTIMEFORMAT='%F %T '
EOF
cat >> ~/.bashrc << EOF
declare -x HTTPS_PROXY="http://127.0.0.1:10808"
declare -x HTTP_PROXY="http://127.0.0.1:10808"
declare -x NO_PROXY="192.168.*,172.31.*,172.30.*,172.29.*,172.28.*,172.27.*,172.26.*,172.25.*,172.24.*,172.23.*,172.22.*,172.21.*,172.20.*,172.19.*,172.18.*,172.17.*,172.16.*,10.*,127.*,localhost,<local>"
declare -x http_proxy="http://127.0.0.1:10808"
declare -x https_proxy="http://127.0.0.1:10808"
declare -x no_proxy="192.168.*,172.31.*,172.30.*,172.29.*,172.28.*,172.27.*,172.26.*,172.25.*,172.24.*,172.23.*,172.22.*,172.21.*,172.20.*,172.19.*,172.18.*,172.17.*,172.16.*,10.*,127.*,localhost,<local>"
EOF
================= user end ====================
## xray

## 文本编辑器
apt --no-install-recommends -y install featherpad qt6-wayland
apt --no-install-recommends install qt6-wayland

## bcompare
# 中文GUI字体显示
apt --no-install-recommends -y install fonts-noto-cjk-extra fonts-noto-cjk shared-mime-info

# c/c++
## host
apt --no-install-recommends -y install gcc-${gcc_version} g++-${gcc_version} libc6-dev clang-${clang_version} lld-${clang_version} clang-format-${clang_version} llvm-${clang_version}
## i386
apt --no-install-recommends -y install libc6-dev-i386 lib32gcc-${gcc_version}-dev
# libc6-dev-i386-cross libc6-dev-i386-amd64-cross libc6-dev-amd64-i386-cross libgcc-15-dev-i386-cross lib64gcc-15-dev-i386-cross
## x32
apt --no-install-recommends -y install libc6-dev-x32 libx32gcc-${gcc_version}-dev
# libc6-dev-x32-cross libx32gcc-15-dev-i386-cross libx32gcc-15-dev-amd64-cross
## arm64
apt --no-install-recommends -y install gcc-${gcc_version}-aarch64-linux-gnu libc6-dev-arm64-cross g++-${gcc_version}-aarch64-linux-gnu
## armhf
apt --no-install-recommends -y install gcc-${gcc_version}-arm-linux-gnueabihf libc6-dev-armhf-cross g++-${gcc_version}-arm-linux-gnueabihf
## arm
apt --no-install-recommends -y install gcc-${gcc_version}-arm-linux-gnueabi libc6-dev-armel-cross g++-${gcc_version}-arm-linux-gnueabi
## 软链
softlink()
{
        if [ -z "$(type -P "$1")" ]; then
                echo error "$1" not exist
        else
                ln -s "$1" "$(dirname "$(type -P "$1")")"/"$2"
        fi
}
softlink clang-${clang_version} clang
softlink clang++-${clang_version} clang++
softlink clang-format-${clang_version} clang-format
softlink lld-${clang_version} lld
softlink ld.lld-${clang_version} ld.lld
softlink llvm-ar-${clang_version} llvm-ar
softlink llvm-nm-${clang_version} llvm-nm
softlink llvm-objcopy-${clang_version} llvm-objcopy
softlink llvm-objdump-${clang_version} llvm-objdump
softlink llvm-readelf-${clang_version} llvm-readelf
softlink llvm-strip-${clang_version} llvm-strip
link_gcc_with_prefix()
{
	softlink "$1"gcc-${gcc_version} "$1"gcc
	softlink "$1"g++-${gcc_version} "$1"g++
	softlink "$1"gcc-ar-${gcc_version} "$1"gcc-ar
	softlink "$1"gcc-nm-${gcc_version} "$1"gcc-nm
	softlink "$1"gcc-ranlib-${gcc_version} "$1"gcc-ranlib
	softlink "$1"gcov-${gcc_version} "$1"gcov
	softlink "$1"gcov-dump-${gcc_version} "$1"gcov-dump
	softlink "$1"gcov-tool-${gcc_version} "$1"gcov-tool
	softlink "$1"lto-dump-${gcc_version} "$1"lto-dump
	softlink "$1"cpp-${gcc_version} "$1"cpp
}
link_gcc_with_prefix aarch64-linux-gnu-
link_gcc_with_prefix arm-linux-gnueabi-
link_gcc_with_prefix arm-linux-gnueabihf-
link_gcc_with_prefix x86_64-linux-gnu-
link_gcc_with_prefix ""
## mv -n c-cpp-studying/init/compiler/* /bin

# 内核编译
apt --no-install-recommends -y install make bc flex bison python3-minimal libelf-dev libssl-dev libncurses-dev dwarves
# qemu
apt --no-install-recommends -y install qemu-system-arm qemu-efi-aarch64 u-boot-qemu u-boot-tools

# vscode
DONT_PROMPT_WSL_INSTALL=1 code --no-sandbox --user-data-dir /usr/local/vscode

apt --no-install-recommends -y install netcat-openbsd
cat > /bin/git-proxy << EOF
#!/bin/bash
exec nc -x ${__socks5_proxy} -X 5 "\$1" "\$2"
EOF
chmod +x /bin/git-proxy

================= user ====================
git config --global core.editor "vim"
git config --global user.name xxx
git config --global user.email xxx

__http_proxy="127.0.0.1:1080"
__socks5_proxy="127.0.0.1:1080"
git config --global http.proxy "http://${__http_proxy}"
git config --global https.proxy "http://${__http_proxy}"
git config --global core.gitproxy /bin/git-proxy

mkdir -p ~/.ssh
cat >> ~/.ssh/config << EOF
Host github.com
	User git
	ProxyCommand nc -x ${__socks5_proxy} -X 5 %h %p
EOF
ssh-keygen -t ecdsa -C ""
================= user end ====================

cat >> ~/.inputrc << EOF

"\e[5~": history-search-backward
"\e[6~": history-search-forward
"\e[H": beginning-of-line
"\e[F": end-of-line
EOF




#apt --no-install-recommends install openjdk-18-jdk-headless python3-minimal python3-pip mysql-server
apt --no-install-recommends install vim gcc libc6-dev clang g++ git openssh-client make gdb gedit
# -m32 路线一 (gcc-multilib默认路线)
libc6-dev-i386 lib32gcc-12-dev
# -m32 路线二
libc6-dev-amd64-cross libc6-dev-i386-amd64-cross lib32gcc-12-dev

# 拼音输入fcitx5
sudo apt --no-install-recommends install fcitx5 fcitx5-pinyin fcitx5-module-cloudpinyin fcitx5-frontend-gtk2 fcitx5-frontend-gtk3 fcitx5-frontend-gtk4 fcitx5-frontend-qt5 fcitx5-module-xorg language-selector-gnome
# 拼音输入ibus
sudo apt --no-install-recommends install ibus ibus-gtk ibus-gtk3 ibus-gtk4 ibus-libpinyin



# 配置vim语法检查
apt --no-install-recommends install vim-ale vim-youcompleteme clang-format
git clone https://github.com/vim/vim
cd vim/src
apt --no-install-recommends install liblua5.4-dev libperl-dev tcl-dev ruby-dev python3-minimal libpython3-dev python2-minimal libpython2-dev
ln -s /usr/include/lua5.4 /usr/include/lua
# aarch64
ln -s /usr/lib/x86_64-linux-gnu/liblua5.4.so /usr/lib/x86_64-linux-gnu/liblua.so
# xiu gai wen jian
./configure --prefix=/usr/local/vim --enable-fail-if-missing --enable-luainterp=dynamic --enable-mzschemeinterp --enable-perlinterp=dynamic --enable-pythoninterp=dynamic --enable-python3interp=dynamic --enable-tclinterp=dynamic --enable-rubyinterp=dynamic --enable-cscope --enable-terminal --enable-autoservername --enable-multibyte --enable-xim --enable-fontset --enable-gui=auto --enable-gtk2-check --enable-gnome-check --enable-gtk3-check --enable-motif-check --enable-athena-check --enable-nextaw-check CFLAGS="-g0 -O3 -fno-exceptions -fno-asynchronous-unwind-tables -fno-stack-check -fno-stack-clash-protection -fno-stack-protector -fno-unwind-tables -fcf-protection=none -fno-dwarf2-cfi-asm -fno-split-stack"
make -j8
make install
cd ../..
rm -rf vim

cat >> /usr/local/vim/share/vim/vim82/defaults.vim <<EOF


set mouse-=a
set expandtab
set tabstop=4
set shiftwidth=4
set autoindent
set smartindent
set cindent
set cinoptions+=g0

set rtp+=/usr/share/vim-ale
set rtp+=/usr/share/vim-youcompleteme

let g:ale_c_cc_executable="gcc-me"
let g:ale_c_cc_options='-fno-exceptions -fno-asynchronous-unwind-tables -fno-stack-check -fno-stack-clash-protection -fno-stack-protector -fno-unwind-tables -fcf-protection=none -fno-split-stack -std=c2x -g0 -O3 -Wall -Wextra -pedantic'
let g:ale_cpp_cc_executable="g++-me"
let g:ale_cpp_cc_options='-fno-asynchronous-unwind-tables -fno-stack-check -fno-stack-clash-protection -fno-stack-protector -fno-unwind-tables -fcf-protection=none -fno-split-stack -std=c++23 -g0 -O3 -Wall -Wextra -pedantic'
let g:ale_set_highlights = 1
let g:ale_set_signs = 0
let g:ale_completion_enabled = 0
"highlight ALEError cterm=underline ctermul=red ctermbg=none
"highlight ALEWarning cterm=underline ctermul=Blue ctermbg=none

let g:ycm_semantic_triggers =  { 'c,cpp': [ 're!\w' ],}
"let g:ycm_autoclose_preview_window_after_insertion = 1
let g:ycm_autoclose_preview_window_after_completion = 1
let g:ycm_show_diagnostics_ui = 0
set completeopt+=longest
"set completeopt-=preview

set equalprg=py3f\ /usr/share/vim/addons/syntax/clang-format.py
EOF
update-alternatives --install /bin/vim vim /usr/local/vim/bin/vim 50
#ln -s /usr/local/vim/bin/vim /bin/vim
