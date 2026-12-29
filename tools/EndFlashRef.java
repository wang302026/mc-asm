import java.util.Random;
public class EndFlashRef {
  static final float[] SIN = new float[65536];
  static {
    for (int i=0;i<65536;i++) SIN[i]=(float)Math.sin(i/10430.378350470453);
  }
  static float sin(double v) { return SIN[(int)((long)(v*10430.378350470453) & 65535L)]; }
  static float sinF(float v) { return sin((double)v); }
  static final class S {
    long flashSeed; int offset; int duration; float intensity, oldIntensity, xAngle, yAngle;
  }
  static boolean tick(S s, long clock) {
    boolean oldZero = s.intensity == 0.0F;
    s.oldIntensity = s.intensity;
    long newSeed = clock / 600L;
    if (newSeed != s.flashSeed) {
      Random r = new Random(newSeed);
      r.nextFloat();
      s.offset = r.nextInt(201);
      int i = Math.min(380, 600 - s.offset);
      s.duration = r.nextInt(i - 100 + 1) + 100;
      float f = r.nextFloat();
      s.xAngle = f * 70.0F + (-60.0F);
      float g = r.nextFloat();
      s.yAngle = g * 360.0F + (-180.0F);
      s.flashSeed = newSeed;
    }
    long within = clock % 600L;
    if (within >= s.offset && within <= s.offset + s.duration) {
      float f = (float)(within - s.offset) * (float)Math.PI / s.duration;
      s.intensity = sinF(f);
    } else {
      s.intensity = 0.0F;
    }
    return oldZero && s.intensity > 0.0F;
  }
  static String bits(float f) { return String.format("0x%08x", Float.floatToRawIntBits(f)); }
  static void dump(long clock) {
    S s = new S();
    long t = 0;
    boolean started = false;
    for (long c=0;c<=clock;c++) {
      started = tick(s, c);
    }
    System.out.printf("clock=%d seed=%d off=%d dur=%d x=%s(%.9f) y=%s(%.9f) int=%s(%.9f) old=%s(%.9f) started=%d%n",
      clock, s.flashSeed, s.offset, s.duration, bits(s.xAngle), s.xAngle, bits(s.yAngle), s.yAngle,
      bits(s.intensity), s.intensity, bits(s.oldIntensity), s.oldIntensity, started?1:0);
  }
  public static void main(String[] a) {
    for (long c : new long[]{0,1,299,599,600,601,650,900,1199,1200,1500,1799,1800,2400,3000,3600}) dump(c);
    // scan peaks: first 10 intervals with max intensity
    S s = new S();
    for (long c=0;c<6000;c++) {
      tick(s,c);
      if (s.intensity > 0.999f) {
        System.out.printf("PEAK clock=%d seed=%d off=%d dur=%d x=%.6f y=%.6f int=%.6f%n", c, s.flashSeed, s.offset, s.duration, s.xAngle, s.yAngle, s.intensity);
      }
    }
  }
}
