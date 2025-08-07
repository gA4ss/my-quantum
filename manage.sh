#!/bin/bash

# My Quantum Hugo 项目管理脚本
# 支持启动、停止服务，以及在不同系统上安装依赖

set -e  # 遇到错误时退出

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# 项目配置
PROJECT_NAME="My Quantum"
HUGO_VERSION="0.148.2"
HUGO_PORT="1313"
HUGO_HOST="0.0.0.0"
PID_FILE=".hugo_server.pid"
LOG_FILE="hugo_server.log"

# 显示帮助信息
show_help() {
    echo -e "${CYAN}${PROJECT_NAME} 项目管理脚本${NC}"
    echo ""
    echo "用法: $0 [命令] [选项]"
    echo ""
    echo "命令:"
    echo "  start [端口]    启动 Hugo 服务器 (默认端口: $HUGO_PORT)"
    echo "  stop            停止 Hugo 服务器"
    echo "  restart [端口]  重启 Hugo 服务器"
    echo "  status          显示服务器状态"
    echo "  build           构建网站"
    echo "  install         安装依赖"
    echo "  clean           清理构建文件"
    echo "  logs            显示服务器日志"
    echo "  help            显示此帮助信息"
    echo ""
    echo "选项:"
    echo "  --port PORT     指定端口号"
    echo "  --host HOST     指定主机地址"
    echo "  --minify        构建时启用压缩"
    echo "  --draft         包含草稿内容"
    echo "  --verbose       详细输出"
    echo ""
    echo "示例:"
    echo "  $0 start                    # 启动服务器"
    echo "  $0 start 8080              # 在端口 8080 启动"
    echo "  $0 install                  # 安装依赖"
    echo "  $0 build --minify          # 构建并压缩"
    echo "  $0 stop                     # 停止服务器"
}

# 检测操作系统
detect_os() {
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        echo "linux"
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        echo "macos"
    elif [[ "$OSTYPE" == "cygwin" ]] || [[ "$OSTYPE" == "msys" ]]; then
        echo "windows"
    else
        echo "unknown"
    fi
}

# 检测包管理器
detect_package_manager() {
    local os=$(detect_os)
    
    case $os in
        "linux")
            if command -v apt-get &> /dev/null; then
                echo "apt"
            elif command -v yum &> /dev/null; then
                echo "yum"
            elif command -v dnf &> /dev/null; then
                echo "dnf"
            elif command -v pacman &> /dev/null; then
                echo "pacman"
            elif command -v zypper &> /dev/null; then
                echo "zypper"
            else
                echo "unknown"
            fi
            ;;
        "macos")
            if command -v brew &> /dev/null; then
                echo "brew"
            else
                echo "unknown"
            fi
            ;;
        "windows")
            if command -v choco &> /dev/null; then
                echo "choco"
            elif command -v winget &> /dev/null; then
                echo "winget"
            else
                echo "unknown"
            fi
            ;;
        *)
            echo "unknown"
            ;;
    esac
}

# 安装 Hugo
install_hugo() {
    local os=$(detect_os)
    local pkg_manager=$(detect_package_manager)
    
    echo -e "${BLUE}检测到系统: $os${NC}"
    echo -e "${BLUE}包管理器: $pkg_manager${NC}"
    
    if command -v hugo &> /dev/null; then
        local current_version=$(hugo version | grep -o 'v[0-9]\+\.[0-9]\+\.[0-9]\+' | head -1)
        echo -e "${GREEN}Hugo 已安装: $current_version${NC}"
        
        if [[ "$current_version" == "v$HUGO_VERSION" ]]; then
            echo -e "${GREEN}版本匹配，无需更新${NC}"
            return 0
        else
            echo -e "${YELLOW}版本不匹配，建议更新到 v$HUGO_VERSION${NC}"
        fi
    fi
    
    echo -e "${YELLOW}正在安装 Hugo...${NC}"
    
    case $os in
        "linux")
            case $pkg_manager in
                "apt")
                    sudo apt-get update
                    sudo apt-get install -y hugo
                    ;;
                "yum"|"dnf")
                    sudo $pkg_manager install -y hugo
                    ;;
                "pacman")
                    sudo pacman -S hugo
                    ;;
                "zypper")
                    sudo zypper install hugo
                    ;;
                *)
                    echo -e "${RED}不支持的包管理器，请手动安装 Hugo${NC}"
                    echo "请访问: https://gohugo.io/installation/"
                    return 1
                    ;;
            esac
            ;;
        "macos")
            case $pkg_manager in
                "brew")
                    brew install hugo
                    ;;
                *)
                    echo -e "${RED}请先安装 Homebrew: https://brew.sh/${NC}"
                    return 1
                    ;;
            esac
            ;;
        "windows")
            case $pkg_manager in
                "choco")
                    choco install hugo-extended
                    ;;
                "winget")
                    winget install Hugo.Hugo.Extended
                    ;;
                *)
                    echo -e "${RED}请手动安装 Hugo${NC}"
                    echo "请访问: https://gohugo.io/installation/"
                    return 1
                    ;;
            esac
            ;;
        *)
            echo -e "${RED}不支持的操作系统${NC}"
            return 1
            ;;
    esac
    
    if command -v hugo &> /dev/null; then
        echo -e "${GREEN}Hugo 安装成功!${NC}"
        hugo version
    else
        echo -e "${RED}Hugo 安装失败${NC}"
        return 1
    fi
}

