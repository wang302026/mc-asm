package org.mcasm.launcher;

import android.app.Activity;
import android.graphics.Bitmap;
import android.os.Build;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.text.method.ScrollingMovementMethod;
import android.util.TypedValue;
import android.view.Gravity;
import android.view.ViewGroup;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;

import java.io.BufferedInputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.StringWriter;
import java.lang.reflect.Method;
import java.util.ArrayList;

/**
 * Minimal Android launcher for the pure-assembly mc-asm slice60 build.
 *
 * The game binary is the Linux x86-64 static ELF built by build.sh, packaged as
 * lib/.../libmcasm_game.so so Android extracts it into nativeLibraryDir.
 *   - x86_64 devices/emulators execute it directly.
 *   - arm64 devices execute it through a bundled static qemu-x86_64 (arm64)
 *     user-mode translator packaged as libqemu_x86_64.so.
 * The activity runs `--play <files>/play_out 9` (3 frames on arm64 emulation),
 * then parses the real P6 PPM frame written by ppm.asm and shows it as a
 * Bitmap. No image generation is involved.
 */
public class MainActivity extends Activity {
    // Android arm64 seccomp blocks the rseq syscall used by static glibc;
    // QEMU user-mode forwards it and the guest dies with SIGSYS (exit 159).
    // Disabling glibc rseq keeps the pure-assembly game payload runnable.
    private static final String GLIBC_RSEQ_OFF = "glibc.pthread.rseq=0";
    private TextView status;
    private ImageView image;
    private final Handler ui = new Handler(Looper.getMainLooper());

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setPadding(24, 24, 24, 24);
        root.setBackgroundColor(0xFFFFFFFF);

        TextView title = new TextView(this);
        title.setText("mc-asm 26.3 · Slice64 pure-assembly build");
        title.setTextSize(TypedValue.COMPLEX_UNIT_SP, 16);
        title.setGravity(Gravity.CENTER_HORIZONTAL);
        root.addView(title);

        image = new ImageView(this);
        image.setAdjustViewBounds(true);
        LinearLayout.LayoutParams ilp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        image.setLayoutParams(ilp);
        root.addView(image);

