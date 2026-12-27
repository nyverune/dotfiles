#!/usr/bin/env bash
# ==============================================================================
# Nyverune Hyprland - Spotify Autostart & Connection Watchdog
#
# Behavior:
#   1. Waits for an active internet connection before launching Spotify and
#      starting playback (prevents Spotify from resetting the active playlist).
#   2. Launches Spotify silently into the configured special workspace and
#      verifies its window is moved there without stealing focus.
#   3. Monitors internet connectivity continuously while Spotify is running:
#      - If connectivity drops while Spotify is playing, pauses playback
#        immediately so Spotify does not reset the playlist/queue.
#      - When connectivity returns and stabilizes, resumes playback ONLY if
#        Spotify was playing when the connection dropped.
# ==============================================================================

set -u

# Configuration (can be overridden via environment variables for testing)
SPECIAL_WORKSPACE="${SPOTIFY_SPECIAL_WORKSPACE:-special:magic}"
ROUTE_CHECK_INTERVAL="${SPOTIFY_ROUTE_CHECK_INTERVAL:-1}"
PROBE_INTERVAL="${SPOTIFY_PROBE_INTERVAL:-4}"
OFFLINE_RETRY_INTERVAL="${SPOTIFY_OFFLINE_RETRY_INTERVAL:-2}"
STARTUP_SETTLE_SECS="${SPOTIFY_STARTUP_SETTLE_SECS:-2}"
RECONNECT_SETTLE_SECS="${SPOTIFY_RECONNECT_SETTLE_SECS:-3}"
BOOT_DELAY="${SPOTIFY_BOOT_DELAY:-1}"
PLAY_READY_DELAY="${SPOTIFY_PLAY_READY_DELAY:-2}"
PLAY_RETRY_COUNT="${SPOTIFY_PLAY_RETRY_COUNT:-6}"
PLAY_RETRY_INTERVAL="${SPOTIFY_PLAY_RETRY_INTERVAL:-1.5}"
PROBE_FAIL_THRESHOLD="${SPOTIFY_PROBE_FAIL_THRESHOLD:-1}"
WINDOW_WAIT_TIMEOUT="${SPOTIFY_WINDOW_WAIT_TIMEOUT:-30}"
MPRIS_WAIT_TIMEOUT="${SPOTIFY_MPRIS_WAIT_TIMEOUT:-30}"

LOCK_FILE="${SPOTIFY_LOCK_FILE:-${XDG_RUNTIME_DIR:-/tmp}/nyverune-spotify-autostart.lock}"
LOG_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/nyverune"
LOG_FILE="${SPOTIFY_LOG_FILE:-${LOG_DIR}/spotify-autostart.log}"

log() {
    printf '[%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*" >> "$LOG_FILE" 2>/dev/null || true
}

# Fast local check: verifies NetworkManager state (if active) and default route.
# Runs in milliseconds with zero external traffic to catch instant disconnects.
has_network_route() {
    if command -v nmcli >/dev/null 2>&1; then
        local nm_state
        nm_state="$(nmcli -t -f STATE general 2>/dev/null || true)"
        case "$nm_state" in
            disconnected|asleep|disconnecting)
                return 1
                ;;
        esac
    fi

    if command -v ip >/dev/null 2>&1; then
        ip route get 1.1.1.1 >/dev/null 2>&1 && return 0
        ip -6 route get 2606:4700:4700::1111 >/dev/null 2>&1 && return 0
        return 1
    fi

    return 0
}

# Active upstream reachability check across independent endpoints.
# Defeats silent WAN outages, captive portals, and ICMP-blocked networks.
has_internet_probe() {
    has_network_route || return 1

    if command -v curl >/dev/null 2>&1; then
        local http_code
        http_code="$(curl -s --connect-timeout 2 --max-time 2 -o /dev/null -w '%{http_code}' \
            https://clients3.google.com/generate_204 2>/dev/null || true)"
        if [[ "$http_code" == "204" ]]; then
            return 0
        fi

        if curl -fsS --connect-timeout 2 --max-time 2 -o /dev/null \
            https://apresolve.spotify.com 2>/dev/null; then
            return 0
        fi
    fi

    if command -v ping >/dev/null 2>&1; then
        ping -c 1 -W 1 1.1.1.1 >/dev/null 2>&1 && return 0
    fi

    return 1
}

# Waits for connectivity to remain stable for N seconds before proceeding.
wait_stable_online() {
    local settle_secs="$1"
    local elapsed=0

    while (( elapsed < settle_secs )); do
        sleep 1
        has_network_route || return 1
        elapsed=$((elapsed + 1))
    done

    has_internet_probe
}

