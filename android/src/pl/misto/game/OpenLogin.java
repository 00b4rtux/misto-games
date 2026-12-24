package pl.misto.game;

import android.app.Activity;
import android.content.Intent;
import android.net.Uri;

/** Otwiera strone logowania w zwyklej przegladarce (Google nie pozwala logowac sie wewnatrz aplikacji). */
public class OpenLogin implements Runnable {
    private final Activity act; private final String url;
    public OpenLogin(Activity a, String u) { act = a; url = u; }
    public void run() {
        Uri u = Uri.parse(url == null ? "" : url); String h = u.getHost();
        if (!"https".equals(u.getScheme()) || !("accounts.google.com".equals(h) || "discord.com".equals(h) || "00b4rtux.github.io".equals(h))) return;
        try { act.startActivity(new Intent(Intent.ACTION_VIEW, u)); } catch (RuntimeException e) { }
    }
}
