/* eslint camelcase: ["error", { properties: "never", allow: ["^script_"] }] */

import Clutter from 'gi://Clutter';
import Gio from 'gi://Gio';
import GLib from 'gi://GLib';
import Meta from 'gi://Meta';
import Shell from 'gi://Shell';

import * as BackgroundMenu from
    'resource:///org/gnome/shell/ui/backgroundMenu.js';
import * as BoxPointer from
    'resource:///org/gnome/shell/ui/boxpointer.js';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';
import * as Scripting from 'resource:///org/gnome/shell/ui/scripting.js';

Gio._promisify(Shell.Screenshot.prototype, 'screenshot');

const OUTPUT_DIR = GLib.getenv('STILLGLASS_GALLERY_OUTPUT_DIR');
const BTN_RIGHT = Clutter.BUTTON_SECONDARY;
const POPUP_TYPES = new Set([
    Meta.WindowType.MENU,
    Meta.WindowType.DROPDOWN_MENU,
    Meta.WindowType.POPUP_MENU,
    Meta.WindowType.COMBO,
].filter(type => type !== undefined));

let galleryCaptured = false;

function requireOutputDirectory() {
    if (!OUTPUT_DIR || !GLib.path_is_absolute(OUTPUT_DIR)) {
        throw new Error(
            'STILLGLASS_GALLERY_OUTPUT_DIR must be an absolute path');
    }

    const output = Gio.File.new_for_path(OUTPUT_DIR);
    if (output.query_file_type(Gio.FileQueryInfoFlags.NONE, null) !==
        Gio.FileType.DIRECTORY)
        throw new Error(`Gallery output directory is missing: ${OUTPUT_DIR}`);
}

function ensureDirectory(file) {
    try {
        file.make_directory_with_parents(null);
    } catch (error) {
        if (!error.matches(Gio.IOErrorEnum, Gio.IOErrorEnum.EXISTS))
            throw error;
    }
}

function writeFixtureFile(parent, name, contents) {
    parent.get_child(name).replace_contents(
        contents,
        null,
        false,
        Gio.FileCreateFlags.REPLACE_DESTINATION,
        null);
}

function createFixture() {
    const runtimeDir = GLib.getenv('XDG_RUNTIME_DIR');
    if (!runtimeDir || !GLib.path_is_absolute(runtimeDir))
        throw new Error('Nested XDG_RUNTIME_DIR is unavailable');

    const root = Gio.File.new_for_path(GLib.build_filenamev([
        runtimeDir,
        `stillglass-readme-gallery-${GLib.get_real_time()}`,
    ]));
    const showcase = root.get_child('Stillglass Showcase');
    ensureDirectory(showcase);

    for (const name of [
        'Design',
        'Documents',
        'Icons',
        'Packages',
        'Wallpapers',
    ])
        ensureDirectory(showcase.get_child(name));

    writeFixtureFile(
        showcase,
        'README.md',
        '# Stillglass Showcase\n\nSynthetic content for the F5 gallery.\n');
    writeFixtureFile(
        showcase,
        'Design tokens.txt',
        'Glass, spacing, typography and iconography.\n');
    writeFixtureFile(
        showcase,
        'Release checklist.txt',
        'Stage, test, inspect, publish.\n');

    return {root, showcase};
}

function removeTree(file) {
    if (file.query_file_type(Gio.FileQueryInfoFlags.NOFOLLOW_SYMLINKS, null) ===
        Gio.FileType.DIRECTORY) {
        const enumerator = file.enumerate_children(
            'standard::name',
            Gio.FileQueryInfoFlags.NOFOLLOW_SYMLINKS,
            null);
        let info;
        while ((info = enumerator.next_file(null)) !== null)
            removeTree(file.get_child(info.get_name()));
        enumerator.close(null);
    }
    file.delete(null);
}

async function waitUntil(predicate, attempts = 200) {
    const value = predicate();
    if (value || attempts <= 1)
        return value;

    await Scripting.sleep(50);
    return waitUntil(predicate, attempts - 1);
}

async function capture(name) {
    await Scripting.waitLeisure();
    await Scripting.sleep(250);

    const target = Gio.File.new_for_path(
        GLib.build_filenamev([OUTPUT_DIR, name]));
    const stream = target.replace(
        null,
        false,
        Gio.FileCreateFlags.REPLACE_DESTINATION,
        null);
    try {
        const screenshot = new Shell.Screenshot();
        await screenshot.screenshot(false, stream);
    } finally {
        stream.close(null);
    }
}

function isNautilus(window) {
    return [
        window.get_gtk_application_id?.(),
        window.get_wm_class?.(),
        window.get_wm_class_instance?.(),
    ].filter(Boolean).some(identity =>
        identity.toLowerCase().includes('nautilus'));
}

function findNautilusWindow() {
    return global.get_window_actors()
        .map(actor => actor.meta_window)
        .find(window =>
            isNautilus(window) &&
            window.get_window_type() === Meta.WindowType.NORMAL &&
            window.get_title()?.includes('Stillglass Showcase'));
}

function findNautilusPopup(parent) {
    return global.get_window_actors()
        .map(actor => actor.meta_window)
        .find(window =>
            POPUP_TYPES.has(window.get_window_type?.()) &&
            window.get_transient_for?.() === parent);
}

