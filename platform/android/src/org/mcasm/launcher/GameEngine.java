package org.mcasm.launcher;

import android.graphics.Bitmap;
import android.os.Build;
import android.os.SystemClock;
import android.util.Log;

import java.io.BufferedInputStream;
import java.io.BufferedReader;
import java.io.BufferedWriter;
import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.OutputStreamWriter;
import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.LinkedHashSet;

/**
 * Persistent bridge to the pure-assembly game payload.
 *
 * The payload is started once with `--mobile <out_dir>`: a 320x180, radius-1
 * REPL tuned for touch interaction.  Every normal command advances one fixed
 * tick and writes frameN.ppm; the bridge keeps at most one command in flight,
 * coalesces look deltas, and pushes decoded frames to the UI thread.
 */
public class GameEngine {
    public interface Listener {
        void onFrame(Bitmap frame, int frameNo, int ticks, int quads, long latencyMs, int fps);
        void onLog(String line);
        void onExit(int code, boolean expected);
    }

    private static final String TAG = "mcasm";

    private final File filesDir;
    private final File outDir;
    private final Listener listener;
    private final boolean arm64;
    private final String abi;
    private Process process;
    private BufferedWriter writer;
    private Thread starterThread;

    private final Object lock = new Object();
    private final ArrayDeque<String> queue = new ArrayDeque<String>();
    private final ArrayDeque<String> toggles = new ArrayDeque<String>();
    private final LinkedHashSet<String> held = new LinkedHashSet<String>();
    private int pendingLookX;
    private int pendingLookY;
    private boolean inFlight;
    private boolean mining;
    private long lastMineAt;
    private long lastIdleTick;
    private long requestStart;
    private long lastFrameAt;
    private int lastFps;
    private volatile boolean started;
    private volatile boolean stopping;
    private volatile boolean foreground = true;

    public GameEngine(File filesDir, Listener listener) {
        this.filesDir = filesDir;
        this.outDir = new File(filesDir, "mobile_out");
        this.listener = listener;
        String a = "";
        try {
            if (Build.SUPPORTED_ABIS != null && Build.SUPPORTED_ABIS.length > 0) {
                a = Build.SUPPORTED_ABIS[0];
            }
        } catch (Throwable ignored) {}
        if (a == null || a.length() == 0) {
            try { a = Build.CPU_ABI == null ? "" : Build.CPU_ABI; } catch (Throwable ignored) {}
        }
        this.abi = a;
        this.arm64 = a.startsWith("arm64") || a.startsWith("aarch64");
    }

    public String getAbi() { return abi; }
    public boolean isArm64() { return arm64; }

    private File libFile(String abiDir, String name) {
        return new File(nativeLibDir, name);
    }

    private String nativeLibDir = "";

    public void start(String nativeLibraryDir) {
        if (nativeLibraryDir != null) this.nativeLibDir = nativeLibraryDir;
        starterThread = new Thread(new Runnable() {
            @Override public void run() { runProcess(); }
        }, "mc-asm-engine");
        starterThread.start();
    }

    private void log(String s) {
        Log.i(TAG, s == null ? "" : s);
        if (listener != null) listener.onLog(s);
    }

    private void runProcess() {
        try {
            if (!outDir.exists() && !outDir.mkdirs()) {
                log("无法创建输出目录: " + outDir.getAbsolutePath());
                if (listener != null) listener.onExit(-1, false);
                return;
            }
            File[] old = outDir.listFiles();
            if (old != null) {
                for (File f : old) {
                    if (f.isFile() && f.getName().startsWith("frame") && f.getName().endsWith(".ppm")) {
                        f.delete();
                    }
                }
            }

            File game = libFile(arm64 ? "arm64-v8a" : "x86_64", "libmcasm_game.so");
            File qemu = libFile("arm64-v8a", "libqemu_x86_64.so");
            try { game.setExecutable(true, false); } catch (Throwable ignored) {}
            try { qemu.setExecutable(true, false); } catch (Throwable ignored) {}
            if (!game.exists()) {
                log("缺少游戏内核: " + game.getAbsolutePath());
                if (listener != null) listener.onExit(-1, false);
                return;
            }
            ArrayList<String> cmd = new ArrayList<String>();
            if (arm64) {
                if (!qemu.exists()) {
                    log("缺少 arm64 转译器: " + qemu.getAbsolutePath());
                    if (listener != null) listener.onExit(-1, false);
                    return;
                }
                cmd.add(qemu.getAbsolutePath());
                cmd.add(game.getAbsolutePath());
            } else if (abi.startsWith("x86_64") || abi.startsWith("x86-64")) {
                cmd.add(game.getAbsolutePath());
            } else {
                log("不支持的 ABI: " + abi);
                if (listener != null) listener.onExit(-1, false);
                return;
            }
            cmd.add("--mobile");
            cmd.add(outDir.getAbsolutePath());

            ProcessBuilder pb = new ProcessBuilder(cmd);
            pb.directory(filesDir);
            pb.redirectErrorStream(true);
            if (arm64) pb.environment().put("GLIBC_TUNABLES", "glibc.pthread.rseq=0");
            log("ABI: " + abi + (arm64 ? " (QEMU x86_64 转译)" : " (原生 x86_64)"));
            log("CMD: " + join(cmd));
            process = pb.start();
            writer = new BufferedWriter(new OutputStreamWriter(process.getOutputStream(), "UTF-8"));
            synchronized (lock) {
                started = true;
                lastIdleTick = SystemClock.uptimeMillis();
            }
            command("step 1");

            BufferedReader br = new BufferedReader(new InputStreamReader(process.getInputStream(), "UTF-8"));
            String line;
            while ((line = br.readLine()) != null) {
                handleLine(line);
            }
            int code = -1;
            try { code = process.waitFor(); } catch (Throwable ignored) {}
            synchronized (lock) { started = false; inFlight = false; }
            log("内核进程退出 code=" + code);
            if (listener != null) listener.onExit(code, stopping);
        } catch (Throwable t) {
            log("内核异常: " + t.toString());
            synchronized (lock) { started = false; inFlight = false; }
            if (listener != null) listener.onExit(-1, stopping);
        }
    }

