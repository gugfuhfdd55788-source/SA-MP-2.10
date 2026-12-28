
package com.samp.mobile.game.ui.dialog;

import android.app.Activity;
import android.content.Context;
import android.os.Build;
import android.text.Editable;
import android.text.TextWatcher;
import android.text.TextDirectionHeuristics;
import android.view.View;
import android.view.ViewGroup;
import android.view.Gravity;
import android.view.animation.Animation;
import android.view.animation.AnimationUtils;
import android.view.inputmethod.InputMethodManager;
import android.graphics.Typeface;
import android.widget.EditText;
import android.widget.FrameLayout;
import android.widget.TextView;

import androidx.constraintlayout.widget.ConstraintLayout;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;
import androidx.recyclerview.widget.SimpleItemAnimator;

import com.joom.paranoid.Obfuscate;
import com.samp.mobile.R;
import com.samp.mobile.launcher.util.CustomRecyclerView;
import com.samp.mobile.launcher.util.Util;

import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Locale;

@Obfuscate
public class DialogManager {

    private Activity activity;

    public final int DIALOG_STYLE_INPUT;
    public final int DIALOG_STYLE_LIST;
    public final int DIALOG_STYLE_MSGBOX;
    public final int DIALOG_STYLE_PASSWORD;
    public final int DIALOG_STYLE_TABLIST;
    public final int DIALOG_STYLE_TABLIST_HEADERS;

    private String mButtonNegative;
    private String mButtonPositive;
    private String mCaption;
    private int mCurrentDialogId;

    public Animation mAnimBtn;
    private Animation mAnimHide;
    private Animation mAnimShow;

    public String mCurrentInputtext;
    public int mCurrentListitem;

    public ConstraintLayout mMainLayout;
    public View mDialogBody;
    private View mDialogButtonNegative;
    private TextView mDialogButtonNegativeText;
    private View mDialogButtonPositive;
    private TextView mDialogButtonPositiveText;
    private TextView mDialogCaption;
    private EditText mDialogInput;
    private View mDialogInputLayout;

    public View mDialogList;
    public View mDialogListLayout;
    public CustomRecyclerView mDialogListRecycler;

    public int mDialogStyle;

    public final TextView[] mDialogTabField;
    private View mDialogTabListRow;
    private TextView mDialogText;
    private View mDialogTextLayout;

    public DialogAdapter mListAdapter;
    private final ArrayList<String> mRowsList;

    public int[] mTabSizes;
    private String mText;
    public boolean isShow;

    public native void sendDialogResponse(int i, int i2, int i3, byte[] bArr);

