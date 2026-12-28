// Independent Java 26.3 environment-attribute reference for Slice 43.
// Mirrors the official float pipeline from:
//   EnvironmentAttributes.java, WeatherAttributes.java, Timelines.java,
//   day.json, AttributeTrackSampler.java, KeyframeTrackSampler.java,
//   ARGB.java, FloatModifier.java, ColorModifier.java, LerpFunction.java,
//   DimensionTypes.java, OverworldBiomes.java, LightmapRenderStateExtractor.java,
//   shaders/core/lightmap.fsh
// Run: java tools/SkyEnvRef.java [tick rain thunder]
// No Minecraft classes are loaded: all formulas are reproduced with float ops.

public class SkyEnvRef {
    static final int PERIOD = 24000;

    static float f(int c) { return c / 255.0f; }
    static float lerp(float a, float p0, float p1) { return p0 + a * (p1 - p0); }
    static float clamp(float v, float lo, float hi) { return Math.max(lo, Math.min(hi, v)); }

    static float sampleFloat(int[] ticks, float[] vals, long dayTime) {
        int t = (int)Math.floorMod(dayTime, (long)PERIOD);
        // segments: wrap(last-period -> first), regular i->i+1, wrap(last -> first+period)
        for (int i = 0; i < ticks.length; i++) {
            int fromTick, toTick; float fromVal, toVal;
            if (i == 0) { // wrap-left segment precedes all regular segments
                fromTick = ticks[ticks.length - 1] - PERIOD;
                toTick = ticks[0];
                fromVal = vals[vals.length - 1];
                toVal = vals[0];
                if (t < toTick) return sampleSeg(t, fromTick, toTick, fromVal, toVal);
                continue;
            }
            fromTick = ticks[i - 1]; toTick = ticks[i];
            fromVal = vals[i - 1]; toVal = vals[i];
            if (t < toTick) return sampleSeg(t, fromTick, toTick, fromVal, toVal);
        }
        // final wrap segment
        return sampleSeg(t, ticks[ticks.length - 1], ticks[0] + PERIOD,
                vals[vals.length - 1], vals[0]);
    }

    static float sampleSeg(int t, int fromTick, int toTick, float fromVal, float toVal) {
        if (t <= fromTick) return fromVal;
        if (t >= toTick) return toVal;
        float alpha = (float)(t - fromTick) / (float)(toTick - fromTick);
        return lerp(alpha, fromVal, toVal);
    }

    static float[] sampleVec(int[] ticks, float[][] vals, long dayTime) {
        float[] r = new float[3];
        for (int c = 0; c < 3; c++) {
            float[] tmp = new float[vals.length];
            for (int i = 0; i < vals.length; i++) tmp[i] = vals[i][c];
            r[c] = sampleFloat(ticks, tmp, dayTime);
        }
        return r;
    }

    static boolean sampleBoolInt(int[] ticks, boolean[] vals, long dayTime) {
        // BOOLEAN keyframeLerp = ofConstant = ofStep(1.0F): alpha>=1 ? to : from
        int t = (int)Math.floorMod(dayTime, (long)PERIOD);
        for (int i = 0; i < ticks.length; i++) {
            int fromTick, toTick; boolean fromVal, toVal;
            if (i == 0) {
                fromTick = ticks[ticks.length - 1] - PERIOD; toTick = ticks[0];
                fromVal = vals[vals.length - 1]; toVal = vals[0];
                if (t < toTick) return sampleBoolSeg(t, fromTick, toTick, fromVal, toVal);
                continue;
            }
            fromTick = ticks[i - 1]; toTick = ticks[i];
            fromVal = vals[i - 1]; toVal = vals[i];
            if (t < toTick) return sampleBoolSeg(t, fromTick, toTick, fromVal, toVal);
        }
        return sampleBoolSeg(t, ticks[ticks.length - 1], ticks[0] + PERIOD,
                vals[vals.length - 1], vals[0]);
    }

    static boolean sampleBoolSeg(int t, int fromTick, int toTick, boolean fromVal, boolean toVal) {
        boolean alphaAtLeastOne;
        if (t <= fromTick) return fromVal;
        if (t >= toTick) return toVal;
        int num = t - fromTick, den = toTick - fromTick;
        return fromVal; // alpha < 1 strictly inside segment -> ofStep(1) returns from
    }

