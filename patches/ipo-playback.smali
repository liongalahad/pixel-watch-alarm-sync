# Research prototype: invoke Google's existing haptic player at alarm firing.
# It respects ipo.o()/p() but skips the activity's smart-firing coroutine.
.method public final clocklabStartPlayback()V
    .locals 5
    iget-object v0, p0, Lipo;->f:Landroid/content/Context;
    invoke-virtual {v0}, Landroid/content/Context;->getApplicationContext()Landroid/content/Context;
    move-result-object v0
    check-cast v0, Lcom/google/android/wearable/deskclock/DeskClockMicroApp;
    invoke-virtual {v0}, Lcom/google/android/wearable/deskclock/DeskClockMicroApp;->d()Lhzz;
    move-result-object v0
    iget-object v0, v0, Lhzz;->dG:Lkgb;
    invoke-interface {v0}, Lkgb;->a()Ljava/lang/Object;
    move-result-object v0
    check-cast v0, Lirc;
    invoke-virtual {p0}, Lipo;->o()Z
    move-result v1
    invoke-virtual {p0}, Lipo;->p()Z
    move-result v2
    const/4 v3, 0x0
    invoke-virtual {v0, v1, v2, v3}, Lirc;->e(ZZLjava/lang/Runnable;)V
    return-void
.end method

.method public final clocklabStopPlayback()V
    .locals 1
    iget-object v0, p0, Lipo;->f:Landroid/content/Context;
    invoke-virtual {v0}, Landroid/content/Context;->getApplicationContext()Landroid/content/Context;
    move-result-object v0
    check-cast v0, Lcom/google/android/wearable/deskclock/DeskClockMicroApp;
    invoke-virtual {v0}, Lcom/google/android/wearable/deskclock/DeskClockMicroApp;->d()Lhzz;
    move-result-object v0
    iget-object v0, v0, Lhzz;->dG:Lkgb;
    invoke-interface {v0}, Lkgb;->a()Ljava/lang/Object;
    move-result-object v0
    check-cast v0, Lirc;
    invoke-virtual {v0}, Lirc;->d()V
    return-void
.end method

.method public static clocklabStartFromContext(Landroid/content/Context;)V
    .locals 1
    invoke-virtual {p0}, Landroid/content/Context;->getApplicationContext()Landroid/content/Context;
    move-result-object v0
    check-cast v0, Lcom/google/android/wearable/deskclock/DeskClockMicroApp;
    invoke-virtual {v0}, Lcom/google/android/wearable/deskclock/DeskClockMicroApp;->d()Lhzz;
    move-result-object v0
    iget-object v0, v0, Lhzz;->dN:Lkgb;
    invoke-interface {v0}, Lkgb;->a()Ljava/lang/Object;
    move-result-object v0
    check-cast v0, Lipo;
    invoke-virtual {v0}, Lipo;->clocklabStartPlayback()V
    return-void
.end method
