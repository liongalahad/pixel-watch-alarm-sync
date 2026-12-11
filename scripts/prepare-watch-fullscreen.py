#!/usr/bin/env python3
"""Patch a copied decoded watch clone tree; never mutates the source tree."""
import pathlib, sys

if len(sys.argv) != 2:
    raise SystemExit('usage: prepare-watch-fullscreen.py DECODED_WATCH_COPY')
tree = pathlib.Path(sys.argv[1]).resolve()
root = pathlib.Path(__file__).resolve().parent.parent
manifest = tree / 'AndroidManifest.xml'
ipo = tree / 'smali/ipo.smali'
text = manifest.read_text()
if 'package="dev.codex.clocklab"' not in text:
    raise SystemExit('expected experimental watch clone package')
permission = '<uses-permission android:name="android.permission.USE_FULL_SCREEN_INTENT"/>'
if permission not in text:
    anchor = '    <uses-permission android:name="android.permission.VIBRATE"/>'
    if text.count(anchor) != 1:
        raise SystemExit('unexpected manifest')
    manifest.write_text(text.replace(anchor, '    '+permission+'\n'+anchor, 1))
text = manifest.read_text()
media = '<uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK"/>'
if media not in text:
    anchor = '    <uses-permission android:name="android.permission.FOREGROUND_SERVICE"/>'
    if text.count(anchor) != 1:
        raise SystemExit('unexpected foreground permission')
    text = text.replace(anchor, anchor+'\n    '+media, 1)
service = '<service android:name="dev.codex.clocklab.ClockAlarmService" android:exported="false" android:foregroundServiceType="mediaPlayback"/>'
if service not in text:
    anchor = '    <application '
    if text.count(anchor) != 1:
        raise SystemExit('unexpected application manifest')
    pos = text.index('>', text.index(anchor))+1
    text = text[:pos]+'\n        '+service+text[pos:]
manifest.write_text(text)
code = ipo.read_text()
old = '    invoke-virtual {v2, v4}, Landroid/content/Context;->startActivity(Landroid/content/Intent;)V'
new = '    invoke-static {v2, v4}, Ldev/codex/clocklab/AlarmLaunch;->show(Landroid/content/Context;Landroid/content/Intent;)V'
if code.count(old) != 1:
    raise SystemExit('unexpected firing activity launch count')
code = code.replace(old, new, 1)
old_stop = """    if-eqz v2, :cond_14

    goto/16 :goto_e"""
new_stop = """    if-eqz v2, :cond_14

    iget-object v4, v0, Lipo;->f:Landroid/content/Context;

    invoke-static {v4}, Ldev/codex/clocklab/AlarmLaunch;->cancel(Landroid/content/Context;)V

    invoke-virtual {v0}, Lipo;->clocklabStopPlayback()V

    goto/16 :goto_e"""
if code.count(old_stop) != 1:
    raise SystemExit('unexpected alarm dismissal path')
ipo.write_text(code.replace(old_stop, new_stop, 1) + "\n" + (root/"patches/ipo-playback.smali").read_text())
dest = tree / 'smali/dev/codex/clocklab/AlarmLaunch.smali'
dest.parent.mkdir(parents=True, exist_ok=True)
dest.write_text((root/'patches/AlarmLaunch.smali').read_text())
(dest.parent/'ClockAlarmService.smali').write_text((root/'patches/ClockAlarmService.smali').read_text())
# The Alarm launcher subclasses ShowAlarmsActivity. Request permission from
# its foreground lifecycle so services and firing activities never prompt.
if 'android:name="android.permission.POST_NOTIFICATIONS"' not in text:
    raise SystemExit('expected watch notification permission declaration')
alarm_list = tree / 'smali/com/google/android/wearable/deskclock/alarm/ShowAlarmsActivity.smali'
code = alarm_list.read_text()
old_resume = '.method protected final onResume()V\n    .locals 6\n\n    invoke-super {p0}, Lcg;->onResume()V'
if code.count(old_resume) != 1:
    raise SystemExit('unexpected watch Alarm activity resume hook')
permission_request = '    invoke-static {p0}, Ldev/codex/clocklab/AlarmNotificationPermission;->requestOnce(Landroid/app/Activity;)V'
alarm_list.write_text(code.replace(old_resume, old_resume+'\n\n'+permission_request, 1))
(dest.parent/'AlarmNotificationPermission.smali').write_text((root/'patches/AlarmNotificationPermission.smali').read_text())
# Clock periodically removes channels outside its built-in allowlist. Preserve
# only our channel; otherwise its cleanup deletes the alarm notification.
hpm = tree / 'smali/hpm.smali'
code = hpm.read_text()
old_cleanup = "    invoke-virtual {v0, v3}, Landroid/app/NotificationManager;->deleteNotificationChannel(Ljava/lang/String;)V"
new_cleanup = """    const-string v5, "clocklab_firing_alarm"

    invoke-virtual {v5, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    if-nez v5, :cond_0

""" + old_cleanup
if code.count(old_cleanup) != 1:
    raise SystemExit('unexpected notification cleanup count')
hpm.write_text(code.replace(old_cleanup, new_cleanup, 1))
# This hidden system setting is unreadable to a non-system clone on Wear OS.
# Preserve the API's default value instead of crashing the alarm activity.
activity = tree / 'smali_classes2/com/google/android/wearable/deskclock/firing/FiringAlarmActivity.smali'
code = activity.read_text()
old_gesture = """    const-string v9, "gesture_customize_alarm_primary_action"

    const/4 v10, 0x0

    invoke-static {v8, v9, v10}, Landroid/provider/Settings$Global;->getInt(Landroid/content/ContentResolver;Ljava/lang/String;I)I

    move-result v8"""
if code.count(old_gesture) != 1:
    raise SystemExit('unexpected alarm gesture setting')
activity.write_text(code.replace(old_gesture, '    const/4 v8, 0x0', 1))
print('prepared offline full-screen alarm prototype')
