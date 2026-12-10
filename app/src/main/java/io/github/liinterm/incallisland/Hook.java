package io.github.liinterm.incallisland;

import de.robv.android.xposed.IXposedHookLoadPackage;
import de.robv.android.xposed.XC_MethodHook;
import de.robv.android.xposed.XposedBridge;
import de.robv.android.xposed.XposedHelpers;
import de.robv.android.xposed.callbacks.XC_LoadPackage;

/**
 * 让 InCallUI 认为当前处于「游戏模式」。
 *
 * HyperOS 的通话界面在游戏模式下不会全屏：来电/接听以小窗形式显示，
 * 双击小窗可以放大。这里把 InCallUI 里的 Utils.isGameMode(Context)
 * 固定为 true，让普通场景也享受同样的非全屏行为。
 */
public final class Hook implements IXposedHookLoadPackage {

    private static final String TARGET = "com.android.incallui";
    private static final String TAG = "InCallFreeform";

    @Override
    public void handleLoadPackage(XC_LoadPackage.LoadPackageParam lp) {
        if (lp.packageName == null || !TARGET.equals(lp.packageName)) return;
        try {
            Class<?> utils = XposedHelpers.findClass("com.android.incallui.util.Utils", lp.classLoader);
            XposedBridge.hookAllMethods(utils, "isGameMode", new XC_MethodHook() {
                @Override
                protected void beforeHookedMethod(MethodHookParam param) {
                    param.setResult(Boolean.TRUE);
                }
            });
            XposedBridge.log(TAG + ": Utils.isGameMode -> true");
        } catch (Throwable t) {
            XposedBridge.log(TAG + ": hook failed: " + t);
        }
    }
}
