package org.mcasm.launcher;

import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.LinearGradient;
import android.graphics.Paint;
import android.graphics.Rect;
import android.graphics.RectF;
import android.graphics.Shader;
import android.graphics.Typeface;
import android.os.SystemClock;
import android.view.HapticFeedbackConstants;
import android.view.MotionEvent;
import android.view.View;

import java.util.ArrayList;

/**
 * Full-screen mobile HUD for the pure-assembly mc-asm client.
 *
 * Drawing is done entirely on Canvas over the real 320x180 PPM frames written
 * by the assembly renderer (no generated images, no fake screenshots):
 *   - floating left joystick -> +w/+s/+a/+d
 *   - right-side drag look  -> REPL `mouse dx dy`
 *   - 挖/放/跳/蹲/跑/包 buttons, 9-slot hotbar, menu/command pills
 */
public class GameView extends View {
    public interface ActionListener {
        void onMenu();
        void onChat();
    }

    private static final int ID_JUMP = 1;
    private static final int ID_SNEAK = 2;
    private static final int ID_SPRINT = 3;
    private static final int ID_MINE = 4;
    private static final int ID_PLACE = 5;
    private static final int ID_INV = 6;

    private static class Btn {
        int id;
        String label;
        float cx, cy, r;
        boolean toggle;
        boolean active;
        int accent;
        long pressedUntil;
    }

    private final ArrayList<Btn> buttons = new ArrayList<Btn>();
    private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Paint framePaint = new Paint();
    private final Paint textPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Paint shaderPaint = new Paint();
    private final Rect srcRect = new Rect();
    private final RectF dstRect = new RectF();
    private final RectF tmpRect = new RectF();
    private final RectF topMenuRect = new RectF();
    private final RectF topChatRect = new RectF();
    private final RectF hotRect = new RectF();
    private final RectF iconRect = new RectF();
    private final Typeface medium = Typeface.create("sans-serif-medium", Typeface.NORMAL);
    private final Typeface bold = Typeface.create("sans-serif", Typeface.BOLD);

    private final GameEngine engine;
    private final ActionListener listener;
    private final float dp;

    private int w, h;
    private Bitmap frame;
    private int frameNo, ticks, quads, fps;
    private long latencyMs;

    private float joyDefCx, joyDefCy, joyBaseR, joyKnobR;
    private float joyCx, joyCy, joyKnobX, joyKnobY;
    private float hotSlot, hotGap, hotLeft, hotTop, hotWidth;
    private float s = 1f;

    private int joyPtr = -1, lookPtr = -1, minePtr = -1, jumpPtr = -1;
    private float lookLastX, lookLastY;
    private final boolean[] dir = new boolean[4]; // 0 w, 1 s, 2 a, 3 d
    private boolean sneaking, sprinting;
    private int selectedSlot = 0;
    private boolean controlsEnabled = true;
    private float lookSensitivity = 1f;

    private boolean showOnboarding;
    private long onboardingUntil;
    private String toastText;
    private long toastUntil;

    private static final int[] HOTBAR_COLORS = {
            0xFF5A9E3B, 0xFF8B5A2B, 0xFF8D8D8D, 0xFF6B4A2B, 0xFFD9C98A,
            0xFFEAF4FA, 0xFFB05C3B, 0xFF3D7BD9, 0xFF2B2F3A
    };

    public GameView(Context context, GameEngine engine, ActionListener listener) {
        super(context);
        this.engine = engine;
        this.listener = listener;
        this.dp = context.getResources().getDisplayMetrics().density;
        framePaint.setFilterBitmap(false);
        framePaint.setDither(false);
        setFocusable(true);
        setFocusableInTouchMode(true);
    }

    public void setLookSensitivity(float v) {
        lookSensitivity = Math.max(0.3f, Math.min(3.0f, v));
    }

    public float getLookSensitivity() { return lookSensitivity; }

    public void setControlsEnabled(boolean enabled) {
        controlsEnabled = enabled;
        if (!enabled) releaseAllInput();
        invalidate();
    }