    private void applyArabicDirection(TextView view) {
        if (view == null) return;

        // Android TextView performs Arabic shaping and bidirectional layout;
        // keep FIRST_STRONG so mixed Arabic/Latin server text remains readable.
        view.setTextDirection(View.TEXT_DIRECTION_FIRST_STRONG);
        view.setTextAlignment(View.TEXT_ALIGNMENT_VIEW_START);
        view.setLayoutDirection(View.LAYOUT_DIRECTION_RTL);
        view.setGravity(Gravity.RIGHT | Gravity.CENTER_VERTICAL);
        view.setTypeface(Typeface.create("sans-serif", Typeface.NORMAL));
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            view.setTextLocale(Locale.forLanguageTag("ar"));
        }
    }

    public DialogManager(Activity activity) {
        this.activity = activity;

        ConstraintLayout layout = (ConstraintLayout)
                activity.getLayoutInflater().inflate(R.layout.dialog, null);

        activity.addContentView(layout,
                new ConstraintLayout.LayoutParams(-1, -1));

        this.DIALOG_STYLE_MSGBOX = 0;
        this.DIALOG_STYLE_INPUT = 1;
        this.DIALOG_STYLE_LIST = 2;
        this.DIALOG_STYLE_PASSWORD = 3;
        this.DIALOG_STYLE_TABLIST = 4;
        this.DIALOG_STYLE_TABLIST_HEADERS = 5;

        this.mDialogTabField = new TextView[4];
        this.mRowsList = new ArrayList<>();

        this.mCurrentDialogId = 0;
        this.mDialogStyle = 0;
        this.mCaption = "";
        this.mText = "";
        this.mButtonPositive = "";
        this.mButtonNegative = "";
        this.mCurrentListitem = -1;
        this.mCurrentInputtext = "";
        this.mTabSizes = new int[]{0, 0, 0, 0};

        mMainLayout = layout;

        this.mDialogBody = layout.findViewById(R.id.dialog_body);
        this.mDialogTextLayout = layout.findViewById(R.id.dialog_text_layout);
        this.mDialogInputLayout = layout.findViewById(R.id.dialog_input_layout);
        this.mDialogListLayout = layout.findViewById(R.id.dialog_list_layout);
        this.mDialogTabListRow = layout.findViewById(R.id.dialog_tablist_row);
        this.mDialogList = layout.findViewById(R.id.dialog_list);

        this.mDialogCaption = layout.findViewById(R.id.dialog_caption);
        this.mDialogText = layout.findViewById(R.id.dialog_text);
        this.mDialogInput = layout.findViewById(R.id.dialog_input);

        this.mDialogTabField[0] = layout.findViewById(R.id.dialog_field1);
        this.mDialogTabField[1] = layout.findViewById(R.id.dialog_field2);
        this.mDialogTabField[2] = layout.findViewById(R.id.dialog_field3);
        this.mDialogTabField[3] = layout.findViewById(R.id.dialog_field4);

        this.mDialogListRecycler = layout.findViewById(R.id.dialog_list_recycler);

        this.mDialogButtonPositive = layout.findViewById(R.id.button_positive);
        this.mDialogButtonNegative = layout.findViewById(R.id.button_negative);

        this.mDialogButtonPositiveText = layout.findViewById(R.id.button_positive_text);
        this.mDialogButtonNegativeText = layout.findViewById(R.id.button_negative_text);

        applyArabicDirection(mDialogCaption);
        applyArabicDirection(mDialogText);
        applyArabicDirection(mDialogInput);
        applyArabicDirection(mDialogButtonPositiveText);
        applyArabicDirection(mDialogButtonNegativeText);

        for (TextView field : mDialogTabField) {
            applyArabicDirection(field);
        }

        mDialogInput.setTextDirection(View.TEXT_DIRECTION_FIRST_STRONG);
        mDialogInput.setTextAlignment(View.TEXT_ALIGNMENT_VIEW_START);

        this.mAnimBtn = AnimationUtils.loadAnimation(activity, R.anim.scale);
        this.mAnimShow = AnimationUtils.loadAnimation(activity, R.anim.button_show_alpha);
        this.mAnimHide = AnimationUtils.loadAnimation(activity, R.anim.button_hide_alpha);

        isShow = false;

        Util.HideLayout(mMainLayout, false);
        Util.scaleViewAndChildren(activity, mMainLayout);
    }

    public void show(int i, int i2, String str,
                     String str2, String str3, String str4) {

        isShow = true;

        mCurrentDialogId = i;
        mDialogStyle = i2;
        mCaption = str;
        mText = str2;
        mButtonPositive = str3;
        mButtonNegative = str4;

        ConstraintLayout.LayoutParams layoutParams =
                (ConstraintLayout.LayoutParams) mDialogTextLayout.getLayoutParams();

        layoutParams.height = -2;
        mDialogTextLayout.setLayoutParams(layoutParams);

        FrameLayout.LayoutParams layoutParams2 =
                (FrameLayout.LayoutParams) mMainLayout.getLayoutParams();

        layoutParams2.gravity = 17;
        mMainLayout.setLayoutParams(layoutParams2);

        loadDialog();
        Util.ShowLayout(mMainLayout, true);
    }

    public void hideWithoutReset() {
        mMainLayout.setVisibility(View.GONE);
    }

    public void showWithOldContent() {
        mMainLayout.setVisibility(View.VISIBLE);
    }

    public void Hide() {
        if (activity.getCurrentFocus() != null) {
            ((InputMethodManager) activity.getSystemService(
                    Context.INPUT_METHOD_SERVICE))
                    .hideSoftInputFromWindow(
                            activity.getCurrentFocus().getWindowToken(), 0);
        }

        isShow = false;
        Util.HideLayout(mMainLayout, true);
    }

    public void onHeightChanged(int i) {
        if (mMainLayout.getVisibility() != View.VISIBLE) return;

        int style = mDialogStyle;

        if (style != 1 && style != 3) return;

        if (i <= 150) {
            ConstraintLayout.LayoutParams lp =
                    (ConstraintLayout.LayoutParams) mDialogTextLayout.getLayoutParams();

            lp.height = -2;
            mDialogTextLayout.setLayoutParams(lp);

            FrameLayout.LayoutParams lp2 =
                    (FrameLayout.LayoutParams) mMainLayout.getLayoutParams();

            lp2.gravity = 17;
            mMainLayout.setLayoutParams(lp2);
        } else {
            ConstraintLayout.LayoutParams lp =
                    (ConstraintLayout.LayoutParams) mDialogTextLayout.getLayoutParams();

            lp.height = (int) Util.scale(activity, 104.0f);
            mDialogTextLayout.setLayoutParams(lp);

            FrameLayout.LayoutParams lp2 =
                    (FrameLayout.LayoutParams) mMainLayout.getLayoutParams();

            lp2.gravity = 49;
            mMainLayout.setLayoutParams(lp2);
        }
    }

    public void SendDialogResponse(int i, int i2, String str) {
        if (i2 == -1) {
            int style = mDialogStyle;

            if (style == 2 || style == 4 || style == 5) {
                i2 = 0;
            }
        }

        byte[] response = str.getBytes(StandardCharsets.UTF_8);

        Hide();

        sendDialogResponse(i, mCurrentDialogId, i2, response);
    }

    public void loadDialog() {
        if (activity.getCurrentFocus() != null) {
            ((InputMethodManager) activity.getSystemService(
                    Context.INPUT_METHOD_SERVICE))
                    .hideSoftInputFromWindow(
                            activity.getCurrentFocus().getWindowToken(), 0);
        }

        clearDialogData();
        loadDialogData();
        loadButtons();
        loadRecycler();
        loadSizes();
    }

    public void clearDialogData() {
        mRowsList.clear();
        mDialogInput.setText("");

        mCurrentListitem = -1;
        mCurrentInputtext = "";

        mTabSizes[0] = 0;
        mTabSizes[1] = 0;
        mTabSizes[2] = 0;
        mTabSizes[3] = 0;
    }

    public void loadDialogData() {
        setDialogStyle(mDialogStyle);

        mDialogCaption.setText(Util.getColoredString(mCaption));

        int style = mDialogStyle;

        if (style == 0 || style == 1 || style == 3) {
            mDialogText.setText(Util.getColoredString(mText));
            return;
        }

        if (style != 2) {
            StringBuilder sb = new StringBuilder(mText);

            for (int i = 0; i < sb.length(); i++) {
                if (sb.charAt(i) == 9 && i < sb.length() - 1) {
                    while (i + 1 < sb.length() && sb.charAt(i + 1) == 9) {
                        sb.deleteCharAt(i + 1);
                    }
                }
            }

            mText = sb.toString();
        }

        mCurrentListitem = 0;

        String[] split = mText.split("\n");

        for (int i = 0; i < split.length; i++) {

            if (i == 0 && mDialogStyle == 5) {
                String[] columns = split[i].split("\t");

                int length = Math.min(columns.length, 4);

                for (int j = 0; j < 4; j++) {
                    if (length <= j) {
                        mDialogTabField[j].setVisibility(View.GONE);
                    } else {
                        mDialogTabField[j].setVisibility(View.VISIBLE);

                        mTabSizes[j] = Util.getTextWidth(
                                Util.getColoredString(columns[j]).toString(),
                                mDialogTabField[j].getPaint())
                                + (int) Util.scale(activity, 32.0f);

                        mDialogTabField[j].setText(
                                Util.getColoredString(columns[j]));
                    }
                }
            } else {

                if ((i == 1 && mDialogStyle == 5) || i == 0) {
                    String value = Util.getStringWithoutColors(split[i]);

                    if (mDialogStyle == 5 || mDialogStyle == 4) {
                        value = value.split("\n")[0];
                    }

                    mCurrentInputtext = value;
                }

                mRowsList.add(split[i]);
            }
        }
    }

    public void loadSizes() {
        ConstraintLayout.LayoutParams lp =
                (ConstraintLayout.LayoutParams) mDialogListLayout.getLayoutParams();

        lp.width = -2;
        mDialogListLayout.setLayoutParams(lp);

        ConstraintLayout.LayoutParams lp2 =
                (ConstraintLayout.LayoutParams) mDialogList.getLayoutParams();

        lp2.width = -2;
        mDialogList.setLayoutParams(lp2);

        ConstraintLayout.LayoutParams lp3 =
                (ConstraintLayout.LayoutParams) mDialogListRecycler.getLayoutParams();

        lp3.width = -2;
        mDialogListRecycler.setLayoutParams(lp3);

        mDialogBody.post(new Runnable() {
            @Override
            public void run() {
                if (mDialogBody.getWidth() > mDialogList.getWidth()) {

                    if (mDialogBody.getWidth() > mDialogListLayout.getWidth()) {
                        ConstraintLayout.LayoutParams p =
                                (ConstraintLayout.LayoutParams) mDialogListLayout.getLayoutParams();

                        p.width = 0;
                        mDialogListLayout.setLayoutParams(p);
                    }

                    ConstraintLayout.LayoutParams p =
                            (ConstraintLayout.LayoutParams) mDialogList.getLayoutParams();

                    p.width = 0;
                    mDialogList.setLayoutParams(p);

                    ConstraintLayout.LayoutParams p2 =
                            (ConstraintLayout.LayoutParams) mDialogListRecycler.getLayoutParams();

                    p2.width = 0;
                    mDialogListRecycler.setLayoutParams(p2);

                    mListAdapter.setMatchParent(true);

                } else {
                    mListAdapter.setMatchParent(false);
                }

                if (mDialogStyle == 5) {
                    mTabSizes = mListAdapter.mergeTabSizes(mTabSizes);

                    for (int i = 0; i < 4; i++) {
                        ViewGroup.LayoutParams p =
                                mDialogTabField[i].getLayoutParams();

                        p.width = mTabSizes[i];
                        mDialogTabField[i].setLayoutParams(p);
                    }
                }
            }
        });
    }

    public void loadButtons() {
        mDialogButtonPositive.setVisibility(View.VISIBLE);
        mDialogButtonNegative.setVisibility(View.VISIBLE);

        mDialogButtonPositiveText.setText(mButtonPositive);
        mDialogButtonNegativeText.setText(mButtonNegative);

        mDialogButtonPositive.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                view.startAnimation(mAnimBtn);
                SendDialogResponse(1, mCurrentListitem, mCurrentInputtext);
            }
        });

        if (mButtonNegative.length() == 0) {
            mDialogButtonNegative.setVisibility(View.GONE);
        } else {
            mDialogButtonNegative.setOnClickListener(new View.OnClickListener() {
                @Override
                public void onClick(View view) {
                    view.startAnimation(mAnimBtn);
                    SendDialogResponse(0, mCurrentListitem, mCurrentInputtext);
                }
            });
        }

        mDialogInput.addTextChangedListener(new TextWatcher() {
            @Override
            public void afterTextChanged(Editable editable) {
            }

            @Override
            public void beforeTextChanged(CharSequence s, int start,
                                          int count, int after) {
            }

            @Override
            public void onTextChanged(CharSequence s, int start,
                                      int before, int count) {
                mCurrentInputtext = s.toString();
            }
        });
    }

    public void setDialogStyle(int i) {
        if (i == 0) {
            mDialogTextLayout.setVisibility(View.VISIBLE);
            mDialogInputLayout.setVisibility(View.GONE);
            mDialogListLayout.setVisibility(View.GONE);
        } else if (i == 1) {
            mDialogTextLayout.setVisibility(View.VISIBLE);
            mDialogInputLayout.setVisibility(View.VISIBLE);
            mDialogInput.setInputType(524353);
            mDialogListLayout.setVisibility(View.GONE);
        } else if (i == 2) {
            mDialogTextLayout.setVisibility(View.GONE);
            mDialogInputLayout.setVisibility(View.GONE);
            mDialogListLayout.setVisibility(View.VISIBLE);
            mDialogTabListRow.setVisibility(View.GONE);
        } else if (i == 3) {
            mDialogTextLayout.setVisibility(View.VISIBLE);
            mDialogInputLayout.setVisibility(View.VISIBLE);
            mDialogInput.setInputType(524417);
            mDialogListLayout.setVisibility(View.GONE);
        } else if (i == 4) {
            mDialogTextLayout.setVisibility(View.GONE);
            mDialogInputLayout.setVisibility(View.GONE);
            mDialogListLayout.setVisibility(View.VISIBLE);
            mDialogTabListRow.setVisibility(View.GONE);
        } else if (i == 5) {
            mDialogTextLayout.setVisibility(View.GONE);
            mDialogInputLayout.setVisibility(View.GONE);
            mDialogListLayout.setVisibility(View.VISIBLE);
            mDialogTabListRow.setVisibility(View.VISIBLE);
        }
    }

    public void loadRecycler() {
        SimpleItemAnimator animator =
                (SimpleItemAnimator) mDialogListRecycler.getItemAnimator();

        if (animator != null) {
            animator.setSupportsChangeAnimations(false);
            mDialogListRecycler.setItemAnimator(animator);
        }

        mDialogListRecycler.setLayoutManager(
                new LinearLayoutManager(activity, RecyclerView.VERTICAL, false));

        int style = mDialogStyle;

        mListAdapter = new DialogAdapter(
                mRowsList,
                activity,
                mAnimShow,
                mAnimHide,
                mAnimBtn,
                style == 4 || style == 5
        );

        mDialogListRecycler.setAdapter(mListAdapter);

        mListAdapter.setOnClickListener(new DialogAdapter.OnClickListener() {
            @Override
            public void onClick(int i, String str) {
                if (i != -1) {
                    mCurrentListitem = i;
                    mCurrentInputtext = str;
                }
            }
        });

        mListAdapter.setOnDoubleClickListener(
                new DialogAdapter.OnDoubleClickListener() {
                    @Override
                    public void onDoubleClick() {
                        SendDialogResponse(
                                1, mCurrentListitem, mCurrentInputtext);
                    }
                });
    }
}
