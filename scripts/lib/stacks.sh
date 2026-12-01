#!/usr/bin/env bash

sync_stack_files() {
    local source_dir="$1"
    local target_dir="$2"
    local source_file relative_path target_file

    while IFS= read -r -d '' source_file; do
        relative_path="${source_file#"$source_dir"/}"
        target_file="$target_dir/$relative_path"
        mkdir -p "$(dirname "$target_file")"
        cp "$source_file" "$target_file"
        make_readable "$target_dir" "$target_file"
    done < <(find "$source_dir" -path "$source_dir/hooks" -prune -o -type f ! -name '*.example' -print0)
}

# Containers often read config as a non root user (postgres runs as uid 999),
# so copied files and their folders must be readable by everyone, whatever
# the umask of root is. Secrets (.env, rendered templates) stay at 600.
make_readable() {
    local target_dir="$1"
    local path="$2"

    chmod go+rX "$path"
    path="$(dirname "$path")"
    while [[ "$path" == "$target_dir"* ]]; do
        chmod go+rx "$path"
        [[ "$path" == "$target_dir" ]] && break
        path="$(dirname "$path")"
    done
}

run_stack_hook() {
    local source_dir="$1"
    local target_dir="$2"
    local hook_file="$source_dir/hooks/after-deploy.sh"

    if [[ -f "$hook_file" ]]; then
        bash "$hook_file" "$target_dir"
    fi
}

prepare_stack() {
    local stack_name="$1"
    local source_dir="$SERVER_DIR/stacks/$stack_name"
    local target_dir="$STACKS_DIR/$stack_name"

    if [[ ! -f "$source_dir/compose.yaml" ]]; then
        fail "Stack $stack_name has no compose.yaml in $source_dir"
    fi

    log_info "Updating files of $stack_name"
    mkdir -p "$target_dir"
    sync_stack_files "$source_dir" "$target_dir"
    create_missing_templates "$source_dir" "$target_dir"
    build_stack_env "$source_dir" "$target_dir"
}

is_manual_stack() {
    local stack_name="$1"
    local manual_stack_names manual_stack_name

    read -ra manual_stack_names <<< "${MANUAL_STACKS:-}"
    for manual_stack_name in "${manual_stack_names[@]}"; do
        if [[ "$manual_stack_name" == "$stack_name" ]]; then
            return 0
        fi
    done
    return 1
}

deploy_stack() {
    local stack_name="$1"
    local source_dir="$SERVER_DIR/stacks/$stack_name"
    local target_dir="$STACKS_DIR/$stack_name"

    prepare_stack "$stack_name"
    if is_manual_stack "$stack_name"; then
        log_info "Not starting $stack_name, it is in MANUAL_STACKS"
        return 0
    fi

    log_info "Deploying $stack_name"
    start_stack "$target_dir"
    run_stack_hook "$source_dir" "$target_dir"
}

for_each_stack() {
    local stack_action="$1"
    local stack_names stack_name

    if [[ "$(realpath -m "$STACKS_DIR")" == "$(realpath -m "$SERVER_DIR/stacks")" ]]; then
        fail "STACKS_DIR must be outside the repository"
    fi

    mkdir -p "$STACKS_DIR"
    read -ra stack_names <<< "$STACKS"

    for stack_name in "${stack_names[@]}"; do
        "$stack_action" "$stack_name"
    done
}

deploy_all_stacks() {
    for_each_stack deploy_stack
}

prepare_all_stacks() {
    for_each_stack prepare_stack
}
