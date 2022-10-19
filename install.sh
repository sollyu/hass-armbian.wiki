#!/bin/bash

version="1.0.8"
git_repo="sollyu/hass-armbian"
pwd=$PWD

echo -e "[\e[32m提示\e[0m]感谢使用hass-armbian一键安装工具，如果对您有所帮助记得\e[31m一键三连\e[0m。"
echo -e "      项目地址：https://github.com/$git_repo"
echo -e "      视频教程：https://www.bilibili.com/video/BV1HV4y1V7QM"
echo -e "      脚本版本：$version"
echo -e "===================================================================="
echo -e "[1/8 ]检查Docker是否已安装……"

if ! docker -v >/dev/null 2>&1; then
    echo -e "[\e[31m错误\e[0m]请先安装Docker"
    echo -e "      推荐国内安装地址：\e[32mhttps://mirror.sjtu.edu.cn/docs/docker-ce\e[0m"
    exit 1
fi

echo -e "[2/8 ]检查DockerCompose是否已安装……"
if ! docker-compose -v >/dev/null 2>&1; then
    echo -e "[\e[31m错误\e[0m]请先安装DockerCompose"
    echo -e "      推荐执行命令：\e[32mapt install docker-compose\e[0m"
    exit 1
fi

echo -e "[3/8 ]检查是否已经安装……"
if [ -d "$PWD"/hass-armbian ]; then
    echo -e "[\e[31m错误\e[0m]当前目录已经有配置文件"
    echo -e "      可\e[31m删除\e[0m当前目录下\e[35mhass-armbian\e[0m文件夹"
    echo -e "      或者改变当前命令执行目录"
    exit 1
fi

git_clone_url="https://ghproxy.com/https://github.com/${git_repo}.git"
echo -e "[4/8 ]下载项目hass-armbian……"
if ! git clone --depth 1 $git_clone_url >/dev/null 2>&1; then
    echo -e "[\e[31m错误\e[0m]下载项目失败正在重试(1/3)"
    if ! git clone --depth 1 $git_clone_url >/dev/null 2>&1; then
        echo -e "[\e[31m错误\e[0m]下载项目失败正在重试(2/3)"
        if ! git clone --depth 1 $git_clone_url >/dev/null 2>&1; then
            echo -e "[\e[31m错误\e[0m]下载项目失败正在重试(3/3)"
            if ! git clone --depth 1 $git_clone_url >/dev/null 2>&1; then
                echo -e "[\e[31m错误\e[0m]下载项目失败。"
                exit 1
            fi
        fi
    fi
fi

if ! cd "$PWD"/hass-armbian; then
    echo -e "[\e[31m错误\e[0m]进入项目文件夹"
fi

echo -e "[5/8 ]下载/更新最新镜像……"
echo -e "      下载速度根据当前网络情况而定，在下载前最好配置好Docker的中国镜像"
if ! docker-compose pull; then
    echo -e "     [\e[31m错误\e[0m]下载/更新最新镜像失败请重试"
    exit 1
fi

echo -e ""
echo -e "[6/8 ]第一次启动所有服务"
if ! docker-compose up --remove-orphans -d; then
    echo -e "[\e[31m错误\e[0m]启动服务失败，请检测当前是否有同类型服务在运行"
    exit 1
fi

echo -e ""
echo -e "[7/8 ]等待20秒进行后续操作"
sleep 20

echo -e "      替换配置文件"
if ! mv hass/configuration.replace.yaml hass/configuration.yaml; then
    echo -e "[\e[31m错误\e[0m]替换配置文件，请携带日志提交BUG"
    echo -e "      提交地址：https://github.com/$git_repo/issues"
    exit 1
fi
if ! docker exec HomeAssistant /bin/bash -c "chmod +x /config/ldap-auth.sh"; then
    echo -e "[\e[31m错误\e[0m]改变ldap-auth.sh权限失败"
    exit 1
fi

echo -e "      安装国内HACS，项目地址：https://github.com/hacs-china/integration"
cd "$pwd"/hass-armbian/hass/
if ! wget -q -O - https://ghproxy.com/raw.githubusercontent.com/hasscc/get/main/get | \
    HUB_DOMAIN=ghproxy.com/github.com \
    DOMAIN=hacs \
    REPO_PATH=hacs-china/integration \
    ARCHIVE_TAG=china \
    bash - >/dev/null 2>&1 ; then
    echo -e '11111111'
    exit 1
fi

echo -e "[8/8 ]重启HASS服务"
if ! docker restart HomeAssistant >/dev/null 2>&1; then
    echo -e "     [\e[31m错误\e[0m]重启服务失败，请携带日志提交BUG"
    echo -e "           提交地址：https://github.com/$git_repo/issues"
    exit 1
fi

echo -e "[\e[35m恭喜\e[0m]\e[32m配置已经完成\e[0m。好用记得给项目点个Start（比心~）"
ip_v4=$(ifconfig eth0 | grep -E -o "([0-9]{1,3}\.){3}[0-9]{1,3}" | head -n 1)
echo -e "[\e[35m提示\e[0m]记得配置您电脑或路由器的hosts文件，配置如下："
echo -e ""
echo -e "${ip_v4}  docker.home.com"
echo -e "${ip_v4}  red.home.com"
echo -e "${ip_v4}  hass.home.com"
echo -e ""
