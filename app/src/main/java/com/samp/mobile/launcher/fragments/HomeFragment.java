package com.samp.mobile.launcher.fragments;

import android.content.Intent;
import android.media.Image;
import android.net.Uri;
import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.Button;
import android.widget.ImageView;
import android.widget.TextView;
import com.samp.mobile.launcher.util.SampQueryAPI;

import androidx.fragment.app.Fragment;

import com.joom.paranoid.Obfuscate;
import com.samp.mobile.R;
import com.samp.mobile.launcher.MainActivity;
import com.samp.mobile.launcher.config.HorizonConfig;
import com.samp.mobile.launcher.util.ButtonAnimator;
@Obfuscate
public class HomeFragment extends Fragment {

    @Override
    public View onCreateView(LayoutInflater inflater, ViewGroup container, Bundle savedInstanceState) {
        View view = inflater.inflate(R.layout.fragment_home, container, false);

        ((MainActivity)getActivity()).hideKeyboard(getActivity());

        Button connectButton = view.findViewById(R.id.home_connect_button);
        connectButton.setOnTouchListener(new ButtonAnimator(getContext(), connectButton));
        connectButton.setOnClickListener(v -> ((MainActivity) requireActivity()).connectToHorizonServer());

        ImageView yt_image = (ImageView) view.findViewById(R.id.youtube_logo);
        yt_image.setOnTouchListener(new ButtonAnimator(getContext(), yt_image));
        yt_image.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                Intent link = new Intent(Intent.ACTION_VIEW, Uri.parse(HorizonConfig.YOUTUBE_URL));
                startActivity(link);
            }
        });

        View discordCard = view.findViewById(R.id.discord_card);
        discordCard.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse(HorizonConfig.DISCORD_URL)));
            }
        });

        ImageView discord_image = (ImageView) view.findViewById(R.id.discord_logo);
        discord_image.setOnTouchListener(new ButtonAnimator(getContext(), discord_image));
        discord_image.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                Intent link = new Intent(Intent.ACTION_VIEW, Uri.parse(HorizonConfig.DISCORD_URL));
                startActivity(link);
            }
        });

        ImageView internet_logo = (ImageView) view.findViewById(R.id.internet_button);
        internet_logo.setOnTouchListener(new ButtonAnimator(getContext(), internet_logo));
        internet_logo.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                Intent link = new Intent(Intent.ACTION_VIEW, Uri.parse(HorizonConfig.WEBSITE_URL));
                startActivity(link);
            }
        });

        // Live server status (FiveM-style chip): query Horizon server in background
        final TextView statusText = view.findViewById(R.id.server_status_text);
        final TextView playersText = view.findViewById(R.id.server_players_text);
        final android.view.View statusDot = view.findViewById(R.id.server_status_dot);
        new Thread(() -> {
            SampQueryAPI q = new SampQueryAPI(HorizonConfig.SERVER_IP, HorizonConfig.SERVER_PORT);
            final boolean online = q.mo7166d();
            final String[] info = online ? q.mo7164b() : null;
            q.close();
            if (getActivity() != null) {
                getActivity().runOnUiThread(() -> {
                    if (online && info != null && info.length >= 3) {
                        if (statusText != null) statusText.setText("HORIZON RP \u2022 \u0645\u062a\u0635\u0644 \u0627\u0644\u0622\u0646");
                        if (playersText != null) playersText.setText(info[1] + " / " + info[2]);
                        if (statusDot != null) statusDot.setBackgroundResource(R.drawable.horizon_status_online);
                    } else {
                        if (statusText != null) statusText.setText("HORIZON RP \u2022 \u0633\u064a\u0643\u0648\u0646 \u0627\u0644\u062f\u062e\u0648\u0644");
                        if (playersText != null) playersText.setText("-- / --");
                        if (statusDot != null) statusDot.setBackgroundResource(R.drawable.horizon_status_offline);
                    }
                });
            }
        }).start();

        return view;
    }
}