    public void releaseAllInput() {
        releaseJoy();
        lookPtr = -1;
        if (jumpPtr >= 0) { jumpPtr = -1; engine.setKey("space", false); }
        if (minePtr >= 0) { minePtr = -1; engine.setMining(false); }
        for (Btn b : buttons) {
            if (b.id == ID_JUMP) b.active = false;
        }
        if (sneaking) { sneaking = false; engine.setKey("shift", false); }
        if (sprinting) { sprinting = false; engine.setKey("ctrl", false); }
        for (Btn b : buttons) {
            if (b.id == ID_SNEAK || b.id == ID_SPRINT) b.active = false;
        }
        engine.clearKeys();
        invalidate();
    }

    public void setFrame(Bitmap bmp, int no, int tk, int qd, long lat, int fpsVal) {
        if (bmp == null) return;
        Bitmap old = frame;
        frame = bmp;
        if (old != null && old != bmp) {
            try { old.recycle(); } catch (Throwable ignored) {}
        }
        frameNo = no;
        ticks = tk;
        quads = qd;
        latencyMs = lat;
        fps = fpsVal;
        if (!showOnboarding && onboardingUntil == 0) {
            showOnboarding = true;
            onboardingUntil = SystemClock.uptimeMillis() + 6500;
        }
        invalidate();
    }

    public void toast(String msg) {
        toastText = msg;
        toastUntil = SystemClock.uptimeMillis() + 1900;
        invalidate();
        postInvalidateDelayed(1950);
    }

    public void hideOnboarding() {
        if (showOnboarding) {
            showOnboarding = false;
            invalidate();
        }
    }

    @Override
    protected void onSizeChanged(int w, int h, int oldw, int oldh) {
        this.w = w;
        this.h = h;
        s = Math.min(1f, h / (380f * dp));
        joyBaseR = 64f * dp * s;
        joyKnobR = 28f * dp * s;
        joyDefCx = 94f * dp * s;
        joyDefCy = h - 102f * dp * s;
        if (joyDefCy - joyBaseR < 58f * dp) joyDefCy = 58f * dp + joyBaseR;
        if (joyDefCx - joyBaseR < 8f * dp) joyDefCx = 8f * dp + joyBaseR;
        joyCx = joyDefCx;
        joyCy = joyDefCy;
        joyKnobX = 0;
        joyKnobY = 0;

        hotSlot = Math.max(24f * dp, Math.min(34f * dp * s, (w - 32f * dp) / 11.5f));
        hotGap = 3f * dp;
        hotWidth = 9f * hotSlot + 8f * hotGap;
        hotLeft = (w - hotWidth) / 2f;
        hotTop = h - hotSlot - 8f * dp;

        float topH = 30f * dp;
        float topY = 10f * dp;
        float pillW = 62f * dp;
        topMenuRect.set(w - 12f * dp - pillW, topY, w - 12f * dp, topY + topH);
        topChatRect.set(topMenuRect.left - 6f * dp - pillW, topY, topMenuRect.left - 6f * dp, topY + topH);

        buttons.clear();
        addBtn(ID_MINE, "挖", w - 76f * dp * s, h - 88f * dp * s, 44f * dp * s, false, 0xFFFFB74D);
        addBtn(ID_PLACE, "放", w - 172f * dp * s, h - 112f * dp * s, 34f * dp * s, false, 0xFF4FC3F7);
        addBtn(ID_JUMP, "跳", w - 84f * dp * s, h - 204f * dp * s, 40f * dp * s, false, 0xFF81C784);
        addBtn(ID_SNEAK, "蹲", w - 180f * dp * s, h - 176f * dp * s, 32f * dp * s, true, 0xFF26C6DA);
        addBtn(ID_SPRINT, "跑", w - 88f * dp * s, h - 290f * dp * s, 30f * dp * s, true, 0xFF26C6DA);
        addBtn(ID_INV, "包", w - 278f * dp * s, h - 76f * dp * s, 28f * dp * s, false, 0xFFCE93D8);

        shaderPaint.setShader(new LinearGradient(0, 0, 0, 62f * dp, 0x99000000, 0x00000000, Shader.TileMode.CLAMP));
    }

