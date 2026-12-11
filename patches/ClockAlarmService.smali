.class public final Ldev/codex/clocklab/ClockAlarmService;
.super Landroid/app/Service;

.method public constructor <init>()V
    .locals 0
    invoke-direct {p0}, Landroid/app/Service;-><init>()V
    return-void
.end method

.method public onBind(Landroid/content/Intent;)Landroid/os/IBinder;
    .locals 1
    const/4 v0, 0x0
    return-object v0
.end method

.method public onStartCommand(Landroid/content/Intent;II)I
    .locals 3
    if-eqz p1, :stop
    const-string v0, "clocklab_notification"
    invoke-virtual {p1, v0}, Landroid/content/Intent;->getParcelableExtra(Ljava/lang/String;)Landroid/os/Parcelable;
    move-result-object v0
    check-cast v0, Landroid/app/Notification;
    if-eqz v0, :stop
    const v1, 0x434c01
    const/4 v2, 0x2
    invoke-virtual {p0, v1, v0, v2}, Ldev/codex/clocklab/ClockAlarmService;->startForeground(ILandroid/app/Notification;I)V
    invoke-static {p0}, Lipo;->clocklabStartFromContext(Landroid/content/Context;)V
    const/4 v0, 0x2
    return v0
  :stop
    invoke-virtual {p0}, Ldev/codex/clocklab/ClockAlarmService;->stopSelf()V
    const/4 v0, 0x2
    return v0
.end method
