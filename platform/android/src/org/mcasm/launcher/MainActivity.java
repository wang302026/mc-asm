package org.mcasm.launcher;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.Context;
import android.content.DialogInterface;
import android.content.SharedPreferences;
import android.content.pm.ActivityInfo;
import android.content.res.ColorStateList;
import android.graphics.Bitmap;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.graphics.drawable.StateListDrawable;
import android.os.Build;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.text.InputType;
import android.util.TypedValue;
import android.view.Gravity;
import android.view.KeyEvent;
import android.view.View;
import android.view.ViewGroup;
import android.view.Window;
import android.view.WindowManager;
import android.view.inputmethod.EditorInfo;
import android.view.inputmethod.InputMethodManager;
import android.widget.Button;
import android.widget.EditText;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.ScrollView;
import android.widget.TextView;

/**
 * mc-asm 26.3 Android touch client.
 *
 * UI shell + persistent REPL bridge around the pure-assembly payload.  The
 * rendered frame shown full-screen is always decoded from the real P6 PPM
 * written by the assembly renderer; all buttons map to real REPL/input
 * commands (+w/+s/+a/+d, mouse dx dy, mine, place_hotbar, inventory, time,
 * weather, dimension, clouds, fog, offhand, mainarm, save, ...).
 */
public class MainActivity extends Activity {
    private static final String HELP_TEXT =
            "【触控操作】\n" +
            "· 左摇杆：移动（可斜向，推到底触发对应方向）\n" +
            "· 右侧拖动：转动视角\n" +
            "· 挖：按住连续挖掘；放：放置当前物品栏方块\n" +
            "· 跳 / 蹲（切换）/ 跑（切换）/ 包：物品栏界面\n" +
            "· 底部 9 格：点按切换物品栏选中格\n\n" +
            "【菜单里的一键原版指令】\n" +
            "时间：日出/正午/黄昏/午夜；天气：晴/雨/雷暴；\n" +
            "维度：主世界/下界/末地；云：关/快速/精细；雾：开/关；\n" +
            "双持：主手左/右、副手给/放/交换；物品栏、挖掘、放置、保存、状态。\n\n" +
            "【指令栏支持的完整指令】\n" +
            "time 0|6000|12000|18000\n" +
            "weather clear|rain|thunder\n" +
            "dimension overworld|nether|end\n" +
            "clouds off|fast|fancy · cloudrange 2..128\n" +
            "fog on|off · fog fluid auto|water|lava|powder\n" +
            "offhand swap|give|clear|place\n" +
            "mainarm left|right\n" +
            "inventory · mine · place_hotbar · place_stone|grass|dirt|wood|sand|snow\n" +
            "goto X Z · hotbar N · attack down|up · use down|up\n" +
            "mouse DX DY · +w/-w/+a/-a/+d/-d/+space/-space/+shift/-shift/+ctrl/-ctrl\n" +
            "save · stats · step N\n\n" +
            "说明：移动端内核固定 320×180、视距 1 区块以压低每帧时延；\n" +
            "画面由纯 x86-64 汇编渲染器真实写入 frameN.ppm 后解码显示。";

    private final Handler ui = new Handler(Looper.getMainLooper());
    private final StringBuilder logTail = new StringBuilder();
    private float dens;

    private FrameLayout root;
    private GameView game;
    private GameEngine engine;
    private View splash;
    private TextView splashStatus;
    private TextView splashLog;
    private Button retryBtn;
    private View menuOverlay;
    private LinearLayout cmdBar;
    private EditText cmdInput;
    private TextView sensLabel;

    private SharedPreferences prefs;
    private float lookSens = 1f;
    private boolean firstFrame;
    private boolean finishing;
    private boolean menuOpen;
    private boolean cmdOpen;

    private final Runnable idleTicker = new Runnable() {
        @Override public void run() {
            if (engine != null) engine.onIdle();
            ui.postDelayed(this, 180);
        }
    };