# 安装其他依赖
install_dependencies() {
    local os=$(detect_os)
    local pkg_manager=$(detect_package_manager)
    
    echo -e "${BLUE}安装系统依赖...${NC}"
    
    case $os in
        "linux")
            case $pkg_manager in
                "apt")
                    sudo apt-get update
                    sudo apt-get install -y curl git build-essential
                    ;;
                "yum"|"dnf")
                    sudo $pkg_manager install -y curl git gcc
                    ;;
                "pacman")
                    sudo pacman -S curl git base-devel
                    ;;
                "zypper")
                    sudo zypper install curl git gcc
                    ;;
            esac
            ;;
        "macos")
            case $pkg_manager in
                "brew")
                    brew install curl git
                    ;;
            esac
            ;;
        "windows")
            case $pkg_manager in
                "choco")
                    choco install curl git
                    ;;
                "winget")
                    winget install cURL.cURL
                    winget install Git.Git
                    ;;
            esac
            ;;
    esac
    
    echo -e "${GREEN}系统依赖安装完成${NC}"
}

# 检查 Hugo 是否安装
check_hugo() {
    if ! command -v hugo &> /dev/null; then
        echo -e "${RED}错误: Hugo 未安装${NC}"
        echo -e "${YELLOW}正在安装 Hugo...${NC}"
        install_hugo
        if [ $? -ne 0 ]; then
            exit 1
        fi
    fi
}

# 启动服务器
start_server() {
    local port=${1:-$HUGO_PORT}
    local host=${2:-$HUGO_HOST}
    
    check_hugo
    
    # 检查端口是否被占用
    local port_pid=$(lsof -ti:$port 2>/dev/null)
    if [ ! -z "$port_pid" ]; then
        echo -e "${YELLOW}端口 $port 已被占用，正在停止占用进程...${NC}"
        for pid in $port_pid; do
            echo -e "${CYAN}停止占用端口的进程 PID: $pid${NC}"
            kill "$pid"
            sleep 1
        done
        
        # 再次检查端口
        local remaining_pid=$(lsof -ti:$port 2>/dev/null)
        if [ ! -z "$remaining_pid" ]; then
            echo -e "${RED}无法释放端口 $port，请手动停止占用进程${NC}"
            return 1
        fi
    fi
    
    # 检查是否有其他 Hugo 进程在运行
    local hugo_pids=$(pgrep -f "hugo server" 2>/dev/null)
    if [ ! -z "$hugo_pids" ]; then
        echo -e "${YELLOW}发现其他 Hugo 服务器进程，正在停止...${NC}"
        for pid in $hugo_pids; do
            echo -e "${CYAN}停止 Hugo 进程 PID: $pid${NC}"
            kill "$pid"
            sleep 1
        done
    fi
    
    # 清理旧的 PID 文件
    if [ -f "$PID_FILE" ]; then
        local old_pid=$(cat "$PID_FILE")
        if ! kill -0 "$old_pid" 2>/dev/null; then
            rm -f "$PID_FILE"
        fi
    fi
    
    echo -e "${BLUE}启动 Hugo 服务器...${NC}"
    echo -e "${CYAN}地址: http://localhost:$port${NC}"
    echo -e "${CYAN}中文版: http://localhost:$port/zh/${NC}"
    
    # 启动 Hugo 服务器
    hugo server --bind="$host" --port="$port" --disableFastRender > "$LOG_FILE" 2>&1 &
    local pid=$!
    
    # 保存 PID
    echo $pid > "$PID_FILE"
    
    echo -e "${GREEN}服务器已启动 (PID: $pid)${NC}"
    echo -e "${YELLOW}按 Ctrl+C 停止服务器${NC}"
    
    # 等待服务器启动
    sleep 3
    
    # 检查服务器是否成功启动
    if kill -0 "$pid" 2>/dev/null; then
        # 检查端口是否被正确监听
        if lsof -ti:$port >/dev/null 2>&1; then
            echo -e "${GREEN}服务器启动成功!${NC}"
            echo -e "${CYAN}日志文件: $LOG_FILE${NC}"
            echo -e "${CYAN}访问地址: http://localhost:$port${NC}"
        else
            echo -e "${RED}服务器启动失败 - 端口未正确监听${NC}"
            rm -f "$PID_FILE"
            return 1
        fi
    else
        echo -e "${RED}服务器启动失败 - 进程已终止${NC}"
        rm -f "$PID_FILE"
        return 1
    fi
}

