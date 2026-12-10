import Clutter from 'gi://Clutter';
import Meta from 'gi://Meta';
import Shell from 'gi://Shell';
import St from 'gi://St';

import {Extension} from 'resource:///org/gnome/shell/extensions/extension.js';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';
import * as ModalDialog from 'resource:///org/gnome/shell/ui/modalDialog.js';
import * as Util from 'resource:///org/gnome/shell/misc/util.js';

// The same keys as the session mode of Hyprland, Sway and AeroSpace
// (keymap/keymap.json). GNOME has no modes, so a dialog that takes one key.
const ACCELERATOR = '<Super><Shift>e';

export default class SessionModeExtension extends Extension {
    enable() {
        // A raw accelerator needs no GSettings schema (nothing to compile).
        this._action = global.display.grab_accelerator(ACCELERATOR, Meta.KeyBindingFlags.NONE);
        if (this._action === Meta.KeyBindingAction.NONE) {
            console.warn(`session-mode: ${ACCELERATOR} is taken by another binding`);
            return;
        }
        this._name = Meta.external_binding_name_for_action(this._action);
        Main.wm.allowKeybinding(this._name, Shell.ActionMode.NORMAL | Shell.ActionMode.OVERVIEW);
        global.display.connectObject('accelerator-activated', (_display, action) => {
            if (action === this._action)
                this._open();
        }, this);
    }

    disable() {
        this._dialog?.close();
        global.display.disconnectObject(this);
        if (this._action && this._action !== Meta.KeyBindingAction.NONE) {
            global.display.ungrab_accelerator(this._action);
            Main.wm.allowKeybinding(this._name, Shell.ActionMode.NONE);
        }
        this._action = null;
    }

    _open() {
        if (this._dialog)
            return;
        const dialog = new ModalDialog.ModalDialog({destroyOnClose: true});
        this._dialog = dialog;
        dialog.contentLayout.add_child(new St.Label({
            text: 'Session',
            style_class: 'headline',
            x_align: Clutter.ActorAlign.CENTER,
        }));
        const act = fn => () => {
            dialog.close();
            fn();
        };
        dialog.setButtons([
            {label: 'Shut down  q', key: Clutter.KEY_q, action: act(() => Util.spawn(['systemctl', 'poweroff']))},
            {label: 'Restart  w', key: Clutter.KEY_w, action: act(() => Util.spawn(['systemctl', 'reboot']))},
            {label: 'Log out  e', key: Clutter.KEY_e, action: act(() => Util.spawn(['gnome-session-quit', '--logout', '--no-prompt']))},
            {label: 'Lock  l', key: Clutter.KEY_l, action: act(() => Main.screenShield.lock(true))},
            {label: 'Cancel  Esc', key: Clutter.KEY_Escape, action: () => dialog.close(), isDefault: true},
        ]);
        dialog.connect('destroy', () => {
            this._dialog = null;
        });
        dialog.open();
    }
}
