package pl.misto.game;

import android.content.ActivityNotFoundException;
import android.content.Intent;
import android.net.Uri;
import android.webkit.ValueCallback;
import android.webkit.WebChromeClient;
import android.webkit.WebView;

/** Wybor zdjecia na awatar: otwiera systemowe okno i oddaje grze tylko wybrany plik. */
public class Chrome extends WebChromeClient {
    static final int PICK = 71;
    private final MainActivity act; private ValueCallback<Uri[]> wait;
    public Chrome(MainActivity a) { act = a; }

    @Override
    public boolean onShowFileChooser(WebView w, ValueCallback<Uri[]> cb, FileChooserParams p) {
        if (wait != null) wait.onReceiveValue(null);
        wait = cb;
        Intent in = new Intent(Intent.ACTION_GET_CONTENT); in.setType("image/*"); in.addCategory(Intent.CATEGORY_OPENABLE);
        try { act.startActivityForResult(Intent.createChooser(in, null), PICK); } catch (ActivityNotFoundException e) { wait = null; return false; }
        return true;
    }

    void picked(int result, Intent data) {
        if (wait == null) return;
        Uri u = result == MainActivity.RESULT_OK && data != null ? data.getData() : null;
        wait.onReceiveValue(u == null ? null : new Uri[] { u }); wait = null;
    }
}