    private void handleLine(String raw) {
        if (raw == null) return;
        String line = raw;
        if (line.startsWith("> ")) line = line.substring(2);
        int fi = line.indexOf("frame=");
        if (fi >= 0) {
            int frameNo = parseIntAfter(line, "frame=", -1);
            int ticks = parseIntAfter(line, "ticks=", 0);
            int quads = parseIntAfter(line, "quads=", 0);
            if (!looksLikeBanner(line)) {
                long now = SystemClock.uptimeMillis();
                long lat = requestStart > 0 ? (now - requestStart) : 0;
                if (lastFrameAt > 0 && now > lastFrameAt) {
                    long dt = now - lastFrameAt;
                    if (dt > 0) {
                        int inst = (int) Math.min(999, Math.max(1, Math.round(1000.0 * 1000.0 / dt)));
                        lastFps = lastFps == 0 ? inst : (lastFps * 2 + inst) / 3;
                    }
                }
                lastFrameAt = now;
                Bitmap bmp = null;
                if (frameNo >= 0) {
                    File f = new File(outDir, "frame" + frameNo + ".ppm");
                    for (int attempt = 0; attempt < 4 && bmp == null; attempt++) {
                        bmp = readPpm(f);
                        if (bmp == null) {
                            try { Thread.sleep(8); } catch (InterruptedException ignored) {}
                        }
                    }
                }
                synchronized (lock) { inFlight = false; }
                if (bmp != null && listener != null) {
                    listener.onFrame(bmp, frameNo, ticks, quads, lat, lastFps);
                } else if (listener != null) {
                    listener.onLog("帧读取失败: " + line);
                }
                pump();
                return;
            }
        }
        if (line.contains("repl: command failed") || line.contains("play: session step failed")
                || line.contains("play: frame write failed") || line.contains("repl: saved regions=")) {
            log(line);
            synchronized (lock) { inFlight = false; }
            pump();
            return;
        }
        // Initial banner/help and status lines: keep the last few out of the
        // splash log, they do not terminate an in-flight command.
        if (line.length() > 0 && !line.startsWith("commands:") && !line.startsWith("          ")) {
            log(line);
        }
    }

    private static boolean looksLikeBanner(String line) {
        // gm_print_status also emits "frame=..." (no new PPM); that is fine to
        // treat as a completed command, but there is no banner with frame=.
        return false;
    }

    private static int parseIntAfter(String s, String key, int def) {
        int i = s.indexOf(key);
        if (i < 0) return def;
        i += key.length();
        int j = i;
        boolean neg = false;
        if (j < s.length() && s.charAt(j) == '-') { neg = true; j++; }
        int start = j;
        while (j < s.length() && s.charAt(j) >= '0' && s.charAt(j) <= '9') j++;
        if (j == start) return def;
        try {
            int v = Integer.parseInt(s.substring(start, j));
            return neg ? -v : v;
        } catch (Throwable t) { return def; }
    }

