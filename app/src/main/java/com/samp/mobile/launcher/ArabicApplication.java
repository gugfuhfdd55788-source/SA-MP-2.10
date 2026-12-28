package com.samp.mobile.launcher;

import android.app.Application;
import android.content.Context;
import android.content.res.Configuration;

import java.util.Locale;

/** Applies Horizon RP's Arabic UI locale before any launcher activity is created. */
public final class ArabicApplication extends Application {
    @Override
    protected void attachBaseContext(Context base) {
        super.attachBaseContext(withArabicLocale(base));
    }

    @Override
    public void onCreate() {
        super.onCreate();
        Locale.setDefault(new Locale("ar", "IQ"));
    }

    private static Context withArabicLocale(Context context) {
        Locale arabicIraq = new Locale("ar", "IQ");
        Locale.setDefault(arabicIraq);
        Configuration configuration = new Configuration(context.getResources().getConfiguration());
        configuration.setLocale(arabicIraq);
        configuration.setLayoutDirection(arabicIraq);
        return context.createConfigurationContext(configuration);
    }
}
