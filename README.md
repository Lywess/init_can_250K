# init_can_250K

Ubuntu环境下CAN总线初始化脚本，实现开机自启动并配置4路CAN线(can0-can3)，波特率250K。

## 文件说明

- `init_can.sh` - CAN初始化脚本
- `init-can-250k.service` - systemd服务文件
- `PLAN.md` - 实施计划文档

## 系统要求

- Ubuntu 18.04/20.04/22.04/24.04
- CAN硬件支持 (SocketCAN)
- root权限

## 依赖安装

```bash
# 安装CAN工具
sudo apt-get update
sudo apt-get install -y can-utils iproute2

# 确保CAN内核模块可用
sudo modprobe can
sudo modprobe can_raw
sudo modprobe can_bcm
```

## 安装步骤

### 1. 复制脚本到系统目录

```bash
sudo cp init_can.sh /usr/local/bin/
sudo chmod +x /usr/local/bin/init_can.sh
```

### 2. 安装systemd服务

```bash
sudo cp init-can-250k.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable init-can-250k.service
```

### 3. 启动服务（立即生效）

```bash
sudo systemctl start init-can-250k.service
```

## 使用方法

### 查看服务状态

```bash
sudo systemctl status init-can-250k.service
```

### 查看CAN接口状态

```bash
ip -details link show type can
```

### 查看日志

```bash
sudo journalctl -u init-can-250k.service
# 或
cat /var/log/init_can.log
```

### 手动执行脚本

```bash
sudo /usr/local/bin/init_can.sh
```

## 测试CAN通信

```bash
# 在can0上发送测试帧
cansend can0 123#DEADBEEF

# 在can1上监听
candump can1
```

## 故障排除

### 接口不存在
确保CAN硬件已正确连接并加载了相应的驱动模块。

### 权限错误
脚本必须以root权限运行。

### 服务启动失败
检查日志获取详细信息：
```bash
sudo journalctl -u init-can-250k.service -n 50
```

## 卸载

```bash
sudo systemctl stop init-can-250k.service
sudo systemctl disable init-can-250k.service
sudo rm /etc/systemd/system/init-can-250k.service
sudo rm /usr/local/bin/init_can.sh
sudo systemctl daemon-reload
```

## License

MIT
