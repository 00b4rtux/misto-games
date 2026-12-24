package pl.misto.game;

import android.app.Activity;
import android.content.Intent;
import android.net.Uri;
import android.graphics.Color;
import android.os.Bundle;
import android.view.View;
import android.view.WindowManager;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;

public class MainActivity extends Activity {
    private static final String HOME = "file:///android_asset/index.html";
    private WebView web;
    private Chrome chrome;

    private static String joinQuery(Intent in) {
        Uri u = in == null ? null : in.getData();
        if (u == null || !"misto".equals(u.getScheme())) return "";
        String c = u.getLastPathSegment();
        if ("auth".equals(u.getHost())) return c != null && c.matches("[0-9a-f]{32}") ? "?auth=" + c : "";
        if (c == null || !c.matches("[A-Za-z0-9]{4,12}")) return "";
        return "?join=" + c;
    }

    @Override
    protected void onNewIntent(Intent in) {
        super.onNewIntent(in); String q = joinQuery(in);
        if (q.length() > 0) web.loadUrl(HOME + q);
    }


    @Override
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
        web = new WebView(this);
        web.setBackgroundColor(Color.rgb(20, 26, 107));
        WebSettings s = web.getSettings();
        s.setJavaScriptEnabled(true);
        s.setDomStorageEnabled(true);
        s.setMediaPlaybackRequiresUserGesture(false);
        s.setAllowFileAccess(true);
        s.setMixedContentMode(WebSettings.MIXED_CONTENT_ALWAYS_ALLOW);
        s.setTextZoom(100);
        web.setWebViewClient(new WebViewClient());
        chrome = new Chrome(this);
        web.setWebChromeClient(chrome);
        web.setOverScrollMode(View.OVER_SCROLL_NEVER);
        setContentView(web);
        web.addJavascriptInterface(new Bridge(this), "MistoNative");
        String q = state != null && getIntent() != null && getIntent().getBooleanExtra("used", false) ? "" : joinQuery(getIntent());
        if (getIntent() != null) getIntent().putExtra("used", true);
        if (state != null && q.length() == 0) web.restoreState(state); else web.loadUrl(HOME + q);
    }

    @Override
    protected void onSaveInstanceState(Bundle out) { super.onSaveInstanceState(out); web.saveState(out); }

    @Override
    protected void onActivityResult(int req, int res, Intent data) {
        super.onActivityResult(req, res, data);
        if (req == Chrome.PICK) chrome.picked(res, data);
    }

    @Override
    protected void onPause() { super.onPause(); web.onPause(); }

    @Override
    protected void onResume() { super.onResume(); web.onResume(); }

    @Override
    public void onBackPressed() { web.evaluateJavascript("window.mistoBack?mistoBack():false", new BackResult(this)); }
}
