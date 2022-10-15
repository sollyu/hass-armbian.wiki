#!/bin/bash

echo "[1/8] 检查Docker是否已安装……"
docker -v > /dev/null 2>&1
if [ $? -ne  0 ]; then
	echo "     请先安装Docker。"
    exit 1
fi

echo "[2/8] 检查DockerCompose是否已安装……"
docker-compose -v > /dev/null 2>&1
if [ $? -ne  0 ]; then
    echo "     请先安装DockerCompose。"
    exit 1
fi

echo "[3/8] 检查是否已经安装……"
if [ -d $PWD/hass-armbian ] ; then
    echo "      [错误]当前目录已经有配置文件"
    exit 1
fi

echo "[3/8] 下载项目hass-armbian"
git clone https://ghproxy.com/https://github.com/sollyu/hass-armbian.git  > /dev/null 2>&1

cd $PWD/hass-armbian

echo "[4/8] 下载/更新最新镜像"
docker-compose pull

echo "[5/8] 第一次启动，需要等待1分钟"
docker-compose up --remove-orphans -d

echo "[5/8] 等待30秒"
sleep 60

echo "[6/8] 替换配置文件"
mv hass/configuration.replace.yaml hass/configuration.yaml

echo "[7/8] 重启HASS服务"
docker restart HomeAssistant

ip_v4=`ifconfig eth0 | egrep -o "([0-9]{1,3}\.){3}[0-9]{1,3}" | head -n 1`
echo "[8/8] 🎉 配置已经完成"
echo "[8/8] 记得配置您电脑或路由器的hosts文件，配置如下："
echo ""
echo "${ip_v4}  docker.home.com"
echo "${ip_v4}  red.home.com"
echo "${ip_v4}  hass.home.com"
echo ""