        ScrollView scroll = new ScrollView(this);
        scroll.setLayoutParams(new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, 0, 1.0f));
        status = new TextView(this);
        status.setTypeface(android.graphics.Typeface.MONOSPACE);
        status.setTextSize(TypedValue.COMPLEX_UNIT_SP, 11);
        status.setMovementMethod(new ScrollingMovementMethod());
        status.setText("starting...\n");
        scroll.addView(status);
        root.addView(scroll);

        setContentView(root);
        startRun();
    }

    private void startRun() {
        new Thread(new Runnable() {
            @Override public void run() { runGame(); }
        }, "mc-asm-run").start();
    }

    private void appendStatus(final String line) {
        ui.post(new Runnable() {
            @Override public void run() {
                status.append(line + "\n");
            }
        });
    }

    private File nativeFile(String name) {
        return new File(getApplicationInfo().nativeLibraryDir, name);
    }

    private static String firstAbi() {
        try {
            if (Build.SUPPORTED_ABIS != null && Build.SUPPORTED_ABIS.length > 0) {
                return Build.SUPPORTED_ABIS[0];
            }
        } catch (Throwable ignored) {}
        return Build.CPU_ABI == null ? "" : Build.CPU_ABI;
    }

    private void runGame() {
        final File files = getFilesDir();
        final File out = new File(files, "play_out");
        if (!out.exists()) out.mkdirs();
        String abi = firstAbi();
        appendStatus("ABI: " + abi);
        File game = nativeFile("libmcasm_game.so");
        File qemu = nativeFile("libqemu_x86_64.so");
        try { game.setExecutable(true, false); } catch (Throwable ignored) {}
        try { qemu.setExecutable(true, false); } catch (Throwable ignored) {}
        if (!game.exists()) {
            appendStatus("missing game binary: " + game.getAbsolutePath());
            return;
        }
        ArrayList<String> cmd = new ArrayList<String>();
        boolean arm64 = abi.startsWith("arm64") || abi.startsWith("aarch64");
        int frames = 9;
        if (arm64) {
            if (!qemu.exists()) {
                appendStatus("missing arm64 qemu translator: " + qemu.getAbsolutePath());
                return;
            }
            cmd.add(qemu.getAbsolutePath());
            cmd.add(game.getAbsolutePath());
            frames = 3;
        } else if (abi.startsWith("x86_64") || abi.startsWith("x86-64")) {
            cmd.add(game.getAbsolutePath());
        } else {
            appendStatus("unsupported ABI (need x86_64 or arm64): " + abi);
            return;
        }
        cmd.add("--play");
        cmd.add(out.getAbsolutePath());
        cmd.add(Integer.toString(frames));
        appendStatus("cmd: " + join(cmd));

        try {
            ProcessBuilder pb = new ProcessBuilder(cmd);
            pb.directory(files);
            pb.redirectErrorStream(true);
            if (arm64) {
                pb.environment().put("GLIBC_TUNABLES", GLIBC_RSEQ_OFF);
            }
            Process p = pb.start();
            InputStream is = p.getInputStream();
            StringWriter sw = new StringWriter();
            byte[] buf = new byte[4096];
            int n;
            while ((n = is.read(buf)) > 0) {
                sw.write(new String(buf, 0, n, "UTF-8"));
            }
            int rc = p.waitFor();
            String output = sw.toString();
            appendStatus("exit=" + rc);
            appendStatus(output.trim());

            // Show the last real PPM frame written by the program.
            File frame = null;
            for (int k = frames - 1; k >= 0; k--) {
                File f = new File(out, "frame" + k + ".ppm");
                if (f.exists() && f.length() > 0) { frame = f; break; }
            }
            if (frame == null) {
                appendStatus("no PPM frame produced in " + out.getAbsolutePath());
                return;
            }
            appendStatus("frame: " + frame.getAbsolutePath() + " (" + frame.length() + " bytes)");
            final Bitmap bmp = readPpm(frame);
            if (bmp == null) {
                appendStatus("PPM decode failed");
                return;
            }
            ui.post(new Runnable() {
                @Override public void run() { image.setImageBitmap(bmp); }
            });
        } catch (Throwable t) {
            appendStatus("error: " + t.toString());
        }
    }

    private static String join(ArrayList<String> a) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < a.size(); i++) {
            if (i > 0) sb.append(' ');
            String s = a.get(i);
            if (s.indexOf(' ') >= 0) sb.append('"').append(s).append('"');
            else sb.append(s);
        }
        return sb.toString();
    }

    private static int readByte(InputStream in) throws IOException {
        int b = in.read();
        if (b < 0) throw new IOException("unexpected EOF");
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

    private static Bitmap readPpm(File f) throws IOException {
        BufferedInputStream in = new BufferedInputStream(new FileInputStream(f));
        try {
            String magic = nextToken(in);
            if (!"P6".equals(magic)) return null;
            int w = Integer.parseInt(nextToken(in));
            int h = Integer.parseInt(nextToken(in));
            int max = Integer.parseInt(nextToken(in));
            if (max != 255 || w <= 0 || h <= 0) return null;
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
            for (int i = 0; i < total; i++) {
                int r = rgb[i * 3] & 255;
                int g = rgb[i * 3 + 1] & 255;
                int b = rgb[i * 3 + 2] & 255;
                px[i] = 0xFF000000 | (r << 16) | (g << 8) | b;
            }
            Bitmap bmp = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888);
            bmp.setPixels(px, 0, w, 0, 0, w, h);
            return bmp;
        } finally {
            try { in.close(); } catch (IOException ignored) {}
        }
    }
}
