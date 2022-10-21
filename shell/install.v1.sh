#!/bin/bash

###########################################
pwd=$PWD
VERSION_NAME=1.1.0
STEP_TOTAL="8 "

###########################################
COLOR_RED="\033[31m"
COLOR_GREEN="\033[32m"
COLOR_YELLOW="\033[33m"
COLOR_BLUE="\033[34m"
COLOR_END="\033[0m"

###########################################

function PrintLog() {
    echo -e "$@"
}

function PrintHeader() {
    PrintLog "[${COLOR_GREEN}提示${COLOR_END}]感谢使用hass-armbian一键安装工具，如果对您有所帮助麻烦${COLOR_YELLOW}一键三连${COLOR_END}。"
    PrintLog "      项目地址：https://github.com/sollyu/hass-armbian"
    PrintLog "      视频教程：https://www.bilibili.com/video/BV1HV4y1V7QM"
    PrintLog "      脚本版本：$VERSION_NAME"
}

function CheckDockerIfNotExistExit() {
    PrintLog "[1/$STEP_TOTAL] 检查Docker是否已安装……"
    if ! docker -v >/dev/null 2>&1; then
        PrintLog "[${COLOR_RED}错误${COLOR_END}]请先安装Docker"
        PrintLog "      推荐国内安装地址：${COLOR_BLUE}https://mirror.sjtu.edu.cn/docs/docker-ce${COLOR_END}"
        PrintLog "      安装好Docker建议配置一下国内镜像，不然下载速度会很慢。"
        exit 10
    fi
}

function CheckDockerComposeIfNotExistExit() {
    PrintLog "[2/$STEP_TOTAL] 检查DockerCompose是否已安装……"
    if ! docker-compose -v >/dev/null 2>&1; then
        PrintLog "[${COLOR_RED}错误${COLOR_END}]请先安装DockerCompose"
        PrintLog "      推荐执行命令：${COLOR_BLUE}apt install docker-compose${COLOR_END}"
        exit 20
    fi
}

function DockerPullImages() {
    PrintLog "[3/$STEP_TOTAL] 下载最新的镜像……"
    PrintLog "       最好Docker配置国内镜像，不然下载速度会很慢。"

    if ! docker pull homeassistant/home-assistant:stable; then
        PrintLog "[${COLOR_RED}错误${COLOR_END}]镜像下载失败，请重试！"
        PrintLog "       或手动执行命令${COLOR_BLUE}docker pull homeassistant/home-assistant:stable${COLOR_END}直到下载成功"
        exit 31
    fi

    if ! docker pull nodered/node-red:latest; then
        PrintLog "[${COLOR_RED}错误${COLOR_END}]镜像下载失败，请重试！"
        PrintLog "       或手动执行命令${COLOR_BLUE}docker pull nodered/node-red:latest${COLOR_END}直到下载成功"
        exit 32
    fi

    if ! docker pull portainer/portainer-ce:latest; then
        PrintLog "[${COLOR_RED}错误${COLOR_END}]镜像下载失败，请重试！"
        PrintLog "       或手动执行命令${COLOR_BLUE}docker pull portainer/portainer-ce:latest${COLOR_END}直到下载成功"
        exit 33
    fi

    if ! docker pull httpd:latest; then
        PrintLog "[${COLOR_RED}错误${COLOR_END}]镜像下载失败，请重试！"
        PrintLog "       或手动执行命令${COLOR_BLUE}docker pull httpd:latest${COLOR_END}直到下载成功"
        exit 34
    fi

    if ! docker pull osixia/openldap:latest; then
        PrintLog "[${COLOR_RED}错误${COLOR_END}]镜像下载失败，请重试！"
        PrintLog "      或手动执行命令${COLOR_BLUE}docker pull osixia/openldap:latest${COLOR_END}直到下载成功"
        exit 35
    fi
}

function CheckProjectIfExistExit() {
    PrintLog "[4/$STEP_TOTAL]检查脚本是否已经安装……"
    if [ -d "$pwd"/hass-armbian ]; then
        PrintLog "[${COLOR_RED}错误${COLOR_END}]当前目录已经有配置文件"
        PrintLog "      可${COLOR_RED}删除${COLOR_END}当前目录下${COLOR_BLUE}hass-armbian${COLOR_END}文件夹"
        PrintLog "      或者改变当前命令执行目录"
        exit 40
    fi
}