    private void addBtn(int id, String label, float cx, float cy, float r, boolean toggle, int accent) {
        Btn b = new Btn();
        b.id = id;
        b.label = label;
        b.cx = cx;
        b.cy = cy;
        b.r = r;
        b.toggle = toggle;
        b.accent = accent;
        buttons.add(b);
    }

    private Btn button(int id) {
        for (Btn b : buttons) if (b.id == id) return b;
        return null;
    }

    // ------------------------------------------------------------------ touch

    @Override
    public boolean onTouchEvent(MotionEvent ev) {
        int action = ev.getActionMasked();
        if (!controlsEnabled) return false;
        switch (action) {
            case MotionEvent.ACTION_DOWN: {
                handleDown(ev.getPointerId(0), ev.getX(0), ev.getY(0));
                return true;
            }
            case MotionEvent.ACTION_POINTER_DOWN: {
                int i = ev.getActionIndex();
                handleDown(ev.getPointerId(i), ev.getX(i), ev.getY(i));
                return true;
            }
            case MotionEvent.ACTION_MOVE: {
                int n = ev.getPointerCount();
                for (int i = 0; i < n; i++) {
                    int id = ev.getPointerId(i);
                    float x = ev.getX(i), y = ev.getY(i);
                    if (id == joyPtr) moveJoy(x, y);
                    else if (id == lookPtr) moveLook(x, y);
                }
                return true;
            }
            case MotionEvent.ACTION_POINTER_UP:
            case MotionEvent.ACTION_UP: {
                int i = ev.getActionIndex();
                handleUp(ev.getPointerId(i));
                if (action == MotionEvent.ACTION_UP) {
                    // release any stragglers
                    if (joyPtr >= 0) handleUp(joyPtr);
                    if (lookPtr >= 0) lookPtr = -1;
                }
                return true;
            }
            case MotionEvent.ACTION_CANCEL: {
                releaseAllInput();
                return true;
            }
        }
        return true;
    }

    private void handleDown(int id, float x, float y) {
        hideOnboarding();
        if (topChatRect.contains(x, y)) {
            if (listener != null) listener.onChat();
            return;
        }
        if (topMenuRect.contains(x, y)) {
            if (listener != null) listener.onMenu();
            return;
        }
        for (Btn b : buttons) {
            float dx = x - b.cx, dy = y - b.cy;
            if (dx * dx + dy * dy <= (b.r + 4f * dp) * (b.r + 4f * dp)) {
                pressButton(b, id);
                return;
            }
        }
        int slot = hotbarHit(x, y);
        if (slot >= 0) {
            selectSlot(slot);
            return;
        }
        if (x < w * 0.46f && y > h * 0.34f) {
            joyPtr = id;
            joyCx = clamp(x, joyBaseR + 6f * dp, w * 0.32f);
            joyCy = clamp(y, 62f * dp + joyBaseR, h - joyBaseR - 4f * dp);
            joyKnobX = 0;
            joyKnobY = 0;
            updateDirKeys(0, 0);
            invalidate();
            return;
        }
        if (x > w * 0.34f) {
            lookPtr = id;
            lookLastX = x;
            lookLastY = y;
        }
    }

    private void pressButton(Btn b, int id) {
        long now = SystemClock.uptimeMillis();
        b.pressedUntil = now + 140;
        performHapticFeedback(HapticFeedbackConstants.VIRTUAL_KEY);
        switch (b.id) {
            case ID_JUMP:
                jumpPtr = id;
                b.active = true;
                engine.setKey("space", true);
                break;
            case ID_SNEAK:
                sneaking = !sneaking;
                b.active = sneaking;
                engine.setKey("shift", sneaking);
                break;
            case ID_SPRINT:
                sprinting = !sprinting;
                b.active = sprinting;
                engine.setKey("ctrl", sprinting);
                break;
            case ID_MINE:
                minePtr = id;
                b.active = true;
                engine.setMining(true);
                break;
            case ID_PLACE:
                engine.command("place_hotbar");
                break;
            case ID_INV:
                engine.command("inventory");
                break;
        }
        invalidate();
    }

