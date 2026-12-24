package pl.misto.game;

import android.app.Activity;
import android.content.ClipData;
import android.content.ClipboardManager;
import android.content.Context;
import android.content.Intent;

public class Task implements Runnable {
    private final Activity act; private final String text; private final boolean share;
    public Task(Activity a, String t, boolean s) { act = a; text = t; share = s; }
    public void run() {
        if (text == null || text.length() > 300) return;
        ClipboardManager cm = (ClipboardManager) act.getSystemService(Context.CLIPBOARD_SERVICE);
        if (cm != null) cm.setPrimaryClip(ClipData.newPlainText("Misto", text));
        if (!share) return;
        Intent i = new Intent(Intent.ACTION_SEND); i.setType("text/plain"); i.putExtra(Intent.EXTRA_TEXT, text);
        act.startActivity(Intent.createChooser(i, "Misto"));
    }
}
