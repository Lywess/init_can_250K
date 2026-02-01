# CAN总线初始化实施计划

## 目标
在Ubuntu环境下实现开机自启动脚本，初始化4路CAN总线(can0, can1, can2, can3)，波特率设置为250K。

## 实施步骤

### 1. 脚本开发
- 创建CAN初始化脚本 `init_can.sh`
- 功能：加载CAN内核模块，设置can0-can3接口，波特率250K
- 添加错误处理和日志记录

### 2. Systemd服务配置
- 创建systemd服务文件 `init-can-250k.service`
- 配置为开机自启动
- 设置在网络服务之后启动

### 3. 安装说明
- 脚本安装路径: `/usr/local/bin/`
- 服务文件路径: `/etc/systemd/system/`
- 启用服务: `systemctl enable init-can-250k.service`

### 4. 依赖要求
- Ubuntu 18.04/20.04/22.04
- CAN内核模块 (can, can_raw, can_bcm)
- iproute2工具包

### 5. 测试验证
- 手动执行脚本验证
- 重启测试自动启动
- 使用`ip link show`和`candump`验证
