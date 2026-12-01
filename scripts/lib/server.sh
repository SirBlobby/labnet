#!/usr/bin/env bash

LIBRARY_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "$LIBRARY_DIR/common.sh"
source "$LIBRARY_DIR/templates.sh"
source "$LIBRARY_DIR/swap.sh"
source "$LIBRARY_DIR/packages.sh"
source "$LIBRARY_DIR/docker.sh"
source "$LIBRARY_DIR/gpu.sh"
source "$LIBRARY_DIR/netbird.sh"
source "$LIBRARY_DIR/stacks.sh"
source "$LIBRARY_DIR/schedule.sh"

install_server() {
    require_root
    umask 022
    load_server_env "$1"
    require_command git
    ensure_swap
    ensure_zram
    update_system_packages
    ensure_docker
    ensure_gpu_support
    ensure_netbird_client
    ensure_docker_waits_for_netbird
    ensure_networks
    deploy_all_stacks
    install_update_timer
    log_info "Install finished for $SERVER_NAME"
}

print_update_usage() {
    printf 'Usage: update.sh [--files-only]\n\n'
    printf '  --files-only  Update compose, config and .env files without upgrading packages,\n'
    printf '                pulling images or restarting stacks\n'
    printf '  -h, --help    Show this help\n'
}

parse_update_options() {
    FILES_ONLY=false

    while [[ $# -gt 0 ]]; do
        case "$1" in
            --files-only)
                FILES_ONLY=true
                ;;
            -h | --help)
                print_update_usage
                exit 0
                ;;
            *)
                print_update_usage >&2
                fail "Unknown option: $1"
                ;;
        esac
        shift
    done
}

update_server_files() {
    prepare_all_stacks
    log_info "Files updated for $SERVER_NAME, stacks were not restarted"
}

update_server() {
    local server_dir="$1"
    shift

    parse_update_options "$@"
    require_root
    umask 022
    load_server_env "$server_dir"

    if [[ "$FILES_ONLY" == true ]]; then
        update_server_files
        return 0
    fi

    ensure_zram
    update_system_packages
    ensure_docker_waits_for_netbird
    ensure_networks
    deploy_all_stacks
    prune_unused_images
    log_info "Update finished for $SERVER_NAME"
}