    private final GameEngine.Listener engineListener = new GameEngine.Listener() {
        @Override public void onFrame(final Bitmap frame, final int frameNo,
                                      final int ticks, final int quads,
                                      final long latencyMs, final int fps) {
            ui.post(new Runnable() {
                @Override public void run() {
                    game.setFrame(frame, frameNo, ticks, quads, latencyMs, fps);
                    if (!firstFrame) {
                        firstFrame = true;
                        hideSplash();
                    }
                }
            });
        }

        @Override public void onLog(final String line) {
            ui.post(new Runnable() {
                @Override public void run() { appendLog(line); }
            });
        }

        @Override public void onExit(final int code, final boolean expected) {
            ui.post(new Runnable() {
                @Override public void run() {
                    if (finishing) {
                        finish();
                    } else if (!firstFrame) {
                        showStartupError(code);
                    } else {
                        game.toast("内核已退出 (code=" + code + ")");
                    }
                }
            });
        }
    };

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        dens = getResources().getDisplayMetrics().density;
        setRequestedOrientation(ActivityInfo.SCREEN_ORIENTATION_SENSOR_LANDSCAPE);
        Window win = getWindow();
        win.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
                | WindowManager.LayoutParams.FLAG_FULLSCREEN);
        if (Build.VERSION.SDK_INT >= 21) {
            win.setStatusBarColor(Color.BLACK);
            win.setNavigationBarColor(Color.BLACK);
        }

        prefs = getSharedPreferences("mcasm_mobile", MODE_PRIVATE);
        lookSens = prefs.getFloat("look_sens", 1.0f);

        root = new FrameLayout(this);
        root.setBackgroundColor(Color.BLACK);

        engine = new GameEngine(getFilesDir(), engineListener);
        game = new GameView(this, engine, new GameView.ActionListener() {
            @Override public void onMenu() { openMenu(); }
            @Override public void onChat() { openCmdBar(); }
        });
        game.setLookSensitivity(lookSens);
        root.addView(game, new FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));

        cmdBar = buildCmdBar();
        FrameLayout.LayoutParams clp = new FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        // Keep the command bar near the top so a landscape soft keyboard at
        // the bottom never hides the EditText on fullscreen immersive phones.
        clp.gravity = Gravity.TOP;
        clp.setMargins(dp(10), dp(46), dp(10), dp(6));
        root.addView(cmdBar, clp);

        menuOverlay = buildMenuOverlay();
        root.addView(menuOverlay, new FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));

        splash = buildSplash();
        root.addView(splash, new FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));

        setContentView(root);
        applyFullscreen();
        engine.start(getApplicationInfo().nativeLibraryDir);
        ui.postDelayed(idleTicker, 350);
    }

    private int dp(float v) { return Math.round(v * dens); }

    private GradientDrawable roundRect(int fill, int stroke, float strokeDp, float radiusDp) {
        GradientDrawable g = new GradientDrawable();
        g.setColor(fill);
        g.setCornerRadius(radiusDp * dens);
        if (strokeDp > 0) g.setStroke(Math.max(1, dp(strokeDp)), stroke);
        return g;
    }

    private StateListDrawable buttonBg(int fill, float radiusDp) {
        int r = (fill >> 16) & 0xFF, g = (fill >> 8) & 0xFF, b = fill & 0xFF;
        int hi = 0xFF000000 | (Math.min(255, r + 26) << 16) | (Math.min(255, g + 26) << 8) | Math.min(255, b + 26);
        StateListDrawable sl = new StateListDrawable();
        sl.addState(new int[]{android.R.attr.state_pressed}, roundRect(hi, 0xAAFFFFFF, 1f, radiusDp));
        sl.addState(new int[]{}, roundRect(fill, 0x552D435A, 1f, radiusDp));
        return sl;
    }

    private Button mkBtn(String text, int fill, float radiusDp) {
        Button b = new Button(this);
        b.setText(text);
        b.setTextColor(0xFFF2F7FF);
        b.setTextSize(TypedValue.COMPLEX_UNIT_SP, 11.5f);
        b.setAllCaps(false);
        b.setTypeface(Typeface.create("sans-serif-medium", Typeface.NORMAL));
        b.setPadding(dp(6), dp(4), dp(6), dp(4));
        b.setMinHeight(0);
        b.setMinimumHeight(0);
        b.setMinWidth(0);
        b.setMinimumWidth(0);
        b.setBackground(buttonBg(fill, radiusDp));
        b.setElevation(0);
        try { b.setStateListAnimator(null); } catch (Throwable ignored) {}
        return b;
    }

    private TextView mkText(String s, float sp, int color, int style) {
        TextView t = new TextView(this);
        t.setText(s);
        t.setTextSize(TypedValue.COMPLEX_UNIT_SP, sp);
        t.setTextColor(color);
        if (style != 0) t.setTypeface(Typeface.create("sans-serif", style));
        return t;
    }

    private View buildSplash() {
        FrameLayout s = new FrameLayout(this);
        GradientDrawable bg = new GradientDrawable(GradientDrawable.Orientation.TL_BR,
                new int[]{0xFF07111C, 0xFF142D42, 0xFF07111C});
        s.setBackground(bg);

        LinearLayout box = new LinearLayout(this);
        box.setOrientation(LinearLayout.VERTICAL);
        box.setGravity(Gravity.CENTER_HORIZONTAL);
        box.setPadding(dp(24), dp(14), dp(24), dp(14));

        TextView kicker = mkText("PURE x86-64 ASSEMBLY  ·  ANDROID TOUCH EDITION", 9.5f, 0xFF4FC3F7, 0);
        kicker.setLetterSpacing(0.18f);
        box.addView(kicker);

        TextView title = mkText("MC·ASM 26.3", 34f, Color.WHITE, Typeface.BOLD);
        title.setLetterSpacing(0.04f);
        LinearLayout.LayoutParams tlp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        tlp.topMargin = dp(2);
        box.addView(title, tlp);

        View accent = new View(this);
        accent.setBackground(roundRect(0xFF00E5FF, 0, 0, 2));
        LinearLayout.LayoutParams alp = new LinearLayout.LayoutParams(dp(64), dp(3));
        alp.topMargin = dp(2);
        alp.bottomMargin = dp(7);
        box.addView(accent, alp);

        TextView sub = mkText("纯汇编 Minecraft 移动端交互版", 13f, 0xFFD7E3F0, 0);
        box.addView(sub);

        TextView feat = mkText("触控摇杆 · 自由视角 · 挖/放/跳/蹲/跑 · 双持 · 维度/天气/时间控制", 10.5f, 0xFF80DEEA, 0);
        LinearLayout.LayoutParams flp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        flp.topMargin = dp(3);
        box.addView(feat, flp);

        ProgressBar pb = new ProgressBar(this);
        try { pb.setIndeterminateTintList(ColorStateList.valueOf(0xFF00E5FF)); } catch (Throwable ignored) {}
        LinearLayout.LayoutParams plp = new LinearLayout.LayoutParams(dp(30), dp(30));
        plp.topMargin = dp(10);
        box.addView(pb, plp);

        splashStatus = mkText("正在启动纯汇编内核…", 12f, 0xFFE6F1FF, 0);
        LinearLayout.LayoutParams slp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        slp.topMargin = dp(5);
        box.addView(splashStatus, slp);

        splashLog = mkText("", 9.5f, 0xFF78909C, 0);
        splashLog.setTypeface(Typeface.MONOSPACE);
        splashLog.setGravity(Gravity.CENTER);
        splashLog.setMaxLines(2);
        LinearLayout.LayoutParams loglp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        loglp.topMargin = dp(3);
        box.addView(splashLog, loglp);

        retryBtn = mkBtn("重试启动", 0xFF1E88E5, 10f);
        retryBtn.setVisibility(View.GONE);
        retryBtn.setOnClickListener(new View.OnClickListener() {
            @Override public void onClick(View v) { recreate(); }
        });
        LinearLayout.LayoutParams rlp = new LinearLayout.LayoutParams(dp(120), dp(36));
        rlp.topMargin = dp(8);
        box.addView(retryBtn, rlp);

        FrameLayout.LayoutParams blp = new FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        blp.gravity = Gravity.CENTER;
        s.addView(box, blp);
        return s;
    }

    private void hideSplash() {
        if (splash == null || splash.getVisibility() != View.VISIBLE) return;
        splash.animate().alpha(0f).setDuration(280).withEndAction(new Runnable() {
            @Override public void run() {
                splash.setVisibility(View.GONE);
                splash.setAlpha(1f);
                if (game != null) game.requestFocus();
            }
        }).start();
        game.toast("世界已加载 · 左摇杆移动，右侧滑动视角");
    }

    private void appendLog(String line) {
        if (line == null) return;
        if (line.startsWith("CMD:")) return;
        if (line.length() > 160) line = line.substring(0, 157) + "...";
        logTail.append(line).append('\n');
        if (logTail.length() > 1200) logTail.delete(0, logTail.length() - 1200);
        if (splash != null && splash.getVisibility() == View.VISIBLE && splashLog != null) {
            String[] lines = logTail.toString().split("\n");
            StringBuilder sb = new StringBuilder();
            int start = Math.max(0, lines.length - 2);
            for (int i = start; i < lines.length; i++) {
                if (i > start) sb.append('\n');
                sb.append(lines[i]);
            }
            splashLog.setText(sb.toString());
            if (line.startsWith("ABI:") || line.startsWith("内核")) {
                splashStatus.setText("正在生成 26.3 世界与区块网格…");
            }
        }
    }

    private void showStartupError(int code) {
        if (splash != null) splash.setVisibility(View.VISIBLE);
        if (splashStatus != null) splashStatus.setText("内核启动失败 (code=" + code + ")");
        if (retryBtn != null) retryBtn.setVisibility(View.VISIBLE);
        if (splashLog != null) {
            String t = logTail.toString();
            if (t.length() > 380) t = t.substring(t.length() - 380);
            splashLog.setText(t);
        }
    }

    private LinearLayout buildCmdBar() {
        LinearLayout bar = new LinearLayout(this);
        bar.setOrientation(LinearLayout.HORIZONTAL);
        bar.setGravity(Gravity.CENTER_VERTICAL);
        bar.setPadding(dp(10), dp(5), dp(6), dp(5));
        bar.setBackground(roundRect(0xF20B1420, 0x9900E5FF, 1.2f, 14));
        bar.setVisibility(View.GONE);

        cmdInput = new EditText(this);
        cmdInput.setHint("输入指令：time 6000 / weather rain / dimension nether / goto 100 200");
        cmdInput.setHintTextColor(0x88B0BEC5);
        cmdInput.setTextColor(Color.WHITE);
        cmdInput.setTextSize(TypedValue.COMPLEX_UNIT_SP, 13f);
        cmdInput.setSingleLine(true);
        cmdInput.setBackgroundColor(Color.TRANSPARENT);
        cmdInput.setPadding(dp(8), dp(4), dp(8), dp(4));
        cmdInput.setInputType(InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_FLAG_NO_SUGGESTIONS);
        cmdInput.setImeOptions(EditorInfo.IME_ACTION_SEND);
        cmdInput.setOnEditorActionListener(new TextView.OnEditorActionListener() {
            @Override public boolean onEditorAction(TextView v, int actionId, KeyEvent event) {
                if (actionId == EditorInfo.IME_ACTION_SEND || actionId == EditorInfo.IME_ACTION_DONE
                        || (event != null && event.getKeyCode() == KeyEvent.KEYCODE_ENTER
                        && event.getAction() == KeyEvent.ACTION_DOWN)) {
                    submitCommand();
                    return true;
                }
                return false;
            }
        });
        LinearLayout.LayoutParams ilp = new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f);
        bar.addView(cmdInput, ilp);

        Button send = mkBtn("发送", 0xFF00796B, 10f);
        send.setOnClickListener(new View.OnClickListener() {
            @Override public void onClick(View v) { submitCommand(); }
        });
        LinearLayout.LayoutParams slp = new LinearLayout.LayoutParams(dp(58), dp(34));
        slp.leftMargin = dp(4);
        bar.addView(send, slp);

        Button close = mkBtn("关闭", 0xFF37474F, 10f);
        close.setOnClickListener(new View.OnClickListener() {
            @Override public void onClick(View v) { hideCmdBar(); }
        });
        LinearLayout.LayoutParams clp = new LinearLayout.LayoutParams(dp(58), dp(34));
        clp.leftMargin = dp(4);
        bar.addView(close, clp);
        return bar;
    }

    private void openCmdBar() {
        closeMenu();
        cmdOpen = true;
        cmdBar.setVisibility(View.VISIBLE);
        cmdInput.requestFocus();
        InputMethodManager imm = (InputMethodManager) getSystemService(Context.INPUT_METHOD_SERVICE);
        if (imm != null) imm.showSoftInput(cmdInput, InputMethodManager.SHOW_IMPLICIT);
    }

    private void hideCmdBar() {
        cmdOpen = false;
        if (cmdBar != null) cmdBar.setVisibility(View.GONE);
        if (cmdInput != null) {
            cmdInput.clearFocus();
            InputMethodManager imm = (InputMethodManager) getSystemService(Context.INPUT_METHOD_SERVICE);
            if (imm != null) imm.hideSoftInputFromWindow(cmdInput.getWindowToken(), 0);
        }
        if (game != null) game.requestFocus();
    }

    private void submitCommand() {
        String s = cmdInput.getText().toString().trim();
        if (s.length() == 0) { hideCmdBar(); return; }
        if (s.equalsIgnoreCase("help")) {
            hideCmdBar();
            showHelpDialog();
            return;
        }
        if (s.equalsIgnoreCase("quit") || s.equalsIgnoreCase("exit")) {
            hideCmdBar();
            game.toast("退出请使用 菜单 → 退出游戏（自动保存）");
            return;
        }
        engine.command(s);
        cmdInput.setText("");
        hideCmdBar();
        game.toast("> " + s);
    }

    private View buildMenuOverlay() {
        FrameLayout overlay = new FrameLayout(this);
        overlay.setBackgroundColor(0xAA000000);
        overlay.setVisibility(View.GONE);
        overlay.setOnClickListener(new View.OnClickListener() {
            @Override public void onClick(View v) { closeMenu(); }
        });

        ScrollView sv = new ScrollView(this);
        sv.setFillViewport(true);
        sv.setPadding(dp(22), dp(10), dp(22), dp(10));
        sv.setClipToPadding(false);
        sv.setOnClickListener(new View.OnClickListener() {
            @Override public void onClick(View v) { closeMenu(); }
        });

        LinearLayout card = new LinearLayout(this);
        card.setOrientation(LinearLayout.VERTICAL);
        card.setPadding(dp(16), dp(12), dp(16), dp(12));
        card.setBackground(roundRect(0xF2131D2B, 0x6600E5FF, 1.2f, 16));
        card.setClickable(true);
        card.setOnClickListener(new View.OnClickListener() {
            @Override public void onClick(View v) { /* consume */ }
        });

        LinearLayout header = new LinearLayout(this);
        header.setOrientation(LinearLayout.HORIZONTAL);
        header.setGravity(Gravity.CENTER_VERTICAL);
        TextView title = mkText("游戏菜单 · MC-ASM 26.3", 18f, Color.WHITE, Typeface.BOLD);
        header.addView(title, new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        Button close = mkBtn("返回游戏", 0xFF00695C, 10f);
        close.setOnClickListener(new View.OnClickListener() {
            @Override public void onClick(View v) { closeMenu(); }
        });
        LinearLayout.LayoutParams closeLp = new LinearLayout.LayoutParams(dp(78), dp(32));
        header.addView(close, closeLp);
        card.addView(header);

        TextView sub = mkText("每个按钮都直接向纯汇编内核发送真实指令 · 触控延迟取决于手机性能", 10.5f, 0xFF9FB3C8, 0);
        LinearLayout.LayoutParams slp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        slp.topMargin = dp(1);
        slp.bottomMargin = dp(4);
        card.addView(sub, slp);

        LinearLayout cols = new LinearLayout(this);
        cols.setOrientation(LinearLayout.HORIZONTAL);
        LinearLayout col1 = new LinearLayout(this);
        col1.setOrientation(LinearLayout.VERTICAL);
        LinearLayout col2 = new LinearLayout(this);
        col2.setOrientation(LinearLayout.VERTICAL);
        LinearLayout.LayoutParams c1lp = new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f);
        c1lp.rightMargin = dp(8);
        cols.addView(col1, c1lp);
        cols.addView(col2, new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));

        addSection(col1, "时间 · 光照", new String[]{"日出", "正午", "黄昏", "午夜"},
                new String[]{"time 0", "time 6000", "time 12000", "time 18000"});
        addSection(col1, "天气", new String[]{"晴天", "下雨", "雷暴"},
                new String[]{"weather clear", "weather rain", "weather thunder"});
        addSection(col1, "维度", new String[]{"主世界", "下界", "末地"},
                new String[]{"dimension overworld", "dimension nether", "dimension end"});
        addSection(col1, "云 / 雾", new String[]{"云关", "云快", "云精", "雾开", "雾关"},
                new String[]{"clouds off", "clouds fast", "clouds fancy", "fog on", "fog off"});

        addSection(col2, "双持 / 主手", new String[]{"主手左", "主手右", "副手给", "副手放", "副手换"},
                new String[]{"mainarm left", "mainarm right", "offhand give", "offhand place", "offhand swap"});
        addSection(col2, "快捷动作", new String[]{"物品栏", "挖一次", "放一次", "保存", "状态"},
                new String[]{"inventory", "mine", "place_hotbar", "save", "stats"});
        addSection(col2, "触控与其他", new String[]{"灵敏 -", "灵敏 +", "操作说明", "退出游戏"},
                new String[]{"@sens-", "@sens+", "@help", "@exit"});

        sensLabel = mkText("", 10f, 0xFF80DEEA, 0);
        LinearLayout.LayoutParams sensLp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        sensLp.topMargin = dp(6);
        col2.addView(sensLabel, sensLp);
        updateSensLabel();

        card.addView(cols);
        sv.addView(card, new ViewGroup.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT));
        overlay.addView(sv, new FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));
        return overlay;
    }

    private void addSection(LinearLayout col, String title, String[] labels, final String[] cmds) {
        TextView tv = mkText(title, 10.5f, 0xFF80DEEA, Typeface.BOLD);
        LinearLayout.LayoutParams tlp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        tlp.topMargin = dp(5);
        tlp.leftMargin = dp(1);
        col.addView(tv, tlp);

        int n = labels.length;
        for (int i = 0; i < n; i += 3) {
            LinearLayout row = new LinearLayout(this);
            row.setOrientation(LinearLayout.HORIZONTAL);
            LinearLayout.LayoutParams rlp = new LinearLayout.LayoutParams(
                    ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
            rlp.topMargin = dp(3);
            for (int j = 0; j < 3; j++) {
                int idx = i + j;
                LinearLayout.LayoutParams blp = new LinearLayout.LayoutParams(0, dp(31), 1f);
                blp.leftMargin = j == 0 ? 0 : dp(3);
                if (idx < n) {
                    final String label = labels[idx];
                    final String cmd = cmds[idx];
                    Button b = mkBtn(label, menuColor(cmd), 8f);
                    b.setOnClickListener(new View.OnClickListener() {
                        @Override public void onClick(View v) { dispatchMenuCommand(cmd, label); }
                    });
                    row.addView(b, blp);
                } else {
                    row.addView(new View(this), blp);
                }
            }
            col.addView(row, rlp);
        }
    }

    private int menuColor(String cmd) {
        if (cmd.startsWith("@exit")) return 0xFF7F2A2A;
        if (cmd.startsWith("@")) return 0xFF153C48;
        if (cmd.startsWith("weather")) return 0xFF1E3A4C;
        if (cmd.startsWith("dimension")) return 0xFF332B55;
        if (cmd.startsWith("time")) return 0xFF3A3320;
        if (cmd.startsWith("clouds") || cmd.startsWith("fog")) return 0xFF1D3B45;
        if (cmd.startsWith("offhand") || cmd.startsWith("mainarm")) return 0xFF2C2D48;
        return 0xFF223247;
    }

    private void dispatchMenuCommand(String cmd, String label) {
        if (cmd.equals("@help")) { closeMenu(); showHelpDialog(); return; }
        if (cmd.equals("@exit")) { confirmExit(); return; }
        if (cmd.equals("@sens-")) { adjustSens(-0.15f); return; }
        if (cmd.equals("@sens+")) { adjustSens(0.15f); return; }
        engine.command(cmd);
        game.toast("已发送：" + cmd);
    }

    private void adjustSens(float delta) {
        lookSens = Math.max(0.3f, Math.min(3.0f, lookSens + delta));
        game.setLookSensitivity(lookSens);
        prefs.edit().putFloat("look_sens", lookSens).apply();
        updateSensLabel();
        game.toast("视角灵敏度 " + String.format("%.2fx", lookSens));
    }

    private void updateSensLabel() {
        if (sensLabel != null) sensLabel.setText("当前视角灵敏度：" + String.format("%.2fx", lookSens));
    }

    private void openMenu() {
        hideCmdBar();
        releaseAllInput();
        menuOpen = true;
        menuOverlay.setVisibility(View.VISIBLE);
        game.setControlsEnabled(false);
    }

    private void closeMenu() {
        if (!menuOpen && menuOverlay != null && menuOverlay.getVisibility() != View.VISIBLE) return;
        menuOpen = false;
        if (menuOverlay != null) menuOverlay.setVisibility(View.GONE);
        if (game != null) {
            game.setControlsEnabled(true);
            game.requestFocus();
        }
    }

    private void releaseAllInput() {
        if (game != null) game.releaseAllInput();
    }

    private void showHelpDialog() {
        AlertDialog d = new AlertDialog.Builder(this, android.R.style.Theme_Material_Dialog_Alert)
                .setTitle("MC-ASM 26.3 触控操作与指令")
                .setMessage(HELP_TEXT)
                .setPositiveButton("知道了", null)
                .create();
        d.show();
    }

    private void confirmExit() {
        new AlertDialog.Builder(this, android.R.style.Theme_Material_Dialog_Alert)
                .setTitle("退出游戏")
                .setMessage("退出前会自动保存世界到手机存储。确定退出？")
                .setPositiveButton("退出并保存", new DialogInterface.OnClickListener() {
                    @Override public void onClick(DialogInterface dialog, int which) {
                        finishing = true;
                        if (engine != null) engine.shutdown();
                        ui.postDelayed(new Runnable() {
                            @Override public void run() {
                                if (!isFinishing()) finish();
                            }
                        }, 1600);
                    }
                })
                .setNegativeButton("取消", null)
                .show();
    }

    private void applyFullscreen() {
        View decor = getWindow().getDecorView();
        decor.setSystemUiVisibility(
                View.SYSTEM_UI_FLAG_LAYOUT_STABLE
                        | View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN
                        | View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION
                        | View.SYSTEM_UI_FLAG_FULLSCREEN
                        | View.SYSTEM_UI_FLAG_HIDE_NAVIGATION
                        | View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY);
    }

    @Override
    protected void onResume() {
        super.onResume();
        applyFullscreen();
        if (engine != null) engine.setForeground(true);
        ui.removeCallbacks(idleTicker);
        ui.post(idleTicker);
    }

    @Override
    protected void onPause() {
        super.onPause();
        ui.removeCallbacks(idleTicker);
        releaseAllInput();
        if (engine != null) engine.setForeground(false);
    }

    @Override
    public void onBackPressed() {
        if (cmdOpen) {
            hideCmdBar();
        } else if (menuOpen) {
            closeMenu();
        } else {
            openMenu();
        }
    }

    @Override
    protected void onDestroy() {
        ui.removeCallbacks(idleTicker);
        if (engine != null) engine.shutdown();
        super.onDestroy();
    }
}
