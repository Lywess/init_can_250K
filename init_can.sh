#!/bin/bash

# CAN总线初始化脚本
# 初始化4路CAN线(can0, can1, can2, can3)，波特率250K
# 用于Ubuntu系统开机自启动

set -e

LOG_FILE="/var/log/init_can.log"
CAN_INTERFACES=("can0" "can1" "can2" "can3")
BITRATE=250000

# 日志函数
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# 加载CAN内核模块
load_modules() {
    log "Loading CAN kernel modules..."
    
    modprobe can || { log "ERROR: Failed to load can module"; return 1; }
    modprobe can_raw || { log "ERROR: Failed to load can_raw module"; return 1; }
    modprobe can_bcm || { log "ERROR: Failed to load can_bcm module"; return 1; }
    
    log "CAN kernel modules loaded successfully"
}

# 初始化单个CAN接口
init_can_interface() {
    local iface=$1
    
    log "Initializing $iface..."
    
    # 检查接口是否存在
    if ip link show "$iface" &>/dev/null; then
        # 如果接口已存在，先关闭
        ip link set "$iface" down 2>/dev/null || true
    fi
    
    # 设置CAN接口参数
    ip link set "$iface" type can bitrate "$BITRATE" || {
        log "ERROR: Failed to set bitrate for $iface"
        return 1
    }
    
    # 启动接口
    ip link set "$iface" up || {
        log "ERROR: Failed to bring up $iface"
        return 1
    }
    
    log "$iface initialized successfully at ${BITRATE}bps"
}

# 主函数
main() {
    log "=========================================="
    log "Starting CAN initialization"
    log "Target interfaces: ${CAN_INTERFACES[*]}"
    log "Bitrate: ${BITRATE}bps"
    log "=========================================="
    
    # 检查root权限
    if [[ $EUID -ne 0 ]]; then
        log "ERROR: This script must be run as root"
        exit 1
    fi
    
    # 加载内核模块
    load_modules || exit 1
    
    # 初始化所有CAN接口
    local failed=0
    for iface in "${CAN_INTERFACES[@]}"; do
        if ! init_can_interface "$iface"; then
            ((failed++))
            log "WARNING: Failed to initialize $iface"
        fi
    done
    
    # 验证结果
    log "=========================================="
    log "CAN interfaces status:"
    ip -details link show type can 2>/dev/null | tee -a "$LOG_FILE" || true
    log "=========================================="
    
    if [[ $failed -eq 0 ]]; then
        log "CAN initialization completed successfully"
        exit 0
    else
        log "CAN initialization completed with $failed failures"
        exit 1
    fi
}

# 执行主函数
main "$@"