    private void handleUp(int id) {
        if (id == joyPtr) {
            releaseJoy();
            return;
        }
        if (id == lookPtr) {
            lookPtr = -1;
            return;
        }
        if (id == jumpPtr) {
            jumpPtr = -1;
            Btn b = button(ID_JUMP);
            if (b != null) b.active = false;
            engine.setKey("space", false);
            invalidate();
        }
        if (id == minePtr) {
            minePtr = -1;
            Btn b = button(ID_MINE);
            if (b != null) b.active = false;
            engine.setMining(false);
            invalidate();
        }
    }

    private void releaseJoy() {
        joyPtr = -1;
        joyKnobX = 0;
        joyKnobY = 0;
        joyCx = joyDefCx;
        joyCy = joyDefCy;
        updateDirKeys(0, 0);
        invalidate();
    }

    private void moveJoy(float x, float y) {
        float dx = x - joyCx;
        float dy = y - joyCy;
        float d = (float) Math.sqrt(dx * dx + dy * dy);
        if (d > joyBaseR) {
            dx = dx * joyBaseR / d;
            dy = dy * joyBaseR / d;
        }
        joyKnobX = dx;
        joyKnobY = dy;
        updateDirKeys(dx / joyBaseR, dy / joyBaseR);
        invalidate();
    }

    private void updateDirKeys(float nx, float ny) {
        float dead = 0.26f;
        boolean nw = ny < -dead;
        boolean ns = ny > dead;
        boolean na = nx < -dead;
        boolean nd = nx > dead;
        setDir(0, "w", nw);
        setDir(1, "s", ns);
        setDir(2, "a", na);
        setDir(3, "d", nd);
    }

    private void setDir(int idx, String key, boolean on) {
        if (dir[idx] == on) return;
        dir[idx] = on;
        engine.setKey(key, on);
    }

    private void moveLook(float x, float y) {
        float dx = x - lookLastX;
        float dy = y - lookLastY;
        lookLastX = x;
        lookLastY = y;
        int mx = Math.round(dx * 0.55f * lookSensitivity);
        int my = Math.round(dy * 0.55f * lookSensitivity);
        if (mx != 0 || my != 0) engine.setLook(mx, my);
    }

    private int hotbarHit(float x, float y) {
        if (y < hotTop - 6f * dp || y > hotTop + hotSlot + 8f * dp) return -1;
        if (x < hotLeft || x > hotLeft + hotWidth) return -1;
        float rel = x - hotLeft;
        int idx = (int) (rel / (hotSlot + hotGap));
        if (idx < 0) idx = 0;
        if (idx > 8) idx = 8;
        return idx;
    }

    private void selectSlot(int i) {
        if (i < 0 || i > 8 || i == selectedSlot) return;
        int delta = i - selectedSlot;
        if (delta > 4) delta -= 9;
        if (delta < -4) delta += 9;
        selectedSlot = i;
        engine.command("hotbar " + delta);
        performHapticFeedback(HapticFeedbackConstants.VIRTUAL_KEY);
        invalidate();
    }

    private static float clamp(float v, float lo, float hi) {
        return v < lo ? lo : (v > hi ? hi : v);
    }

    // ------------------------------------------------------------------- draw

