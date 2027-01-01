import java.nio.file.*;
import java.util.*;
import java.util.regex.*;

public class SSAllOracle {
    static final long MASK = 281474976710655L, MULT = 25214903917L;
    static long st;
    static void setSeed(long s){ st=(s^MULT)&MASK; }
    static int next(int bits){ long o=st; long n=(o*MULT+11L)&MASK; st=n; return (int)(n>>>(48-bits)); }
    static int nextInt(int bound){
        if ((bound & (bound-1))==0) return (int)(((long)bound*next(31))>>>31);
        int sample,modulo;
        do { sample=next(31); modulo=sample%bound; } while (sample-modulo+(bound-1)<0);
        return modulo;
    }
    static int spread(int type,int limit){
        if (type==0) return nextInt(limit);
        return (nextInt(limit)+nextInt(limit))/2;
    }
    static int extractInt(String s, String key, int dflt) {
        Matcher m = Pattern.compile("\""+key+"\"\\s*:\\s*(-?\\d+)").matcher(s);
        return m.find()? Integer.parseInt(m.group(1)) : dflt;
    }
    public static void main(String[] a) throws Exception {
        Path dir = Paths.get(a[0]);
        List<Path> files = new ArrayList<>();
        for (Path p : Files.newDirectoryStream(dir, "*.json")) files.add(p);
        Collections.sort(files);
        int idx=0;
        int total=0;
        for (Path f : files) {
            String s = new String(Files.readAllBytes(f), "UTF-8");
            String stem = f.getFileName().toString().replace(".json","");
            if (s.contains("concentric_rings")) { System.out.println("# skip " + stem); idx++; continue; }
            int spacing=extractInt(s,"spacing",-999), sep=extractInt(s,"separation",-999), salt=extractInt(s,"salt",0);
            int type=s.contains("\"triangular\"")?1:0;
            System.out.println("# set " + idx + " " + stem + " spacing="+spacing+" sep="+sep+" salt="+salt+" spread="+type);
            int[][] src = {{0,0},{12345,-6789},{-50000,77777}};
            for (int[] q : src) {
                int gx = Math.floorDiv(q[0],spacing), gz=Math.floorDiv(q[1],spacing);
                setSeed((long)gx*341873128712L + (long)gz*132897987541L + 26L + salt);
                int limit = spacing-sep;
                int dx=spread(type,limit), dz=spread(type,limit);
                int cx=gx*spacing+dx, cz=gz*spacing+dz;
                System.out.printf("%d %d %d %d %d%n", idx, q[0], q[1], cx, cz);
                total++;
            }
            idx++;
        }
        System.out.println("# total " + total);
    }
}
