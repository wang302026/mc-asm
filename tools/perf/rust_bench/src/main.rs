use mcrs_world::chunk::Chunk;
use mcrs_world::palette::{PalettedContainer, BIOME_PALETTE, BLOCK_PALETTE};
use mcrs_world::MIN_Y;
use std::hint::black_box;
use std::time::Instant;

const GET_N: u64 = 20_000_000;
const SET_N: u64 = 200;

fn make_chunk() -> Chunk {
    let mut c = Chunk::new_empty(mcrs_world::chunk::ChunkPos::new(0, 0));
    for (si, sec) in c.sections.iter_mut().enumerate() {
        let mut vals = Vec::with_capacity(4096);
        for i in 0..4096u32 {
            let v = ((i.wrapping_mul(2654435761) >> 20) % 512) ^ ((si as u32) << 1);
            vals.push(v);
        }
        *sec = mcrs_world::chunk::ChunkSection::from_blocks(
            PalettedContainer::from_values(BLOCK_PALETTE, vals),
            PalettedContainer::single(BIOME_PALETTE, 41),
        );
    }
    c
}

fn main() {
    let mut c = make_chunk();
    // warmup
    let mut warm: u64 = 0;
    for i in 0..1_000_000u64 {
        let r = i.wrapping_mul(1664525).wrapping_add(1013904223);
        let x = ((r >> 8) & 15) as i32;
        let z = ((r >> 12) & 15) as i32;
        let sec = ((r >> 16) & 15) as i32;
        let ly = ((r >> 20) & 15) as i32;
        let y = MIN_Y + sec * 16 + ly;
        warm = warm.wrapping_add(c.get_block(x, y, z).unwrap_or(0) as u64);
    }
    black_box(warm);

    let t0 = Instant::now();
    let mut sum: u64 = 0;
    for i in 0..GET_N {
        let r = i.wrapping_mul(1664525).wrapping_add(1013904223);
        let x = ((r >> 8) & 15) as i32;
        let z = ((r >> 12) & 15) as i32;
        let sec = ((r >> 16) & 15) as i32;
        let ly = ((r >> 20) & 15) as i32;
        let y = MIN_Y + sec * 16 + ly;
        sum = sum.wrapping_add(c.get_block(black_box(x), black_box(y), black_box(z)).unwrap_or(0) as u64);
    }
    let ns = t0.elapsed().as_nanos() as u64;
    black_box(sum);
    println!("rust_chunk_get_ns={} ops={} ns_per_op={:.3}", ns, GET_N, ns as f64 / GET_N as f64);

    let t1 = Instant::now();
    let mut st: u64 = 0;
    for i in 0..SET_N {
        let r = i.wrapping_mul(1664525).wrapping_add(1013904223);
        let x = ((r >> 8) & 15) as i32;
        let z = ((r >> 12) & 15) as i32;
        let sec = ((r >> 16) & 15) as i32;
        let ly = ((r >> 20) & 15) as i32;
        let y = MIN_Y + sec * 16 + ly;
        let v = ((r >> 4) as u32) % 512;
        st += c.set_block(black_box(x), black_box(y), black_box(z), black_box(v)) as u64;
    }
    let ns2 = t1.elapsed().as_nanos() as u64;
    black_box(st);
    println!("rust_chunk_set_ns={} ops={} ns_per_op={:.3}", ns2, SET_N, ns2 as f64 / SET_N as f64);

    // Heightmap benchmark: 24 sections, every column solid from y=-64..80, air above.
    let mut hc = Chunk::new_empty(mcrs_world::chunk::ChunkPos::new(0, 0));
    for (si, sec) in hc.sections.iter_mut().enumerate() {
        let base_y = MIN_Y + (si as i32) * 16;
        let mut vals = vec![0u32; 4096];
        for ly in 0..16usize {
            let y = base_y + ly as i32;
            if y <= 80 {
                for i in 0..256usize { vals[(ly << 8) | i] = 1; }
            }
        }
        *sec = mcrs_world::chunk::ChunkSection::from_blocks(
            PalettedContainer::from_values(BLOCK_PALETTE, vals),
            PalettedContainer::single(BIOME_PALETTE, 41),
        );
    }
    const HM_N: u64 = 2000;
    let mut hsum: i64 = 0;
    for _ in 0..50 { let h = hc.pack_heightmap(); hsum ^= h[0] ^ h[36]; }
    let th = Instant::now();
    for _ in 0..HM_N {
        let h = hc.pack_heightmap();
        hsum = hsum.wrapping_add(h[0] ^ h[36]);
    }
    let nsh = th.elapsed().as_nanos() as u64;
    black_box(hsum);
    let hv = hc.pack_heightmap();
    println!("rust_heightmap_ns={} ops={} ns_per_op={:.3} hm0={:016x} hm36={:016x}", nsh, HM_N, nsh as f64 / HM_N as f64, hv[0] as u64, hv[36] as u64);
}