    private static String join(ArrayList<String> a) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < a.size(); i++) {
            if (i > 0) sb.append(' ');
            sb.append(a.get(i));
        }
        return sb.toString();
    }

    private boolean writeLine(String s) {
        try {
            if (writer == null) return false;
            writer.write(s);
            writer.write('\n');
            writer.flush();
            return true;
        } catch (Throwable t) {
            log("写入内核失败: " + t.toString());
            return false;
        }
    }

    private void pump() {
        synchronized (lock) {
            if (!started || stopping || !foreground || inFlight) return;
            while (!inFlight) {
                String next = null;
                if (!toggles.isEmpty()) {
                    next = toggles.removeFirst();
                } else if (pendingLookX != 0 || pendingLookY != 0) {
                    int dx = clamp(pendingLookX, -90, 90);
                    int dy = clamp(pendingLookY, -90, 90);
                    pendingLookX -= dx;
                    pendingLookY -= dy;
                    next = "mouse " + dx + " " + dy;
                } else if (!queue.isEmpty()) {
                    next = queue.removeFirst();
                } else {
                    long now = SystemClock.uptimeMillis();
                    if (mining && now - lastMineAt >= 220) {
                        lastMineAt = now;
                        next = "mine";
                    } else if (!held.isEmpty()) {
                        next = "step 1";
                    } else if (now - lastIdleTick >= 1200) {
                        lastIdleTick = now;
                        next = "step 1";
                    }
                }
                if (next == null) break;
                if (!writeLine(next)) break;
                inFlight = true;
                requestStart = SystemClock.uptimeMillis();
            }
        }
    }

    private static int clamp(int v, int lo, int hi) {
        return v < lo ? lo : (v > hi ? hi : v);
    }

    public void setKey(String key, boolean on) {
        synchronized (lock) {
            boolean was = held.contains(key);
            if (was == on) return;
            if (on) {
                held.add(key);
                toggles.add("+" + key);
            } else {
                held.remove(key);
                toggles.add("-" + key);
            }
        }
        pump();
    }

    public void clearKeys() {
        synchronized (lock) {
            if (held.isEmpty()) return;
            for (String k : held) toggles.add("-" + k);
            held.clear();
            mining = false;
        }
        pump();
    }

    public void setLook(int dx, int dy) {
        if (dx == 0 && dy == 0) return;
        synchronized (lock) {
            pendingLookX = clamp(pendingLookX + dx, -600, 600);
            pendingLookY = clamp(pendingLookY + dy, -600, 600);
        }
        pump();
    }

    public void command(String cmd) {
        if (cmd == null) return;
        cmd = cmd.trim();
        if (cmd.length() == 0) return;
        synchronized (lock) { queue.add(cmd); }
        pump();
    }

    public void setMining(boolean on) {
        synchronized (lock) {
            mining = on;
            if (on) lastMineAt = 0;
        }
        pump();
    }

    public void setForeground(boolean f) {
        foreground = f;
        if (f) pump();
    }

    public void onIdle() {
        pump();
    }

    public void shutdown() {
        stopping = true;
        try {
            synchronized (lock) {
                if (started) writeLine("quit");
            }
            if (writer != null) {
                try { writer.flush(); } catch (Throwable ignored) {}
            }
            final Process p = process;
            if (p != null) {
                Thread t = new Thread(new Runnable() {
                    @Override public void run() {
                        try { p.waitFor(); } catch (Throwable ignored) {}
                        try { Thread.sleep(120); } catch (Throwable ignored) {}
                        try { p.destroy(); } catch (Throwable ignored) {}
                    }
                }, "mc-asm-quit");
                t.setDaemon(true);
                t.start();
            }
        } catch (Throwable ignored) {}
    }

    // ---- PPM (P6) decoder: the only frame source is the real game binary ----

    private static int readByte(InputStream in) throws IOException {
        int b = in.read();
        if (b < 0) throw new IOException("eof");
        return b;
    }

    private static String nextToken(InputStream in) throws IOException {
        int b;
        do { b = readByte(in); } while (b == ' ' || b == '\t' || b == '\n' || b == '\r');
        if (b == '#') {
            do { b = readByte(in); } while (b != '\n' && b != '\r');
            return nextToken(in);
        }
        StringBuilder sb = new StringBuilder();
        while (b != ' ' && b != '\t' && b != '\n' && b != '\r' && b != -1) {
            sb.append((char) b);
            b = in.read();
        }
        return sb.toString();
    }

    public static Bitmap readPpm(File f) {
        if (f == null || !f.exists() || f.length() == 0) return null;
        BufferedInputStream in = null;
        try {
            in = new BufferedInputStream(new FileInputStream(f), 16384);
            if (!"P6".equals(nextToken(in))) return null;
            int w = Integer.parseInt(nextToken(in));
            int h = Integer.parseInt(nextToken(in));
            int max = Integer.parseInt(nextToken(in));
            if (max != 255 || w <= 0 || h <= 0 || w > 2048 || h > 2048) return null;
            int total = w * h;
            byte[] rgb = new byte[total * 3];
            int off = 0;
            while (off < rgb.length) {
                int r = in.read(rgb, off, rgb.length - off);
                if (r < 0) break;
                off += r;
            }
            if (off != rgb.length) return null;
            int[] px = new int[total];
            for (int i = 0, j = 0; i < total; i++, j += 3) {
                int r = rgb[j] & 255;
                int g = rgb[j + 1] & 255;
                int b = rgb[j + 2] & 255;
                px[i] = 0xFF000000 | (r << 16) | (g << 8) | b;
            }
            Bitmap bmp = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888);
            bmp.setPixels(px, 0, w, 0, 0, w, h);
            return bmp;
        } catch (Throwable t) {
            return null;
        } finally {
            if (in != null) try { in.close(); } catch (IOException ignored) {}
        }
    }
}