function CloneProjectOrExit() {
    GIT_CLONE_URL="https://ghproxy.com/https://github.com/sollyu/hass-armbian.git"
    PrintLog "[5/$STEP_TOTAL]下载项目hass-armbian……"
    if ! git clone --depth 1 $GIT_CLONE_URL >/dev/null 2>&1; then
        PrintLog "[${COLOR_RED}错误${COLOR_END}]下载项目失败。"
        PrintLog "      建议再重新执行一次本命令"
        exit 50
    fi
}


function DockerComposeStartService() {
    PrintLog "[6/$STEP_TOTAL]第一次启动所有服务……"
    if ! cd "$pwd"/hass-armbian; then
        PrintLog "[${COLOR_RED}错误${COLOR_END}]进入项目文件夹，请携带日志提交BUG"
        PrintLog "      提交地址：https://github.com/sollyu/hass-armbian/issues"
        exit 61
    fi
    if ! docker-compose up --remove-orphans -d; then
        PrintLog "[${COLOR_RED}错误${COLOR_END}]启动服务失败，请检测当前是否有同类型服务在运行。"
        exit 62
    fi
    PrintLog ""
}

function WaitAndReplaceConfigFileAndInstallHacs() {
    PrintLog "[7/$STEP_TOTAL]等待20秒进行后续操作"
    sleep 20

    if ! cd "$pwd"/hass-armbian; then
        PrintLog "[${COLOR_RED}错误${COLOR_END}]进入项目文件夹，请携带日志提交BUG"
        PrintLog "      提交地址：https://github.com/sollyu/hass-armbian/issues"
        exit 71
    fi

    PrintLog "      替换配置文件"
    if ! mv hass/configuration.replace.yaml hass/configuration.yaml; then
        PrintLog "[${COLOR_RED}错误${COLOR_END}]替换配置文件，请携带日志提交BUG"
        PrintLog "      提交地址：https://github.com/sollyu/hass-armbian/issues"
        exit 72
    fi
    if ! docker exec HomeAssistant /bin/bash -c "chmod +x /config/ldap-auth.sh"; then
        PrintLog "[${COLOR_RED}错误${COLOR_END}]改变ldap-auth.sh权限失败，请携带日志提交BUG"
        PrintLog "      提交地址：https://github.com/sollyu/hass-armbian/issues"
        exit 73
    fi

    PrintLog "      安装国内HACS，项目地址：https://github.com/hacs-china/integration"
    if ! cd "$pwd"/hass-armbian/hass/; then
        PrintLog "[${COLOR_RED}错误${COLOR_END}]进入项目文件夹，请携带日志提交BUG"
        PrintLog "      提交地址：https://github.com/sollyu/hass-armbian/issues"
        exit 74
    fi
    if ! curl -s https://ghproxy.com/raw.githubusercontent.com/hasscc/get/main/get | \
        HUB_DOMAIN=ghproxy.com/github.com \
        DOMAIN=hacs \
        REPO_PATH=hacs-china/integration \
        ARCHIVE_TAG=china \
        bash -  >/dev/null 2>&1; then
        PrintLog "[${COLOR_RED}错误${COLOR_END}]安装HACS失败！关闭所有服务！请携带日志提交BUG"
        PrintLog "      提交地址：https://github.com/sollyu/hass-armbian/issues"

        if ! cd "$pwd"/hass-armbian; then
            exit 75
        fi
        if ! docker-compose down; then
            exit 76
        fi
        exit 77
    fi
}

function RestartService() {
    PrintLog "[8/$STEP_TOTAL]重启相关服务"
    if ! docker restart HomeAssistant >/dev/null 2>&1; then
        PrintLog "[${COLOR_RED}错误${COLOR_END}]重启服务失败，请携带日志提交BUG"
        PrintLog "      提交地址：https://github.com/sollyu/hass-armbian/issues"
        exit 81
    fi
    if ! docker restart HomeAssistant >/dev/null 2>&1; then
        PrintLog "[${COLOR_RED}错误${COLOR_END}]重启服务失败，请携带日志提交BUG"
        PrintLog "      提交地址：https://github.com/sollyu/hass-armbian/issues"
        exit 82
    fi
}

PrintHeader
CheckDockerIfNotExistExit
CheckDockerComposeIfNotExistExit
DockerPullImages
CheckProjectIfExistExit
CloneProjectOrExit
DockerComposeStartService
WaitAndReplaceConfigFileAndInstallHacs
RestartService