    @Override
    protected void onDraw(Canvas c) {
        if (w == 0 || h == 0) return;
        c.drawColor(Color.BLACK);

        if (frame != null) {
            int bw = frame.getWidth(), bh = frame.getHeight();
            srcRect.set(0, 0, bw, bh);
            float scale = Math.max(w / (float) bw, h / (float) bh);
            float dw = bw * scale, dh = bh * scale;
            float left = (w - dw) * 0.5f, top = (h - dh) * 0.5f;
            dstRect.set(left, top, left + dw, top + dh);
            c.drawBitmap(frame, srcRect, dstRect, framePaint);
        } else {
            textPaint.setTypeface(medium);
            textPaint.setTextAlign(Paint.Align.CENTER);
            textPaint.setTextSize(15f * dp);
            textPaint.setColor(0xFFB0BEC5);
            c.drawText("正在初始化世界…", w * 0.5f, h * 0.5f, textPaint);
        }

        // subtle top readability gradient
        c.drawRect(0, 0, w, 62f * dp, shaderPaint);

        drawTopBar(c);
        drawHotbar(c);
        drawJoystick(c);
        drawButtons(c);
        long now = SystemClock.uptimeMillis();
        drawOnboarding(c, now);
        drawToast(c, now);
    }

    private void drawTopBar(Canvas c) {
        // status chip
        String status = "MC·ASM 26.3  ·  " + (frame != null ? "320×180" : "…") + "  ·  " + fps + " FPS";
        textPaint.setTypeface(medium);
        textPaint.setTextAlign(Paint.Align.LEFT);
        textPaint.setTextSize(11.5f * dp);
        textPaint.setColor(0xFFFFFFFF);
        float tw = textPaint.measureText(status);
        float left = 12f * dp, top = 10f * dp;
        float right = Math.min(left + tw + 32f * dp, topChatRect.left - 8f * dp);
        float bottom = top + 30f * dp;
        p.setStyle(Paint.Style.FILL);
        p.setColor(0xB30B1420);
        tmpRect.set(left, top, right, bottom);
        c.drawRoundRect(tmpRect, 15f * dp, 15f * dp, p);
        p.setStyle(Paint.Style.STROKE);
        p.setStrokeWidth(1f * dp);
        p.setColor(0x33FFFFFF);
        c.drawRoundRect(tmpRect, 15f * dp, 15f * dp, p);
        // live dot
        p.setStyle(Paint.Style.FILL);
        p.setColor(frame != null ? 0xFF69F0AE : 0xFFFFD54F);
        c.drawCircle(left + 12f * dp, top + 15f * dp, 3.2f * dp, p);
        // clip text inside chip manually
        String shown = status;
        if (tw + 32f * dp > right - left) {
            float avail = right - left - 32f * dp;
            int n = textPaint.breakText(status, true, avail, null);
            shown = status.substring(0, Math.max(0, n - 1)) + "…";
        }
        textPaint.setColor(0xFFE6F1FF);
        c.drawText(shown, left + 21f * dp, top + 19.5f * dp, textPaint);

        drawPill(c, topChatRect, "指令", 0xFF4FC3F7);
        drawPill(c, topMenuRect, "菜单", 0xFFB0BEC5);
    }

    private void drawPill(Canvas c, RectF r, String label, int accent) {
        p.setStyle(Paint.Style.FILL);
        p.setColor(0xB30B1420);
        c.drawRoundRect(r, r.height() * 0.5f, r.height() * 0.5f, p);
        p.setStyle(Paint.Style.STROKE);
        p.setStrokeWidth(1.2f * dp);
        p.setColor(accent & 0x00FFFFFF | 0x66000000);
        c.drawRoundRect(r, r.height() * 0.5f, r.height() * 0.5f, p);
        textPaint.setTypeface(medium);
        textPaint.setTextSize(12f * dp);
        textPaint.setTextAlign(Paint.Align.CENTER);
        textPaint.setColor(0xFFF2F7FF);
        Paint.FontMetrics fm = textPaint.getFontMetrics();
        float baseline = r.centerY() - (fm.ascent + fm.descent) * 0.5f;
        c.drawText(label, r.centerX(), baseline, textPaint);
    }

