## 🧭 说明

可能大家不是很需要一键配置那么复杂东西，这里把我一些服务拆开，方便按需挑选服务。

下面的命令直接在`盒子`、`N1`的`SSH`中执行。但是前提是装好了Docker。

> ⚠️ 如果你连SSH是啥都不知道，我不建议你折腾这玩意。

## 🇨🇳 国内源

正常情况下配置docker的文件在`/etc/docker/daemon.json`这里。

```json
{
    "registry-mirrors": [
        "https://hub-mirror.c.163.com",
        "https://docker.mirrors.ustc.edu.cn",
        "https://registry.docker-cn.com",
        "https://mirror.baidubce.com"
    ],
    "insecure-registries": [
        "registry.docker-cn.com",
        "docker.mirrors.ustc.edu.cn"
    ],
    "debug": false,
    "experimental": true
}
```

配置好重启Docker，这个指令你的Linux版本不一定有，一般用到的指令：
```bash
systemctl daemon-reload
systemctl restart docker
```

查看是否生效
```bash
docker info --format '{{ .RegistryConfig.Mirrors }}'
```

## 🏠 HomeAssistant

```bash
docker run \
    --name HomeAssistant \
    --restart unless-stopped \
    --detach \
    --user root \
    --network host \
    --volume Hass:/config \
    --env TZ="Asia/Shanghai" \
    --memory 1G \
    --cpus 0.7 \
    --log-driver json-file \
    --log-opt max-size=100m \
    homeassistant/home-assistant:stable
```

> ##### 备注
> 端口号：8123

## ⛽️ HACS

```bash
docker exec -it HomeAssistant bash -c "wget -O - https://hacs.vip/get | HUB_DOMAIN=ghproxy.com/github.com bash -"
```

## 🧰 NodeRed

```bash
docker run \
    --name NodeRed \
    --restart unless-stopped \
    --detach \
    --user root \
    --network host \
    --volume NodeRed:/data \
    --env TZ="Asia/Shanghai" \
    --memory 256m \
    --cpus 0.7 \
    --log-driver json-file \
    --log-opt max-size=100m \
    nodered/node-red:latest
```

> ##### 备注
> 端口号：1880
>
> 需要安装插件：node-red-contrib-home-assistant-websocket

## 🔄 自动更新

```bash
docker run \
    --name WatchTower \
    --restart unless-stopped \
    --detach \
    --memory 512m \
    --cpus 0.7 \
    --net=host \
    --volume /var/run/docker.sock:/var/run/docker.sock \
    --env TZ="Asia/Shanghai" \
    containrrr/watchtower:latest \
    --cleanup
```

> ##### 备注
> 端口号：无
>
> 这个会更新当前Docker里跑的全部容器，如果不需要全部都更新，请自行配置

## 🐉 青龙面板

```bash
docker run \
    --detach \
    --restart unless-stopped \
    --name QingLong \
    --user root \
    --net=host \
    --memory 512m \
    --cpus 0.7 \
    --volume QingLong:/ql/data \
    whyour/qinglong:latest
```

> ##### 备注
> 端口号：5700
