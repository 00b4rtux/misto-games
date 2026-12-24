package pl.misto.game;

import android.app.Activity;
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
}