    private void drawHotbar(Canvas c) {
        float radius = 6f * dp;
        for (int i = 0; i < 9; i++) {
            float l = hotLeft + i * (hotSlot + hotGap);
            float t = hotTop;
            hotRect.set(l, t, l + hotSlot, t + hotSlot);
            boolean sel = i == selectedSlot;
            p.setStyle(Paint.Style.FILL);
            p.setColor(sel ? 0xCC17293B : 0x99101822);
            c.drawRoundRect(hotRect, radius, radius, p);

            // block icon: pixel-shadowed colour tile
            float inset = hotSlot * 0.20f;
            iconRect.set(l + inset, t + inset, l + hotSlot - inset, t + hotSlot - inset * 1.45f);
            p.setColor(HOTBAR_COLORS[i]);
            c.drawRoundRect(iconRect, 2.5f * dp, 2.5f * dp, p);
            p.setColor(0x33FFFFFF);
            c.drawRect(iconRect.left + 1f * dp, iconRect.top + 1f * dp,
                    iconRect.left + (iconRect.width() * 0.46f), iconRect.top + (iconRect.height() * 0.40f), p);
            p.setColor(0x33000000);
            c.drawRect(iconRect.right - (iconRect.width() * 0.36f), iconRect.bottom - (iconRect.height() * 0.32f),
                    iconRect.right, iconRect.bottom, p);

            textPaint.setTypeface(bold);
            textPaint.setTextAlign(Paint.Align.RIGHT);
            textPaint.setTextSize(9f * dp);
            textPaint.setColor(sel ? 0xFFFFFFFF : 0xCCD7E3F0);
            c.drawText(String.valueOf(i + 1), l + hotSlot - 3.5f * dp, t + hotSlot - 3f * dp, textPaint);

            p.setStyle(Paint.Style.STROKE);
            p.setStrokeWidth(sel ? 2.6f * dp : 1f * dp);
            p.setColor(sel ? 0xFF00E5FF : 0x44FFFFFF);
            c.drawRoundRect(hotRect, radius, radius, p);
        }
    }

    private void drawJoystick(Canvas c) {
        float bx = joyPtr >= 0 ? joyCx : joyDefCx;
        float by = joyPtr >= 0 ? joyCy : joyDefCy;
        boolean active = joyPtr >= 0;
        // base
        p.setStyle(Paint.Style.FILL);
        p.setColor(active ? 0x77101C2A : 0x550B1420);
        c.drawCircle(bx, by, joyBaseR, p);
        p.setStyle(Paint.Style.STROKE);
        p.setStrokeWidth(2f * dp);
        p.setColor(active ? 0xCC00E5FF : 0x66FFFFFF);
        c.drawCircle(bx, by, joyBaseR, p);
        // inner ring ticks
        p.setStrokeWidth(1f * dp);
        p.setColor(0x55FFFFFF);
        c.drawCircle(bx, by, joyBaseR * 0.62f, p);
        // knob
        float kx = bx + joyKnobX, ky = by + joyKnobY;
        p.setStyle(Paint.Style.FILL);
        p.setColor(0x22000000);
        c.drawCircle(kx + 1.5f * dp, ky + 2f * dp, joyKnobR, p);
        p.setColor(active ? 0xE600E5FF : 0xCCE6F1FF);
        c.drawCircle(kx, ky, joyKnobR, p);
        p.setColor(active ? 0xFF0B2B36 : 0xFF243447);
        c.drawCircle(kx, ky, joyKnobR * 0.45f, p);

        if (joyPtr < 0) {
            textPaint.setTypeface(medium);
            textPaint.setTextAlign(Paint.Align.CENTER);
            textPaint.setTextSize(10f * dp);
            textPaint.setColor(0xAAFFFFFF);
            c.drawText("移动", bx, by + 4f * dp, textPaint);
        }
    }

