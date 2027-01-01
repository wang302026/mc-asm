public class SSOracle {
    static final long MASK = 281474976710655L;
    static final long MULT = 25214903917L;
    static class LCG {
        long seed;
        LCG(long s) { setSeed(s); }
        void setSeed(long s) { seed = (s ^ MULT) & MASK; }
        int next(int bits) {
            long old = seed;
            long ns = (old * MULT + 11L) & MASK;
            seed = ns;
            return (int)(ns >> (48 - bits));
        }
        int nextInt() { return next(32); }
        int nextInt(int bound) {
            if (bound <= 0) throw new IllegalArgumentException("Bound must be positive");
            if ((bound & bound - 1) == 0) return (int)((long)bound * next(31) >> 31);
            int sample, modulo;
            do { sample = next(31); modulo = sample % bound; } while (sample - modulo + (bound - 1) < 0);
            return modulo;
        }
        long nextLong() {
            int upper = next(32);
            int lower = next(32);
            long shifted = (long)upper << 32;
            return shifted + lower; // exact source semantics (lower promoted sign-extended)
        }
        float nextFloat() { return next(24) * 5.9604645E-8F; }
        double nextDouble() {
            int upper = next(26);
            int lower = next(27);
            long combined = ((long)upper << 27) + lower;
            return combined * 1.110223E-16F;
        }
    }
    static void setLargeFeatureWithSalt(LCG r, long seed, int x, int z, int blend) {
        long result = (long)x * 341873128712L + (long)z * 132897987541L + seed + blend;
        r.setSeed(result);
    }
    static void setLargeFeatureSeed(LCG r, long seed, int x, int z) {
        r.setSeed(seed);
        long xScale = r.nextLong();
        long zScale = r.nextLong();
        long result = (long)x * xScale ^ (long)z * zScale ^ seed;
        r.setSeed(result);
    }
    static int spread(LCG r, int type, int limit) {
        if (type == 0) return r.nextInt(limit);
        return (r.nextInt(limit) + r.nextInt(limit)) / 2;
    }
    static int[] potential(long seed, int sx, int sz, int spacing, int sep, int salt, int type) {
        int gx = Math.floorDiv(sx, spacing);
        int gz = Math.floorDiv(sz, spacing);
        LCG r = new LCG(0);
        setLargeFeatureWithSalt(r, seed, gx, gz, salt);
        int limit = spacing - sep;
        int dx = spread(r, type, limit);
        int dz = spread(r, type, limit);
        return new int[]{gx * spacing + dx, gz * spacing + dz};
    }
    static boolean freqShould(long seed, int method, int salt, int sx, int sz, float prob) {
        LCG r = new LCG(0);
        switch (method) {
            case 0: // probabilityReducer
                setLargeFeatureWithSalt(r, seed, salt, sx, sz);
                return r.nextFloat() < prob;
            case 1: { // legacyPillagerOutpostReducer
                int cx = sx >> 4;
                int cz = sz >> 4;
                long s = (long)(cx ^ (cz << 4)) ^ seed;
                r.setSeed(s);
                r.nextInt();
                return r.nextInt((int)(1.0F / prob)) == 0;
            }
            case 2: // legacyArbitrarySaltProbabilityReducer
                setLargeFeatureWithSalt(r, seed, sx, sz, 10387320);
                return r.nextFloat() < prob;
            case 3: // legacyProbabilityReducerWithDouble
                setLargeFeatureSeed(r, seed, sx, sz);
                return r.nextDouble() < prob;
            default:
                throw new IllegalArgumentException("bad method");
        }
    }
    static void showPotential(String label, long seed, int sx, int sz, int spacing, int sep, int salt, int type) {
        int[] p = potential(seed, sx, sz, spacing, sep, salt, type);
        System.out.printf("%s: (%d,%d) is=%d gx=%d gz=%d%n", label, p[0], p[1],
            (p[0] == sx && p[1] == sz) ? 1 : 0, Math.floorDiv(sx, spacing), Math.floorDiv(sz, spacing));
    }
    public static void main(String[] args) {
        showPotential("v_0_0", 26L, 0, 0, 34, 8, 10387312, 0);
        showPotential("v_100_100", 26L, 100, 100, 34, 8, 10387312, 0);
        showPotential("v_-1234_5678", 26L, -1234, 5678, 34, 8, 10387312, 0);
        showPotential("v_hit", 26L, 64, -32, 34, 8, 10387312, 0);
        showPotential("e_0_0", 26L, 0, 0, 20, 11, 10387313, 1);
        showPotential("e_5_-7", 26L, 5, -7, 20, 11, 10387313, 1);
        showPotential("e_-6250_6250", 26L, -6250, 6250, 20, 11, 10387313, 1);
        showPotential("m_123_456", 26L, 123, 456, 80, 20, 10387319, 1);
        showPotential("a_-37_-1", 26L, -37, -1, 37, 8, 91231127, 0);
        showPotential("a_1000_2000", 26L, 1000, 2000, 37, 8, 91231127, 0);
        showPotential("t_0_0", 26L, 0, 0, 34, 12, 94251327, 0);
        showPotential("t_-1_-1", 26L, -1, -1, 34, 12, 94251327, 0);
        showPotential("seed0_v_0_0", 0L, 0, 0, 34, 8, 10387312, 0);
        System.out.printf("floorDiv: -1/34=%d, -34/34=%d, -35/34=%d, 123/80=%d%n",
            Math.floorDiv(-1,34), Math.floorDiv(-34,34), Math.floorDiv(-35,34), Math.floorDiv(123,80));
        // frequency vectors
        float[] ps = {0.5f, 0.2f, 0.01f, 0.004f};
        System.out.println("freq0_50=" + (freqShould(26L,0,12345,100,-200,0.5f)?1:0));
        System.out.println("freq0_20=" + (freqShould(26L,0,12345,100,-200,0.2f)?1:0));
        System.out.println("freq1_pillager_0_0=" + (freqShould(26L,1,165745296,0,0,0.2f)?1:0));
        System.out.println("freq1_pillager_16_0=" + (freqShould(26L,1,165745296,16,0,0.2f)?1:0));
        System.out.println("freq1_pillager_160_0=" + (freqShould(26L,1,165745296,160,0,0.2f)?1:0));
        System.out.println("freq1_pillager_0_160=" + (freqShould(26L,1,165745296,0,160,0.2f)?1:0));
        System.out.println("freq2_buried_12345_-9876=" + (freqShould(26L,2,0,12345,-9876,0.01f)?1:0));
        System.out.println("freq2_buried_4_5=" + (freqShould(26L,2,0,4,5,0.01f)?1:0));
        System.out.println("freq2_buried_10_20=" + (freqShould(26L,2,0,10,20,0.01f)?1:0));
        System.out.println("freq3_mineshaft_17_-23=" + (freqShould(26L,3,0,17,-23,0.004f)?1:0));
        System.out.println("freq3_mineshaft_0_0=" + (freqShould(26L,3,0,0,0,0.004f)?1:0));
        int c1=0,c2=0,c3=0,c0=0;
        for (int x=0; x<50000; x++) {
            if (freqShould(26L,3,0,x,0,0.004f)) c3++;
            if (freqShould(26L,2,0,x,0,0.01f)) c2++;
            if (freqShould(26L,1,165745296,x,0,0.2f)) c1++;
            if (freqShould(26L,0,12345,x,0,0.5f)) c0++;
        }
        System.out.printf("counts: method1=%d method2=%d method3=%d method0=%d%n", c1,c2,c3,c0);
        // sample first hits for method3
        System.out.print("m3_hits:");
        int n=0;
        for (int x=0; x<50000 && n<5; x++) if (freqShould(26L,3,0,x,0,0.004f)) { System.out.print(" "+x); n++; }
        System.out.println();
        System.out.print("m2_hits:");
        n=0;
        for (int x=0; x<50000 && n<5; x++) if (freqShould(26L,2,0,x,0,0.01f)) { System.out.print(" "+x); n++; }
        System.out.println();
        System.out.print("m0_hits:");
        n=0;
        for (int x=0; x<50000 && n<5; x++) if (freqShould(26L,0,12345,x,0,0.5f)) { System.out.print(" "+x); n++; }
        System.out.println();
        showPotential("v_hit2", 26L, 2, 13, 34, 8, 10387312, 0);
        showPotential("e_hit2", 26L, 7, 5, 20, 11, 10387313, 1);
        showPotential("m_hit2", 26L, 112, 433, 80, 20, 10387319, 1);
        System.out.println("freq0_12345_x0=" + (freqShould(26L,0,12345,0,0,0.5f)?1:0));
        System.out.println("freq1_hit32=" + (freqShould(26L,1,165745296,32,0,0.2f)?1:0));
        System.out.println("freq2_hit98=" + (freqShould(26L,2,0,98,0,0.01f)?1:0));
        System.out.println("freq3_hit452=" + (freqShould(26L,3,0,452,0,0.004f)?1:0));
        System.out.print("m1_hits:");
        n=0;
        for (int x=0; x<50000 && n<5; x++) if (freqShould(26L,1,165745296,x,0,0.2f)) { System.out.print(" "+x); n++; }
        System.out.println();
    }
}
