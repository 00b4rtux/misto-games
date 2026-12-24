package pl.misto.game;

import android.app.Activity;
import android.webkit.ValueCallback;

@SuppressWarnings({"rawtypes", "unchecked"})
public class BackResult implements ValueCallback {
    private final Activity act;
    public BackResult(Activity a) { act = a; }
    public void onReceiveValue(Object v) { if (!"true".equals(v)) act.moveTaskToBack(true); }
}