spotify_is_running() {
    pgrep -x spotify >/dev/null 2>&1
}

spotify_status() {
    playerctl --player=spotify status 2>/dev/null
}

spotify_pause() {
    playerctl --player=spotify pause >/dev/null 2>&1 || true
    sleep 0.2
    if [[ "$(spotify_status || true)" == "Playing" ]]; then
        playerctl --player=spotify pause >/dev/null 2>&1 || true
    fi
}

# Attempts to start playback while verifying the connection stays online.
# Returns 0 if Spotify reached Playing (or exited), 1 if connection dropped.
spotify_play_if_online() {
    local attempt=0
    local status

    while (( attempt < PLAY_RETRY_COUNT )); do
        if ! has_internet_probe; then
            log "Connection dropped while attempting to start playback; aborting play"
            spotify_pause
            return 1
        fi

        status="$(spotify_status || true)"
        if [[ -z "$status" ]]; then
            return 0
        fi
        if [[ "$status" == "Playing" ]]; then
            return 0
        fi

        playerctl --player=spotify play >/dev/null 2>&1 || true
        sleep "$PLAY_RETRY_INTERVAL"

        status="$(spotify_status || true)"
        if [[ "$status" == "Playing" ]]; then
            return 0
        fi

        attempt=$((attempt + 1))
    done

    log "Spotify did not report Playing after ${PLAY_RETRY_COUNT} attempts (status: '$(spotify_status || true)')"
    return 0
}

