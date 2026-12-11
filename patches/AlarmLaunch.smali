.class public final Ldev/codex/clocklab/AlarmLaunch;
.super Ljava/lang/Object;

# The foreground service continues to provide playback and notification actions
# even when Wear OS declines to open the alarm activity.
.method public static show(Landroid/content/Context;Landroid/content/Intent;)V
    .locals 7

    const-string v0, "notification"
    invoke-virtual {p0, v0}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v0
    check-cast v0, Landroid/app/NotificationManager;

    new-instance v1, Landroid/app/NotificationChannel;
    const-string v2, "clocklab_firing_alarm"
    const-string v3, "Alarm alerts"
    const/4 v4, 0x4
    invoke-direct {v1, v2, v3, v4}, Landroid/app/NotificationChannel;-><init>(Ljava/lang/String;Ljava/lang/CharSequence;I)V
    invoke-virtual {v0, v1}, Landroid/app/NotificationManager;->createNotificationChannel(Landroid/app/NotificationChannel;)V

    const/4 v1, 0x0
    const/high16 v3, 0xc000000
    invoke-static {}, Landroid/app/ActivityOptions;->makeBasic()Landroid/app/ActivityOptions;
    move-result-object v5
    const/4 v6, 0x1
    invoke-virtual {v5, v6}, Landroid/app/ActivityOptions;->setPendingIntentCreatorBackgroundActivityStartMode(I)Landroid/app/ActivityOptions;
    invoke-virtual {v5}, Landroid/app/ActivityOptions;->toBundle()Landroid/os/Bundle;
    move-result-object v5
    invoke-static {p0, v1, p1, v3, v5}, Landroid/app/PendingIntent;->getActivity(Landroid/content/Context;ILandroid/content/Intent;ILandroid/os/Bundle;)Landroid/app/PendingIntent;
    move-result-object v1

    new-instance v3, Landroid/app/Notification$Builder;
    invoke-direct {v3, p0, v2}, Landroid/app/Notification$Builder;-><init>(Landroid/content/Context;Ljava/lang/String;)V
    invoke-virtual {p0}, Landroid/content/Context;->getApplicationInfo()Landroid/content/pm/ApplicationInfo;
    move-result-object v2
    iget v2, v2, Landroid/content/pm/ApplicationInfo;->icon:I
    invoke-virtual {v3, v2}, Landroid/app/Notification$Builder;->setSmallIcon(I)Landroid/app/Notification$Builder;
    const-string v2, "Alarm"
    invoke-virtual {v3, v2}, Landroid/app/Notification$Builder;->setContentTitle(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;
    const-string v2, "Open alarm"
    invoke-virtual {v3, v2}, Landroid/app/Notification$Builder;->setContentText(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;
    const-string v2, "alarm"
    invoke-virtual {v3, v2}, Landroid/app/Notification$Builder;->setCategory(Ljava/lang/String;)Landroid/app/Notification$Builder;
    const/4 v2, 0x1
    invoke-virtual {v3, v2}, Landroid/app/Notification$Builder;->setAutoCancel(Z)Landroid/app/Notification$Builder;
    invoke-virtual {v3, v1}, Landroid/app/Notification$Builder;->setContentIntent(Landroid/app/PendingIntent;)Landroid/app/Notification$Builder;
    # Wear OS does not support full-screen notification intents. User-tapped
    # actions call Clock's own existing snooze and dismiss activity.
    new-instance v4, Landroid/content/Intent;
    const-class v5, Lcom/google/android/wearable/deskclock/firing/HandleDismissAlarmApiActivity;
    invoke-direct {v4, p0, v5}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V
    const-string v5, "android.intent.action.SNOOZE_ALARM"
    invoke-virtual {v4, v5}, Landroid/content/Intent;->setAction(Ljava/lang/String;)Landroid/content/Intent;
    const/4 v5, 0x1
    const/high16 v6, 0xc000000
    invoke-static {p0, v5, v4, v6}, Landroid/app/PendingIntent;->getActivity(Landroid/content/Context;ILandroid/content/Intent;I)Landroid/app/PendingIntent;
    move-result-object v4
    invoke-virtual {p0}, Landroid/content/Context;->getApplicationInfo()Landroid/content/pm/ApplicationInfo;
    move-result-object v5
    iget v5, v5, Landroid/content/pm/ApplicationInfo;->icon:I
    const-string v6, "Snooze"
    invoke-virtual {v3, v5, v6, v4}, Landroid/app/Notification$Builder;->addAction(ILjava/lang/CharSequence;Landroid/app/PendingIntent;)Landroid/app/Notification$Builder;
    new-instance v4, Landroid/content/Intent;
    const-class v6, Lcom/google/android/wearable/deskclock/firing/HandleDismissAlarmApiActivity;
    invoke-direct {v4, p0, v6}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V
    const-string v6, "android.intent.action.DISMISS_ALARM"
    invoke-virtual {v4, v6}, Landroid/content/Intent;->setAction(Ljava/lang/String;)Landroid/content/Intent;
    const/4 v6, 0x2
    const/high16 v2, 0xc000000
    invoke-static {p0, v6, v4, v2}, Landroid/app/PendingIntent;->getActivity(Landroid/content/Context;ILandroid/content/Intent;I)Landroid/app/PendingIntent;
    move-result-object v4
    const-string v6, "Dismiss"
    invoke-virtual {v3, v5, v6, v4}, Landroid/app/Notification$Builder;->addAction(ILjava/lang/CharSequence;Landroid/app/PendingIntent;)Landroid/app/Notification$Builder;
    invoke-virtual {v3}, Landroid/app/Notification$Builder;->build()Landroid/app/Notification;
    move-result-object v3
    new-instance v4, Landroid/content/Intent;
    const-class v5, Ldev/codex/clocklab/ClockAlarmService;
    invoke-direct {v4, p0, v5}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V
    const-string v5, "clocklab_notification"
    invoke-virtual {v4, v5, v3}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Landroid/os/Parcelable;)Landroid/content/Intent;
    invoke-virtual {p0, v4}, Landroid/content/Context;->startForegroundService(Landroid/content/Intent;)Landroid/content/ComponentName;
    invoke-static {p0, p1}, Ldev/codex/clocklab/AlarmLaunch;->openAlarmScreenIfAllowed(Landroid/content/Context;Landroid/content/Intent;)V
    return-void
.end method

.method private static openAlarmScreenIfAllowed(Landroid/content/Context;Landroid/content/Intent;)V
    .locals 2
    invoke-static {p0}, Landroid/provider/Settings;->canDrawOverlays(Landroid/content/Context;)Z
    move-result v0
    if-eqz v0, :done

    :try_start
    invoke-virtual {p0, p1}, Landroid/content/Context;->startActivity(Landroid/content/Intent;)V
    :try_end
    .catch Ljava/lang/SecurityException; {:try_start .. :try_end} :denied
    return-void

    :denied
    move-exception v0
    const-string v1, "ClockLabAlarm"
    const-string p1, "Alarm screen launch denied; foreground alarm remains active"
    invoke-static {v1, p1, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    :done
    return-void
.end method

.method public static cancel(Landroid/content/Context;)V
    .locals 2
    new-instance v0, Landroid/content/Intent;
    const-class v1, Ldev/codex/clocklab/ClockAlarmService;
    invoke-direct {v0, p0, v1}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V
    invoke-virtual {p0, v0}, Landroid/content/Context;->stopService(Landroid/content/Intent;)Z
    const-string v0, "notification"
    invoke-virtual {p0, v0}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v0
    check-cast v0, Landroid/app/NotificationManager;
    const v1, 0x434c01
    invoke-virtual {v0, v1}, Landroid/app/NotificationManager;->cancel(I)V
    return-void
.end method