    private void drawButtons(Canvas c) {
        long now = SystemClock.uptimeMillis();
        for (Btn b : buttons) {
            boolean flash = b.active || now < b.pressedUntil;
            // drop shadow
            p.setStyle(Paint.Style.FILL);
            p.setColor(0x33000000);
            c.drawCircle(b.cx + 1.5f * dp, b.cy + 2.5f * dp, b.r, p);
            // fill
            int base = flash ? (b.accent & 0x00FFFFFF) | 0xD9000000 : 0xCC0B1420;
            p.setColor(base);
            c.drawCircle(b.cx, b.cy, b.r, p);
            // inner highlight
            p.setStyle(Paint.Style.STROKE);
            p.setStrokeWidth((flash ? 2.6f : 1.8f) * dp);
            p.setColor(flash ? 0xFFFFFFFF : (b.accent & 0x00FFFFFF) | 0xCC000000);
            c.drawCircle(b.cx, b.cy, b.r, p);
            // text
            textPaint.setTypeface(bold);
            textPaint.setTextAlign(Paint.Align.CENTER);
            textPaint.setTextSize(b.r * 0.74f);
            textPaint.setColor(0xFFFFFFFF);
            Paint.FontMetrics fm = textPaint.getFontMetrics();
            float baseline = b.cy - (fm.ascent + fm.descent) * 0.5f;
            c.drawText(b.label, b.cx, baseline, textPaint);
        }
    }

    private void drawOnboarding(Canvas c, long now) {
        if (!showOnboarding || frame == null) return;
        if (now > onboardingUntil) {
            showOnboarding = false;
            return;
        }
        String hint = "左摇杆移动 · 右侧拖动转视角 · 挖/放/跳/蹲/跑 · 点底栏切物品栏";
        textPaint.setTypeface(medium);
        textPaint.setTextAlign(Paint.Align.CENTER);
        textPaint.setTextSize(11.5f * dp);
        float tw = textPaint.measureText(hint);
        float cx = w * 0.5f;
        float top = 50f * dp, bottom = top + 28f * dp;
        float left = Math.max(10f * dp, cx - tw * 0.5f - 14f * dp);
        float right = Math.min(w - 10f * dp, cx + tw * 0.5f + 14f * dp);
        p.setStyle(Paint.Style.FILL);
        p.setColor(0xDD101B28);
        tmpRect.set(left, top, right, bottom);
        c.drawRoundRect(tmpRect, 14f * dp, 14f * dp, p);
        p.setStyle(Paint.Style.STROKE);
        p.setStrokeWidth(1f * dp);
        p.setColor(0x6600E5FF);
        c.drawRoundRect(tmpRect, 14f * dp, 14f * dp, p);
        textPaint.setColor(0xFFE8F7FF);
        Paint.FontMetrics fm = textPaint.getFontMetrics();
        c.drawText(hint, cx, top + (bottom - top) * 0.5f - (fm.ascent + fm.descent) * 0.5f, textPaint);
        postInvalidateDelayed(200);
    }

    private void drawToast(Canvas c, long now) {
        if (toastText == null || now > toastUntil) return;
        textPaint.setTypeface(medium);
        textPaint.setTextAlign(Paint.Align.CENTER);
        textPaint.setTextSize(12f * dp);
        float tw = textPaint.measureText(toastText);
        float cx = w * 0.5f;
        float bottom = hotTop - 12f * dp;
        float top = bottom - 30f * dp;
        float left = Math.max(10f * dp, cx - tw * 0.5f - 16f * dp);
        float right = Math.min(w - 10f * dp, cx + tw * 0.5f + 16f * dp);
        p.setStyle(Paint.Style.FILL);
        p.setColor(0xEE0E1A26);
        tmpRect.set(left, top, right, bottom);
        c.drawRoundRect(tmpRect, 15f * dp, 15f * dp, p);
        p.setStyle(Paint.Style.STROKE);
        p.setStrokeWidth(1f * dp);
        p.setColor(0x8800E5FF);
        c.drawRoundRect(tmpRect, 15f * dp, 15f * dp, p);
        textPaint.setColor(0xFFFFFFFF);
        Paint.FontMetrics fm = textPaint.getFontMetrics();
        c.drawText(toastText, cx, top + (bottom - top) * 0.5f - (fm.ascent + fm.descent) * 0.5f, textPaint);
    }
}