    // ---- day.json tracks ----
    static final int[] FOG_T = {133, 11867, 13670, 22330};
    static final float[][] FOG_V = {
        {f(255), f(255), f(255)}, {f(255), f(255), f(255)},
        {f(15), f(15), f(22)}, {f(15), f(15), f(22)}
    };
    static final int[] SLC_T = {730, 11270, 13140, 22860};
    static final float[][] SLC_V = {
        {f(255), f(255), f(255)}, {f(255), f(255), f(255)},
        {f(122), f(122), f(255)}, {f(122), f(122), f(255)}
    };
    static final int[] SLF_T = {730, 11270, 13140, 22860};
    static final float[] SLF_V = {1.0f, 1.0f, 0.24f, 0.24f};
    static final int[] SLL_T = {133, 11867, 13670, 22330};
    static final float[] SLL_V = {1.0f, 1.0f, 0.26666668f, 0.26666668f};
    static final int[] BEES_T = {12542, 23460};
    static final boolean[] BEES_V = {true, false};

    static final float[] FOG_BASE = {f(192), f(216), f(255)}; // DimensionTypes overworld -4138753 = #C0D8FF
    static final float[] AMBIENT = {f(10), f(10), f(10)};     // DimensionTypes overworld -16119286 = #0A0A0A

    static class Layers { float rain, thunder; }
    static Layers layers(float rawRain, float rawThunder) {
        float r = clamp(rawRain, 0f, 1f);
        float t = clamp(rawThunder, 0f, 1f) * r;
        Layers l = new Layers(); l.rain = r - t; l.thunder = t; return l;
    }

    static float skyLightFactor(long dayTime, float rawRain, float rawThunder) {
        Layers l = layers(rawRain, rawThunder);
        float v = 1.0f * sampleFloat(SLF_T, SLF_V, dayTime);
        if (l.rain > 0f) {
            float target = lerp(0.3125f, v, 0.24f);
            v = lerp(l.rain, v, target);
        }
        if (l.thunder > 0f) {
            float target = lerp(0.52734375f, v, 0.24f);
            v = lerp(l.thunder, v, target);
        }
        return clamp(v, 0f, 1f);
    }

    static float skyLightLevel(long dayTime, float rawRain, float rawThunder) {
        Layers l = layers(rawRain, rawThunder);
        float v = 15.0f * sampleFloat(SLL_T, SLL_V, dayTime);
        if (l.rain > 0f) {
            float target = lerp(0.3125f, v, 4.0f);
            v = lerp(l.rain, v, target);
        }
        if (l.thunder > 0f) {
            float target = lerp(0.52734375f, v, 4.0f);
            v = lerp(l.thunder, v, target);
        }
        return clamp(v, 0f, 15f);
    }

    static float[] skyLightColor(long dayTime, float rawRain, float rawThunder) {
        Layers l = layers(rawRain, rawThunder);
        float[] tr = sampleVec(SLC_T, SLC_V, dayTime);
        float[] c = {tr[0], tr[1], tr[2]};
        float[] night = {f(122), f(122), f(255)};
        if (l.rain > 0f) {
            float sa = f(79); // ARGB.color(0.3125F, NIGHT_SKY_LIGHT_COLOR)
            float[] target = new float[3];
            for (int i = 0; i < 3; i++) target[i] = c[i] + sa * (night[i] - c[i]);
            for (int i = 0; i < 3; i++) c[i] = lerp(l.rain, c[i], target[i]);
        }
        if (l.thunder > 0f) {
            float sa = f(134);
            float[] target = new float[3];
            for (int i = 0; i < 3; i++) target[i] = c[i] + sa * (night[i] - c[i]);
            for (int i = 0; i < 3; i++) c[i] = lerp(l.thunder, c[i], target[i]);
        }
        for (int i = 0; i < 3; i++) c[i] = clamp(c[i], 0f, 1f);
        return c;
    }

    static float[] fogColor(long dayTime, float rawRain, float rawThunder) {
        Layers l = layers(rawRain, rawThunder);
        float[] tr = sampleVec(FOG_T, FOG_V, dayTime);
        float[] c = new float[3];
        for (int i = 0; i < 3; i++) c[i] = FOG_BASE[i] * tr[i];
        float[] rainMul = {f(127), f(127), f(153)};
        float[] thMul = {f(63), f(63), f(76)};
        if (l.rain > 0f) {
            float[] target = new float[3];
            for (int i = 0; i < 3; i++) target[i] = c[i] * rainMul[i];
            for (int i = 0; i < 3; i++) c[i] = lerp(l.rain, c[i], target[i]);
        }
        if (l.thunder > 0f) {
            float[] target = new float[3];
            for (int i = 0; i < 3; i++) target[i] = c[i] * thMul[i];
            for (int i = 0; i < 3; i++) c[i] = lerp(l.thunder, c[i], target[i]);
        }
        for (int i = 0; i < 3; i++) c[i] = clamp(c[i], 0f, 1f);
        return c;
    }