# 停止服务器
stop_server() {
    echo -e "${BLUE}正在停止 Hugo 服务器...${NC}"
    
    # 方法1: 通过 PID 文件停止
    if [ -f "$PID_FILE" ]; then
        local pid=$(cat "$PID_FILE")
        if kill -0 "$pid" 2>/dev/null; then
            echo -e "${CYAN}通过 PID 文件停止进程 (PID: $pid)...${NC}"
            kill "$pid"
            
            # 等待进程结束
            local count=0
            while kill -0 "$pid" 2>/dev/null && [ $count -lt 5 ]; do
                sleep 1
                count=$((count + 1))
            done
            
            if kill -0 "$pid" 2>/dev/null; then
                echo -e "${YELLOW}强制终止进程...${NC}"
                kill -9 "$pid"
            fi
        fi
        rm -f "$PID_FILE"
    fi
    
    # 方法2: 通过端口查找并停止进程
    local port_pid=$(lsof -ti:$HUGO_PORT 2>/dev/null)
    if [ ! -z "$port_pid" ]; then
        echo -e "${CYAN}发现端口 $HUGO_PORT 被进程占用，正在停止...${NC}"
        for pid in $port_pid; do
            echo -e "${CYAN}停止进程 PID: $pid${NC}"
            kill "$pid"
            
            # 等待进程结束
            local count=0
            while kill -0 "$pid" 2>/dev/null && [ $count -lt 5 ]; do
                sleep 1
                count=$((count + 1))
            done
            
            if kill -0 "$pid" 2>/dev/null; then
                echo -e "${YELLOW}强制终止进程 PID: $pid...${NC}"
                kill -9 "$pid"
            fi
        done
    fi
    
    # 方法3: 查找所有 Hugo 进程并停止
    local hugo_pids=$(pgrep -f "hugo server" 2>/dev/null)
    if [ ! -z "$hugo_pids" ]; then
        echo -e "${CYAN}发现 Hugo 服务器进程，正在停止...${NC}"
        for pid in $hugo_pids; do
            echo -e "${CYAN}停止 Hugo 进程 PID: $pid${NC}"
            kill "$pid"
            
            # 等待进程结束
            local count=0
            while kill -0 "$pid" 2>/dev/null && [ $count -lt 5 ]; do
                sleep 1
                count=$((count + 1))
            done
            
            if kill -0 "$pid" 2>/dev/null; then
                echo -e "${YELLOW}强制终止 Hugo 进程 PID: $pid...${NC}"
                kill -9 "$pid"
            fi
        done
    fi
    
    # 清理日志文件
    if [ -f "$LOG_FILE" ]; then
        rm -f "$LOG_FILE"
    fi
    
    # 验证是否还有 Hugo 进程在运行
    local remaining_pids=$(pgrep -f "hugo server" 2>/dev/null)
    if [ -z "$remaining_pids" ]; then
        echo -e "${GREEN}所有 Hugo 服务器已停止${NC}"
    else
        echo -e "${YELLOW}警告: 仍有 Hugo 进程在运行: $remaining_pids${NC}"
        echo -e "${YELLOW}如需强制停止，请手动运行: pkill -f 'hugo server'${NC}"
    fi
}

# 重启服务器
restart_server() {
    local port=${1:-$HUGO_PORT}
    echo -e "${BLUE}重启服务器...${NC}"
    stop_server
    sleep 2
    start_server "$port"
}

