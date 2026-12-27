"""Kitty watcher to confirm closing an OS window when multiple tabs/splits
are open OR any foreground/background command is running.

Kitty's built-in `confirm_os_window_close` only checks either window count
(positive values) or running programs (negative values), not both at once.
This watcher patches `Boss.confirm_os_window_close` on load so that:
  - 1 idle tab (no splits, no running/background commands): closes immediately.
  - Multiple tabs, multiple split panes, or any running command: asks first.
"""

from __future__ import annotations

import types
from typing import Any

from kitty.boss import Boss
from kitty.fast_data_types import get_options


def _confirm_os_window_close(self: Boss, os_window_id: int) -> None:
    tm = self.os_window_map.get(os_window_id)
    if tm is None:
        self.mark_os_window_for_close(os_window_id)
        return

    if (
        self.current_visual_select is not None
        and self.current_visual_select.os_window_id == os_window_id
    ):
        self.cancel_current_visual_select()

    # If a confirmation overlay is already open in this OS window, focus it.
    if tm.confirm_close_window_id:
        for tab in tm:
            for w in tab:
                if w.id == tm.confirm_close_window_id:
                    self.set_active_window(w, switch_os_window_if_needed=True)
                    return

    # Respect `confirm_os_window_close 0` if explicitly disabled in kitty.conf.
    q = get_options().confirm_os_window_close[0]
    if q == 0:
        self.mark_os_window_for_close(os_window_id)
        return

    active_window = tm.active_window
    windows = [w for tab in tm for w in tab]
    num_tabs = len(tm)
    num_windows = len(windows)
    running_msg, num_active_windows = self.close_windows_with_confirmation_msg(
        windows, active_window
    )

    needs_confirmation = (
        num_tabs > 1 or num_windows > 1 or num_active_windows > 0
    )
    if not needs_confirmation:
        self.mark_os_window_for_close(os_window_id)
        return

    reasons: list[str] = []
    if num_tabs > 1:
        reasons.append(f'It has {num_tabs} tabs open.')
    elif num_windows > 1:
        reasons.append(f'It has {num_windows} split panes open.')
    if running_msg:
        reasons.append(running_msg)

    msg = 'Are you sure you want to close this OS Window? ' + ' '.join(reasons)
    w = self.confirm(
        msg,
        self.handle_close_os_window_confirmation,
        os_window_id,
        window=active_window,
        confirm_on_accept=False,
        title='Close OS window',
    )
    tm.confirm_close_window_id = w.id


def on_load(boss: Boss, data: dict[str, Any]) -> None:
    if getattr(boss, '_nyverune_confirm_close_patched', False):
        return
    boss.confirm_os_window_close = types.MethodType(  # type: ignore[method-assign]
        _confirm_os_window_close, boss
    )
    boss._nyverune_confirm_close_patched = True  # type: ignore[attr-defined]