    static boolean beesStay(long dayTime, float rawRain, float rawThunder) {
        Layers l = layers(rawRain, rawThunder);
        boolean v = sampleBoolInt(BEES_T, BEES_V, dayTime);
        if (l.rain > 0f) v = true;   // OR with true (stateChangeLerp ofStep(0): alpha>=0 -> to)
        if (l.thunder > 0f) v = true;
        return v;
    }

    static int packFloor(float[] c) {
        int r = Math.min(255, Math.max(0, (int)Math.floor(c[0] * 255.0f)));
        int g = Math.min(255, Math.max(0, (int)Math.floor(c[1] * 255.0f)));
        int b = Math.min(255, Math.max(0, (int)Math.floor(c[2] * 255.0f)));
        return (r << 16) | (g << 8) | b;
    }

    static int packRound(float[] c) {
        int r = Math.min(255, Math.max(0, Math.round(clamp(c[0], 0f, 1f) * 255.0f)));
        int g = Math.min(255, Math.max(0, Math.round(clamp(c[1], 0f, 1f) * 255.0f)));
        int b = Math.min(255, Math.max(0, Math.round(clamp(c[2], 0f, 1f) * 255.0f)));
        return (r << 16) | (g << 8) | b;
    }

    static float[] lightmap(long dayTime, float rawRain, float rawThunder) {
        float factor = skyLightFactor(dayTime, rawRain, rawThunder);
        float[] skyColor = skyLightColor(dayTime, rawRain, rawThunder);
        // LightmapRenderStateExtractor gamma default = 0.5, no darkness/night vision/boss overlay.
        // lightmap.fsh: sky_level=1 -> get_brightness(1)=1; block_level=0 -> 0; ambient #0A0A0A.
        float[] c = new float[3];
        for (int i = 0; i < 3; i++) {
            c[i] = AMBIENT[i];
            c[i] += skyColor[i] * factor;
            c[i] = clamp(c[i], 0f, 1f);
        }
        float maxComp = Math.max(c[0], Math.max(c[1], c[2]));
        float maxInverted = 1.0f - maxComp;
        float maxScaled = 1.0f - maxInverted * maxInverted * maxInverted * maxInverted;
        float[] ng = new float[3];
        for (int i = 0; i < 3; i++) ng[i] = c[i] * (maxScaled / maxComp);
        float[] out = new float[3];
        for (int i = 0; i < 3; i++) out[i] = lerp(0.5f, c[i], ng[i]);
        return out;
    }

    static String hex(int v) { return String.format("%06x", v & 0xFFFFFF); }