async function launchNautilus(fixtureRoot, showcase) {
    const launcher = new Gio.SubprocessLauncher({
        flags: Gio.SubprocessFlags.NONE,
    });
    launcher.setenv('HOME', fixtureRoot.get_path(), true);
    launcher.spawnv([
        'nautilus',
        '--new-window',
        showcase.get_path(),
    ]);

    const window = await waitUntil(findNautilusWindow);
    if (!window)
        throw new Error('Staged Nautilus showcase window did not appear');

    window.unmaximize();
    await Scripting.sleep(250);
    window.move_resize_frame(true, 310, 100, 660, 560);
    await Scripting.sleep(500);
    window.activate(global.get_current_time());
    await Scripting.sleep(250);

    const seat = global.stage.context.get_backend().get_default_seat();
    const keyboard = seat.create_virtual_device(
        Clutter.InputDeviceType.KEYBOARD_DEVICE);
    let time = GLib.get_monotonic_time();
    keyboard.notify_keyval(time, Clutter.KEY_F9, Clutter.KeyState.PRESSED);
    keyboard.notify_keyval(
        time + 1000,
        Clutter.KEY_F9,
        Clutter.KeyState.RELEASED);
    await Scripting.sleep(350);
    await Scripting.waitLeisure();
    return window;
}

async function openNautilusContextMenu(window) {
    const seat = global.stage.context.get_backend().get_default_seat();
    const pointer = seat.create_virtual_device(
        Clutter.InputDeviceType.POINTER_DEVICE);
    const frame = window.get_frame_rect();
    const points = [
        [frame.x + 330, frame.y + 165],
        [frame.x + 470, frame.y + 165],
        [frame.x + 610, frame.y + 165],
        [frame.x + frame.width - 160, frame.y + frame.height - 140],
    ];

    for (const [x, y] of points) {
        let time = GLib.get_monotonic_time();
        pointer.notify_absolute_motion(time, x, y);
        await Scripting.sleep(80);
        time = GLib.get_monotonic_time();
        pointer.notify_button(time, BTN_RIGHT, Clutter.ButtonState.PRESSED);
        pointer.notify_button(
            time + 1000,
            BTN_RIGHT,
            Clutter.ButtonState.RELEASED);

        const popup = await waitUntil(
            () => findNautilusPopup(window), 20);
        if (popup)
            return popup;
    }

    throw new Error('Staged Nautilus context menu did not open');
}

function getBusOwnerPid(name) {
    try {
        const reply = Gio.DBus.session.call_sync(
            'org.freedesktop.DBus',
            '/org/freedesktop/DBus',
            'org.freedesktop.DBus',
            'GetConnectionUnixProcessID',
            new GLib.Variant('(s)', [name]),
            new GLib.VariantType('(u)'),
            Gio.DBusCallFlags.NONE,
            -1,
            null);
        return reply.deepUnpack()[0];
    } catch (error) {
        if (error.matches(Gio.DBusError, Gio.DBusError.NAME_HAS_NO_OWNER))
            return null;
        throw error;
    }
}

async function stopBusService(name) {
    const pid = getBusOwnerPid(name);
    if (pid === null)
        return;

    const process = Gio.Subprocess.new(
        ['/usr/bin/kill', '-TERM', `${pid}`],
        Gio.SubprocessFlags.NONE);
    if (!process.wait_check(null))
        throw new Error(`Unable to stop private service: ${name}`);
    if (!await waitUntil(() => getBusOwnerPid(name) === null))
        throw new Error(`Private service did not stop: ${name}`);
}

async function stopNautilus() {
    await stopBusService('org.gnome.NautilusPreviewer');
    await stopBusService('org.gnome.Nautilus');
    await stopBusService('org.freedesktop.FileManager1');
    if (!await waitUntil(() => !global.get_window_actors()
        .map(actor => actor.meta_window)
        .some(isNautilus)))
        throw new Error('Staged Nautilus window did not close');
}

export async function run() {
    Scripting.defineScriptEvent(
        'galleryCaptured',
        'README gallery was captured from the isolated F5 stage');
    requireOutputDirectory();

    await Scripting.waitLeisure();
    Main.overview.hide();
    await Scripting.waitLeisure();

    await capture('desktop-and-dock.png');

    const dateMenu = Main.panel.statusArea.dateMenu.menu;
    dateMenu.open(BoxPointer.PopupAnimation.NONE);
    await capture('calendar-and-notifications.png');
    dateMenu.close(BoxPointer.PopupAnimation.NONE);
    await Scripting.waitLeisure();

    const backgroundMenu = new BackgroundMenu.BackgroundMenu(Main.layoutManager);
    try {
        Main.layoutManager.setDummyCursorGeometry(940, 420, 0, 0);
        backgroundMenu.open(BoxPointer.PopupAnimation.NONE);
        await capture('desktop-context-menu.png');
    } finally {
        backgroundMenu.destroy();
    }

    const fixture = createFixture();
    try {
        await stopNautilus();
        const nautilusWindow = await launchNautilus(
            fixture.root, fixture.showcase);
        await capture('files-and-icons.png');

        Main.overview.show();
        await capture('overview-and-dock.png');

        Main.overview.hide();
        await Scripting.waitLeisure();
        await Scripting.sleep(500);

        await openNautilusContextMenu(nautilusWindow);
        await capture('file-context-menu.png');
        await stopNautilus();
        await Scripting.sleep(300);

        Main.overview.show();
        await Scripting.waitLeisure();

        const showApps =
            Main.stillglassDockHost.manager.mainDock.dash.showAppsButton;
        showApps.checked = true;
        await capture('application-grid.png');
        showApps.checked = false;
        await Scripting.waitLeisure();
        Main.overview.hide();
        await Scripting.waitLeisure();
        await Scripting.sleep(500);
    } finally {
        removeTree(fixture.root);
    }

    Scripting.scriptEvent('galleryCaptured');
}

export function script_galleryCaptured() {
    galleryCaptured = true;
}

export function finish() {
    if (!galleryCaptured)
        throw new Error('README gallery capture did not finish');
}
