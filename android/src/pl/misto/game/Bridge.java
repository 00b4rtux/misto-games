package pl.misto.game;

import android.app.Activity;
import android.content.Context;
import android.os.Build;
import android.os.VibrationEffect;
import android.os.Vibrator;
import android.webkit.JavascriptInterface;

public class Bridge {
    private final Activity act;
    public Bridge(Activity a) { act = a; }
    @JavascriptInterface
    public void copy(String text) { act.runOnUiThread(new Task(act, text, false)); }
    @JavascriptInterface
    public void share(String text) { act.runOnUiThread(new Task(act, text, true)); }
    @JavascriptInterface
    public void open(String url) { act.runOnUiThread(new OpenLogin(act, url)); }
    /** Wibracja z pelna sila, dziala tez przy wyciszonym telefonie. Wzor: wibracja,przerwa,wibracja... w ms. */
    @JavascriptInterface
    public void vib(String p) {
        try {
            String[] a = p.split(","); int n = Math.min(a.length, 12); long[] t = new long[n + 1]; int[] m = new int[n + 1];
            for (int i = 0; i < n; i++) { t[i + 1] = Math.max(1, Math.min(600, Long.parseLong(a[i].trim()))); m[i + 1] = i % 2 == 0 ? 255 : 0; }
            Vibrator v = (Vibrator) act.getSystemService(Context.VIBRATOR_SERVICE);
            if (v == null || !v.hasVibrator()) return;
            if (Build.VERSION.SDK_INT >= 26) v.vibrate(v.hasAmplitudeControl() ? VibrationEffect.createWaveform(t, m, -1) : VibrationEffect.createWaveform(t, -1));
            else v.vibrate(t, -1);
        } catch (RuntimeException e) { }
    }
}
