#!/usr/bin/env bash

ensure_swap() {
    local swap_file="/swapfile"

    if [[ -z "${SWAP_SIZE_MB:-}" ]]; then
        return 0
    fi

    if [[ -n "$(swapon --show --noheadings)" ]]; then
        return 0
    fi

    if [[ ! -f "$swap_file" ]]; then
        log_info "Creating ${SWAP_SIZE_MB}MB swap file"
        dd if=/dev/zero of="$swap_file" bs=1M count="$SWAP_SIZE_MB" status=none
        chmod 600 "$swap_file"
        mkswap "$swap_file" >/dev/null
    fi

    swapon "$swap_file"

    if ! grep -q "^$swap_file " /etc/fstab; then
        printf '%s none swap sw 0 0\n' "$swap_file" >> /etc/fstab
    fi

    log_info "Swap enabled on $swap_file"
}

ensure_zram() {
    local config_file="/etc/systemd/zram-generator.conf"
    local wanted_config

    if [[ -z "${ZRAM_SIZE_MB:-}" ]]; then
        return 0
    fi

    if ! dpkg -s systemd-zram-generator >/dev/null 2>&1; then
        log_info "Installing systemd-zram-generator"
        apt-get update >/dev/null
        apt-get install -y systemd-zram-generator >/dev/null
    fi

    wanted_config="$(printf '[zram0]\nzram-size = %s\ncompression-algorithm = zstd\nswap-priority = 100\n' "$ZRAM_SIZE_MB")"

    if [[ -f "$config_file" && "$(cat "$config_file")" == "$wanted_config" ]]; then
        return 0
    fi

    printf '%s\n' "$wanted_config" > "$config_file"
    systemctl daemon-reload
    systemctl restart systemd-zram-setup@zram0.service
    log_info "Compressed swap in memory enabled, ${ZRAM_SIZE_MB}MB"
}