    public static void main(String[] args) throws Exception {
        if (args.length == 3) {
            long tick = Long.parseLong(args[0]);
            float rain = Float.parseFloat(args[1]);
            float thunder = Float.parseFloat(args[2]);
            float[] fog = fogColor(tick, rain, thunder);
            float[] slc = skyLightColor(tick, rain, thunder);
            float[] lm = lightmap(tick, rain, thunder);
            System.out.printf("tick=%d rain=%s thunder=%s fog=%s slc=%s factor=%.9f level=%.9f bees=%d lm=%s%n",
                    tick, rain, thunder, hex(packFloor(fog)), hex(packFloor(slc)),
                    skyLightFactor(tick, rain, thunder), skyLightLevel(tick, rain, thunder),
                    beesStay(tick, rain, thunder) ? 1 : 0, hex(packRound(lm)));
            return;
        }
        if (args.length == 1 && args[0].equals("facbits")) {
            float[][] wx = {{0f, 0f}, {0.25f, 0f}, {0.5f, 0f}, {1f, 0f}, {0.5f, 0.5f}, {1f, 1f}, {1f, 0.5f}, {0.25f, 1f}};
            StringBuilder all = new StringBuilder();
            for (int t = 0; t < 24000; t++) {
                for (int w = 0; w < wx.length; w++) {
                    int fb = Float.floatToRawIntBits(skyLightFactor(t, wx[w][0], wx[w][1]));
                    int lb = Float.floatToRawIntBits(skyLightLevel(t, wx[w][0], wx[w][1]));
                    all.append(t).append(',').append(w).append(',')
                       .append(String.format("%08x", fb)).append(',')
                       .append(String.format("%08x", lb)).append(',')
                       .append(beesStay(t, wx[w][0], wx[w][1]) ? 1 : 0).append('\n');
                }
            }
            System.out.print(all);
            return;
        }
        if (args.length == 1 && args[0].equals("hash")) {
            float[][] wx = {{0f, 0f}, {0.25f, 0f}, {0.5f, 0f}, {1f, 0f}, {0.5f, 0.5f}, {1f, 1f}, {1f, 0.5f}, {0.25f, 1f}};
            long h = 0xcbf29ce484222325L;
            for (int t = 0; t < 24000; t++) {
                for (int w = 0; w < wx.length; w++) {
                    float[] fog = fogColor(t, wx[w][0], wx[w][1]);
                    float[] slc = skyLightColor(t, wx[w][0], wx[w][1]);
                    float[] lm = lightmap(t, wx[w][0], wx[w][1]);
                    int[] vals = {
                        packFloor(fog), packFloor(slc), packRound(lm),
                        Float.floatToRawIntBits(skyLightFactor(t, wx[w][0], wx[w][1])),
                        Float.floatToRawIntBits(skyLightLevel(t, wx[w][0], wx[w][1]))
                    };
                    for (int v : vals) {
                        for (int i = 0; i < 4; i++) {
                            h ^= (v >>> (8 * i)) & 0xff;
                            h *= 0x100000001b3L;
                        }
                    }
                    h ^= beesStay(t, wx[w][0], wx[w][1]) ? 1 : 0;
                    h *= 0x100000001b3L;
                }
            }
            System.out.printf("%016x%n", h);
            return;
        }
        if (args.length == 1 && args[0].equals("facall")) {
            float[][] wx = {{0f, 0f}, {0.25f, 0f}, {0.5f, 0f}, {1f, 0f}, {0.5f, 0.5f}, {1f, 1f}, {1f, 0.5f}, {0.25f, 1f}};
            StringBuilder all = new StringBuilder();
            for (int t = 0; t < 24000; t++) {
                for (int w = 0; w < wx.length; w++) {
                    all.append(t).append(',').append(w).append(',')
                       .append(skyLightFactor(t, wx[w][0], wx[w][1])).append(',')
                       .append(skyLightLevel(t, wx[w][0], wx[w][1])).append(',')
                       .append(beesStay(t, wx[w][0], wx[w][1]) ? 1 : 0).append('\n');
                }
            }
            System.out.print(all);
            return;
        }
        if (args.length == 1 && args[0].equals("all")) {
            float[][] wx = {{0f, 0f}, {0.25f, 0f}, {0.5f, 0f}, {1f, 0f}, {0.5f, 0.5f}, {1f, 1f}, {1f, 0.5f}, {0.25f, 1f}};
            StringBuilder all = new StringBuilder();
            for (int t = 0; t < 24000; t++) {
                for (int w = 0; w < wx.length; w++) {
                    float[] fog = fogColor(t, wx[w][0], wx[w][1]);
                    float[] slc = skyLightColor(t, wx[w][0], wx[w][1]);
                    float[] lm = lightmap(t, wx[w][0], wx[w][1]);
                    all.append(t).append(',').append(w).append(',')
                       .append(hex(packFloor(fog))).append(',')
                       .append(hex(packFloor(slc))).append(',')
                       .append(hex(packRound(lm))).append('\n');
                }
            }
            System.out.print(all);
            return;
        }
        int[] ticks = {0, 100, 133, 500, 730, 1000, 6000, 10500, 11270, 11867, 12300,
                12542, 12729, 12841, 13000, 13140, 13228, 13670, 15000, 18000, 22000,
                22330, 22860, 23032, 23460, 23758, 23999};
        float[][] wx = {{0f, 0f}, {0.25f, 0f}, {0.5f, 0f}, {1f, 0f}, {0.5f, 0.5f}, {1f, 1f}, {1f, 0.5f}, {0.25f, 1f}};
        StringBuilder sb = new StringBuilder();
        for (int t : ticks) {
            for (float[] w : wx) {
                float[] fog = fogColor(t, w[0], w[1]);
                float[] slc = skyLightColor(t, w[0], w[1]);
                float[] lm = lightmap(t, w[0], w[1]);
                sb.append(String.format(java.util.Locale.ROOT,
                        "%d,%.2f,%.2f,%s,%s,%.9f,%.9f,%d,%s%n",
                        t, w[0], w[1], hex(packFloor(fog)), hex(packFloor(slc)),
                        skyLightFactor(t, w[0], w[1]), skyLightLevel(t, w[0], w[1]),
                        beesStay(t, w[0], w[1]) ? 1 : 0, hex(packRound(lm))));
            }
        }
        System.out.print(sb);
    }
}