find_spotify_window() {
    command -v hyprctl >/dev/null 2>&1 || return 1
    command -v jq >/dev/null 2>&1 || return 1

    hyprctl clients -j 2>/dev/null | jq -r '
        .[]
        | select(
            ((.class // "") | test("spotify"; "i"))
            or ((.initialClass // "") | test("spotify"; "i"))
          )
        | "\(.address)\t\(.workspace.name // "")"
    ' 2>/dev/null | head -n 1
}

move_spotify_to_special() {
    local deadline=$((SECONDS + WINDOW_WAIT_TIMEOUT))
    local entry addr ws

    while (( SECONDS < deadline )); do
        entry="$(find_spotify_window || true)"
        if [[ -n "$entry" ]]; then
            addr="${entry%%$'\t'*}"
            ws="${entry#*$'\t'}"
            if [[ "$ws" != "$SPECIAL_WORKSPACE" ]]; then
                log "Moving Spotify window ($addr) from '$ws' to '$SPECIAL_WORKSPACE'"
                hyprctl dispatch "hl.dsp.window.move({ workspace = \"${SPECIAL_WORKSPACE}\", window = \"address:${addr}\", follow = false })" >/dev/null 2>&1 || true
            else
                log "Spotify window ($addr) is already in '$SPECIAL_WORKSPACE'"
            fi
            return 0
        fi
        sleep 0.5
    done

    log "Timed out waiting for Spotify window in Hyprland"
    return 1
}

launch_spotify() {
    if spotify_is_running; then
        log "Spotify is already running; skipping launch"
        return 0
    fi

    log "Launching Spotify into '$SPECIAL_WORKSPACE'"
    if command -v hyprctl >/dev/null 2>&1; then
        if hyprctl dispatch "hl.dsp.exec_cmd(\"spotify\", { workspace = \"${SPECIAL_WORKSPACE} silent\" })" >/dev/null 2>&1; then
            return 0
        fi
    fi

    nohup spotify >/dev/null 2>&1 &
}

wait_for_spotify_mpris() {
    local deadline=$((SECONDS + MPRIS_WAIT_TIMEOUT))

    while (( SECONDS < deadline )); do
        if spotify_status >/dev/null 2>&1; then
            return 0
        fi
        sleep 0.5
    done

    log "Timed out waiting for Spotify MPRIS interface"
    return 1
}

wait_for_initial_connection() {
    if has_internet_probe; then
        return 0
    fi

    log "No internet connection at startup; waiting before launching Spotify..."
    while true; do
        while ! has_internet_probe; do
            sleep "$OFFLINE_RETRY_INTERVAL"
        done

        log "Internet detected; waiting ${STARTUP_SETTLE_SECS}s to stabilize..."
        if wait_stable_online "$STARTUP_SETTLE_SECS"; then
            log "Internet connection stabilized"
            return 0
        fi
        log "Connection unstable during startup settle; continuing to wait..."
    done
}

run_watchdog() {
    local auto_paused="${1:-false}"
    local is_online="true"
    if [[ "$auto_paused" == "true" ]]; then
        is_online="false"
    fi
    local consecutive_fails=0
    local last_probe_time="$SECONDS"
    local status_before status_now offline_detected

    log "Entering connection watchdog loop (is_online=${is_online}, auto_paused=${auto_paused})"

    while true; do
        if [[ "$is_online" == "true" ]]; then
            # Avoid unnecessary probes when Spotify is not running and no resume is pending
            if ! spotify_is_running && [[ "$auto_paused" != "true" ]]; then
                sleep "$OFFLINE_RETRY_INTERVAL"
                continue
            fi

            # Snapshot playback state BEFORE running any blocking probe
            status_before="$(spotify_status || true)"
            offline_detected="false"

            if ! has_network_route; then
                offline_detected="true"
            elif (( SECONDS - last_probe_time >= PROBE_INTERVAL )); then
                last_probe_time="$SECONDS"
                if has_internet_probe; then
                    consecutive_fails=0
                else
                    consecutive_fails=$((consecutive_fails + 1))
                    if (( consecutive_fails >= PROBE_FAIL_THRESHOLD )); then
                        offline_detected="true"
                    fi
                fi
            fi

            if [[ "$offline_detected" == "true" ]]; then
                is_online="false"
                consecutive_fails=0
                status_now="$(spotify_status || true)"

                if [[ "$status_now" == "Playing" || "$status_before" == "Playing" ]]; then
                    log "Connection lost while Spotify was playing; pausing playback"
                    spotify_pause
                    auto_paused="true"
                else
                    log "Connection lost while Spotify was not playing (status: '${status_now:-not running}')"
                    auto_paused="false"
                fi
            fi

            sleep "$ROUTE_CHECK_INTERVAL"
        else
            # Clear pending resume if the user closed Spotify while offline
            if [[ "$auto_paused" == "true" ]] && ! spotify_is_running; then
                log "Spotify closed while offline; clearing pending auto-resume"
                auto_paused="false"
            fi

            if has_internet_probe; then
                log "Connection restored; waiting ${RECONNECT_SETTLE_SECS}s to stabilize..."
                if wait_stable_online "$RECONNECT_SETTLE_SECS"; then
                    is_online="true"
                    last_probe_time="$SECONDS"
                    consecutive_fails=0

                    if [[ "$auto_paused" == "true" ]]; then
                        status_now="$(spotify_status || true)"
                        if [[ "$status_now" == "Paused" || "$status_now" == "Stopped" ]]; then
                            log "Resuming Spotify playback (was playing before disconnect)"
                            if spotify_play_if_online; then
                                auto_paused="false"
                            else
                                is_online="false"
                            fi
                        else
                            log "Skipping auto-resume (Spotify status is '${status_now:-not running}')"
                            auto_paused="false"
                        fi
                    fi
                    continue
                fi
                log "Connection dropped again during reconnect settle"
            fi

            sleep "$OFFLINE_RETRY_INTERVAL"
        fi
    done
}

main() {
    mkdir -p "$LOG_DIR" 2>/dev/null || true
    : > "$LOG_FILE" 2>/dev/null || true

    # Enforce single running instance
    exec 9>"$LOCK_FILE"
    if ! flock -n 9; then
        exit 0
    fi

    if ! command -v spotify >/dev/null 2>&1; then
        log "spotify binary not found in PATH; exiting"
        exit 0
    fi

    if ! command -v playerctl >/dev/null 2>&1; then
        log "playerctl binary not found in PATH; exiting"
        exit 0
    fi

    log "Starting Spotify autostart manager (workspace=${SPECIAL_WORKSPACE})"

    # Give Hyprland/PipeWire/keyring a moment to initialize on fresh login
    sleep "$BOOT_DELAY"

    # Wait until internet is confirmed available before launching Spotify
    wait_for_initial_connection

    local was_already_running="false"
    if spotify_is_running; then
        was_already_running="true"
    fi

    launch_spotify
    move_spotify_to_special || true

    local pending_resume="false"
    if [[ "$was_already_running" == "false" ]]; then
        if wait_for_spotify_mpris; then
            sleep "$PLAY_READY_DELAY"
            log "Triggering initial Spotify playback"
            if ! spotify_play_if_online; then
                pending_resume="true"
            fi
        fi
    fi

    run_watchdog "$pending_resume"
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    main "$@"
fi
