import java.nio.file.*;
import java.util.*;
import java.util.regex.*;

public class PlacementOracle {
    static final long MASK = 281474976710655L, MULT = 25214903917L;
    static final double PI = Math.PI;
    static class LCG {
        long seed;
        LCG(long s) { setSeed(s); }
        void setSeed(long s) { seed = (s ^ MULT) & MASK; }
        int next(int bits) { long o=seed; long n=(o*MULT+11L)&MASK; seed=n; return (int)(n>>>(48-bits)); }
        int nextInt() { return next(32); }
        int nextInt(int bound) {
            if (bound <= 0) throw new IllegalArgumentException("Bound must be positive");
            if ((bound & (bound - 1)) == 0) return (int)(((long)bound * next(31)) >>> 31);
            int sample, modulo;
            do { sample = next(31); modulo = sample % bound; } while (sample - modulo + (bound - 1) < 0);
            return modulo;
        }
        long nextLong() { int u=next(32), l=next(32); return ((long)u << 32) + l; }
        float nextFloat() { return next(24) * 5.9604645E-8F; }
        double nextDouble() { int u=next(26), l=next(27); return (((long)u << 27) + l) * 1.1102230246251565E-16D; }
        LCG fork() { return new LCG(this.nextLong()); }
    }
    static void setLargeFeatureWithSalt(LCG r, long seed, int x, int z, int blend) {
        r.setSeed((long)x * 341873128712L + (long)z * 132897987541L + seed + blend);
    }
    static void setLargeFeatureSeed(LCG r, long seed, int x, int z) {
        r.setSeed(seed); long xs=r.nextLong(), zs=r.nextLong();
        r.setSeed((long)x * xs ^ (long)z * zs ^ seed);
    }
    static boolean freqShould(long seed, int method, int salt, int sx, int sz, float prob) {
        LCG r = new LCG(0);
        switch (method) {
            case 0: setLargeFeatureWithSalt(r, seed, salt, sx, sz); return r.nextFloat() < prob;
            case 1: {
                int cx = sx >> 4, cz = sz >> 4;
                r.setSeed((long)(cx ^ (cz << 4)) ^ seed);
                r.nextInt();
                return r.nextInt((int)(1.0F / prob)) == 0;
            }
            case 2: setLargeFeatureWithSalt(r, seed, sx, sz, 10387320); return r.nextFloat() < prob;
            case 3: setLargeFeatureSeed(r, seed, sx, sz); return r.nextDouble() < prob;
            default: throw new IllegalArgumentException("method " + method);
        }
    }
    static int[] potential(long seed, int sx, int sz, int spacing, int sep, int salt, int type) {
        int gx = Math.floorDiv(sx, spacing), gz = Math.floorDiv(sz, spacing);
        LCG r = new LCG(0); setLargeFeatureWithSalt(r, seed, gx, gz, salt);
        int limit = spacing - sep;
        int dx, dz;
        if (type == 0) { dx=r.nextInt(limit); dz=r.nextInt(limit); }
        else { dx=(r.nextInt(limit)+r.nextInt(limit))/2; dz=(r.nextInt(limit)+r.nextInt(limit))/2; }
        return new int[]{gx*spacing+dx, gz*spacing+dz};
    }
    // Synthetic allowed-biome predicate for findBiomeHorizontal noise/quart coords.
    static boolean synthAllowed(int nx, int ny, int nz) {
        return (((nx * 73856093) ^ (nz * 19349663) ^ ny) & 7) == 0;
    }
    static final int[] NONE = new int[]{0,0};
    // Replicates BiomeSource.findBiomeHorizontal(originX, originY, originZ, 112, 1, allowed, random, false, state)
    static int[] findBiomeHorizontal(LCG rand, int originX, int originY, int originZ, int searchRadius, int skipSteps, boolean findClosest, int mode) {
        int ncx = originX >> 2, ncz = originZ >> 2, nr = searchRadius >> 2, ny = originY >> 2;
        int[] result = null; int found = 0;
        int start = findClosest ? 0 : nr;
        for (int cur = start; cur <= nr; cur += skipSteps) {
            for (int z = -cur; z <= cur; z += skipSteps) {
                boolean zEdge = Math.abs(z) == cur;
                for (int x = -cur; x <= cur; x += skipSteps) {
                    if (findClosest) { boolean xEdge = Math.abs(x) == cur; if (!xEdge && !zEdge) continue; }
                    int nx = ncx + x, nz = ncz + z;
                    boolean ok = mode == 0 ? false : mode == 1 ? synthAllowed(nx, ny, nz)
                        : mode == 2 ? (((nx & 3) == 0) && ((nz & 3) == 0)) : true;
                    if (ok) {
                        if (result == null || rand.nextInt(found + 1) == 0) {
                            result = new int[]{nx << 2, nz << 2};
                            if (findClosest) return result;
                        }
                        found++;
                    }
                }
            }
        }
        return result;
    }
    static int[][] ringPositions(long seed, int count, int distance, int spread, int mode) {
        if (count == 0) return new int[0][];
        int[][] out = new int[count][2];
        LCG random = new LCG(0); random.setSeed(seed);
        double angle = random.nextDouble() * PI * 2.0;
        int posInCircle = 0, circle = 0;
        for (int i = 0; i < count; i++) {
            double dist = 4 * distance + distance * circle * 6 + (random.nextDouble() - 0.5) * (distance * 2.5);
            int initialX = (int)Math.round(Math.cos(angle) * dist);
            int initialZ = (int)Math.round(Math.sin(angle) * dist);
            LCG biomeRand = random.fork();
            int[] found = mode == 0 ? null : findBiomeHorizontal(biomeRand,
                (initialX << 4) + 8, 0, (initialZ << 4) + 8, 112, 1, false, mode);
            if (found != null) out[i] = new int[]{found[0] >> 4, found[1] >> 4};
            else out[i] = new int[]{initialX, initialZ};
            angle += (PI * 2) / spread;
            if (++posInCircle == spread) {
                circle++; posInCircle = 0;
                spread += 2 * spread / (circle + 1);
                spread = Math.min(spread, count - i);
                angle += random.nextDouble() * PI * 2.0;
            }
        }
        return out;
    }
    static class SetDef {
        int idx; String name, type; int spacing, sep, salt, spreadType, method; float freq;
        String exclOther; int exclCount = 0;
    }
    static List<SetDef> sets = new ArrayList<>();
    static Map<String, SetDef> byName = new HashMap<>();
    static int exInt(String s, String key, int dflt) {
        Matcher m = Pattern.compile("\""+key+"\"\\s*:\\s*(-?\\d+)").matcher(s);
        return m.find()? Integer.parseInt(m.group(1)) : dflt;
    }
    static String exStr(String s, String key) {
        Matcher m = Pattern.compile("\""+key+"\"\\s*:\\s*\"([^\"]+)\"").matcher(s);
        return m.find()? m.group(1) : null;
    }
    static float exFloat(String s, String key, float dflt) {
        Matcher m = Pattern.compile("\""+key+"\"\\s*:\\s*([0-9.eE+-]+)").matcher(s);
        return m.find()? Float.parseFloat(m.group(1)) : dflt;
    }
    static void load(String dir) throws Exception {
        List<Path> files = new ArrayList<>();
        for (Path p : Files.newDirectoryStream(Paths.get(dir), "*.json")) files.add(p);
        Collections.sort(files);
        int idx=0;
        for (Path f : files) {
            String s = new String(Files.readAllBytes(f), "UTF-8");
            SetDef d = new SetDef(); d.idx = idx; d.name = f.getFileName().toString().replace(".json","");
            if (s.contains("\"minecraft:concentric_rings\"")) {
                d.type = "rings"; d.spacing=exInt(s,"distance",32); d.sep=exInt(s,"spread",3);
                d.salt=exInt(s,"salt",0); d.method=0; d.freq=1.0f; d.spreadType=0;
            } else {
                d.type = "spread"; d.spacing=exInt(s,"spacing",-999); d.sep=exInt(s,"separation",-999);
                d.salt=exInt(s,"salt",0); d.spreadType=s.contains("\"triangular\"")?1:0;
                String m=exStr(s,"frequency_reduction_method"); d.method = m==null?0:m.equals("legacy_type_1")?1:m.equals("legacy_type_2")?2:m.equals("legacy_type_3")?3:0;
                d.freq = exFloat(s,"frequency",1.0f);
                int ez = s.indexOf("\"exclusion_zone\"");
                if (ez >= 0) {
                    String sub = s.substring(ez);
                    d.exclOther = exStr(sub,"other_set").replace("minecraft:", "");
                    d.exclCount = exInt(sub,"chunk_count",0);
                }
            }
            sets.add(d); byName.put(d.name,d); idx++;
        }
    }
    static Map<String,int[][]> ringCache = new HashMap<>();
    static boolean isPlacement(SetDef d, long seed, int x, int z) {
        if (d.type.equals("spread")) { int[] p=potential(seed,x,z,d.spacing,d.sep,d.salt,d.spreadType); return p[0]==x && p[1]==z; }
        int[][] pos = ringCache.get(d.name);
        if (pos == null) return false;
        for (int[] p : pos) if (p[0]==x && p[1]==z) return true;
        return false;
    }
    static boolean hasInRange(SetDef d, long seed, int sx, int sz, int range, int depth) {
        if (depth > 4) return false;
        for (int x=sx-range; x<=sx+range; x++) for (int z=sz-range; z<=sz+range; z++)
            if (isStructureChunk(d, seed, x, z, depth+1)) return true;
        return false;
    }
    static boolean isStructureChunk(SetDef d, long seed, int x, int z, int depth) {
        if (!isPlacement(d,seed,x,z)) return false;
        if (d.freq < 1.0f) { if (!freqShould(seed,d.method,d.salt,x,z,d.freq)) return false; }
        if (d.exclOther != null) { SetDef o=byName.get(d.exclOther); if (o != null && hasInRange(o,seed,x,z,d.exclCount,depth)) return false; }
        return true;
    }
    static void emitRing(String label, long seed, int count, int distance, int spread, int mode) {
        int[][] pos = ringPositions(seed,count,distance,spread,mode);
        System.out.printf("# ring %s seed=%d count=%d distance=%d spread=%d mode=%d%n", label,seed,count,distance,spread,mode);
        for (int[] p : pos) System.out.printf("%d %d%n", p[0], p[1]);
    }
    public static void main(String[] args) throws Exception {
        load(args[0]);
        System.out.println("# sets " + sets.size());
        emitRing("fallback128", 26L, 128, 32, 3, 0);
        emitRing("pattern128", 26L, 128, 32, 3, 1);
        emitRing("pattern20", 12345L, 20, 32, 3, 1);
        emitRing("fallback5", 0L, 5, 32, 3, 0);
        emitRing("pattern3", -7L, 3, 1, 1, 1);
        // direct findBiomeHorizontal vectors: originX originZ radius mode findClosest -> found? bx bz
        int[][] fo = {{8,8},{0,0},{-1234,5678},{1000,-2000}};
        for (int[] o : fo) for (int mode : new int[]{0,1,2}) for (int fc : new int[]{0,1}) {
            LCG r = new LCG((long)o[0]*31L + o[1]);
            int[] res = findBiomeHorizontal(r, o[0], 0, o[1], 112, 1, fc!=0, mode);
            if (res == null) System.out.printf("# find %d %d %d %d 0 0 0%n", o[0],o[1],mode,fc);
            else System.out.printf("# find %d %d %d %d 1 %d %d%n", o[0],o[1],mode,fc,res[0],res[1]);
        }
        // structure chunk vectors for all sets at fixed coordinates
        int[][] pts = {{0,0},{2,13},{34,8},{34,0},{64,-32},{98,0},{1000,2000},{-1234,5678},{77777,-50000}};
        for (SetDef d : sets) {
            if (d.exclOther != null) ringCache.put(d.name, new int[0][]);
            for (int[] p : pts) {
                boolean v = isStructureChunk(d, 26L, p[0], p[1], 0);
                System.out.printf("# chunk %s %d %d %d%n", d.name, p[0], p[1], v?1:0);
            }
        }
        // pillager/villages exclusion points: scan a region for pillager base hits
        SetDef pil = byName.get("pillager_outposts"), vil = byName.get("villages");
        int allowed=0, forbidden=0, baseHits=0;
        for (int x=-400; x<=400 && (allowed<8 || forbidden<8); x++) {
            for (int z=-400; z<=400 && (allowed<8 || forbidden<8); z++) {
                int[] p = potential(26L, x, z, pil.spacing, pil.sep, pil.salt, pil.spreadType);
                if (p[0]!=x || p[1]!=z) continue;
                if (!freqShould(26L, pil.method, pil.salt, x, z, pil.freq)) continue;
                baseHits++;
                boolean forb = hasInRange(vil, 26L, x, z, pil.exclCount, 0);
                if (forb && forbidden<8) { System.out.printf("# excl_forbidden %d %d%n", x, z); forbidden++; }
                if (!forb && allowed<8) { System.out.printf("# excl_allowed %d %d%n", x, z); allowed++; }
            }
        }
        System.out.printf("# excl_scan baseHits=%d forbidden=%d allowed=%d%n", baseHits, forbidden, allowed);
        // hasInRange vectors for villages around points
        int[][] hr = {{0,0},{34,0},{34,8},{2,13},{100,100},{-1234,5678},{200,200}};
        for (int[] p : hr) for (int r : new int[]{1,10}) {
            boolean v = hasInRange(vil, 26L, p[0], p[1], r, 0);
            System.out.printf("# range villages %d %d %d %d%n", p[0],p[1],r, v?1:0);
        }
    }
}