# 显示服务器状态
show_status() {
    if [ -f "$PID_FILE" ]; then
        local pid=$(cat "$PID_FILE")
        if kill -0 "$pid" 2>/dev/null; then
            echo -e "${GREEN}服务器状态: 运行中${NC}"
            echo -e "${CYAN}PID: $pid${NC}"
            echo -e "${CYAN}端口: $HUGO_PORT${NC}"
            echo -e "${CYAN}地址: http://localhost:$HUGO_PORT${NC}"
            echo -e "${CYAN}中文版: http://localhost:$HUGO_PORT/zh/${NC}"
        else
            echo -e "${RED}服务器状态: 已停止${NC}"
            rm -f "$PID_FILE"
        fi
    else
        echo -e "${YELLOW}服务器状态: 未运行${NC}"
    fi
}

# 构建网站
build_site() {
    check_hugo
    
    local minify_flag=""
    if [[ "$*" == *"--minify"* ]]; then
        minify_flag="--minify"
    fi
    
    local draft_flag=""
    if [[ "$*" == *"--draft"* ]]; then
        draft_flag="--buildDrafts"
    fi
    
    echo -e "${BLUE}构建网站...${NC}"
    
    if hugo $minify_flag $draft_flag; then
        echo -e "${GREEN}网站构建成功!${NC}"
        echo -e "${CYAN}输出目录: public/${NC}"
    else
        echo -e "${RED}网站构建失败${NC}"
        return 1
    fi
}

# 清理构建文件
clean_site() {
    echo -e "${BLUE}清理构建文件...${NC}"
    
    if [ -d "public" ]; then
        rm -rf public
        echo -e "${GREEN}已删除 public/ 目录${NC}"
    fi
    
    if [ -d "resources" ]; then
        rm -rf resources
        echo -e "${GREEN}已删除 resources/ 目录${NC}"
    fi
    
    if [ -f ".hugo_build.lock" ]; then
        rm -f .hugo_build.lock
        echo -e "${GREEN}已删除构建锁文件${NC}"
    fi
    
    echo -e "${GREEN}清理完成${NC}"
}

# 显示日志
show_logs() {
    if [ -f "$LOG_FILE" ]; then
        echo -e "${BLUE}显示服务器日志:${NC}"
        tail -f "$LOG_FILE"
    else
        echo -e "${YELLOW}日志文件不存在${NC}"
    fi
}

# 安装依赖
install_deps() {
    echo -e "${BLUE}安装项目依赖...${NC}"
    
    # 安装 Hugo
    install_hugo
    
    # 安装系统依赖
    install_dependencies
    
    echo -e "${GREEN}所有依赖安装完成!${NC}"
}

# 解析命令行参数
parse_args() {
    local command=""
    local port="$HUGO_PORT"
    local host="$HUGO_HOST"
    local minify=false
    local draft=false
    local verbose=false
    
    while [[ $# -gt 0 ]]; do
        case $1 in
            start|stop|restart|status|build|clean|logs|install|help)
                command="$1"
                shift
                ;;
            --port)
                port="$2"
                shift 2
                ;;
            --host)
                host="$2"
                shift 2
                ;;
            --minify)
                minify=true
                shift
                ;;
            --draft)
                draft=true
                shift
                ;;
            --verbose)
                verbose=true
                shift
                ;;
            -h|--help)
                show_help
                exit 0
                ;;
            *)
                if [[ -z "$command" ]]; then
                    command="$1"
                elif [[ "$command" == "start" || "$command" == "restart" ]]; then
                    port="$1"
                fi
                shift
                ;;
        esac
    done
    
    # 执行命令
    case $command in
        start)
            start_server "$port" "$host"
            ;;
        stop)
            stop_server
            ;;
        restart)
            restart_server "$port"
            ;;
        status)
            show_status
            ;;
        build)
            local flags=""
            [[ "$minify" == true ]] && flags="$flags --minify"
            [[ "$draft" == true ]] && flags="$flags --draft"
            build_site $flags
            ;;
        clean)
            clean_site
            ;;
        logs)
            show_logs
            ;;
        install)
            install_deps
            ;;
        help)
            show_help
            ;;
        "")
            show_help
            exit 1
            ;;
        *)
            echo -e "${RED}未知命令: $command${NC}"
            show_help
            exit 1
            ;;
    esac
}

# 主函数
main() {
    # 检查是否在项目根目录
    if [ ! -f "hugo.toml" ] && [ ! -f "config.toml" ] && [ ! -f "config.yaml" ]; then
        echo -e "${RED}错误: 请在 Hugo 项目根目录中运行此脚本${NC}"
        exit 1
    fi
    
    # 解析参数
    parse_args "$@"
}

# 捕获中断信号
trap 'echo -e "\n${YELLOW}正在停止服务器...${NC}"; stop_server; exit 0' INT TERM

# 运行主函数
main "$@"