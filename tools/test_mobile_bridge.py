import subprocess, time, os, re, shutil
root='/home/user/Doubao/chats/38461992984745474/mc-asm'
out='/tmp/bridge_mobile_out'
shutil.rmtree(out, ignore_errors=True); os.makedirs(out)
p=subprocess.Popen([root+'/build/mc-asm-slice55','--mobile',out], stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, bufsize=1)
cmds=['step 1','mouse 40 0','+w','step 1','step 1','step 1','-w','mine','place_stone','hotbar 2','place_hotbar','inventory','inventory','time 6000','weather rain','weather clear','dimension nether','dimension overworld','clouds fast','clouds fancy','fog off','fog on','offhand give','offhand swap','offhand place','mainarm left','mainarm right','+space','-space','+shift','-shift','+ctrl','-ctrl','save','stats','quit']
lat=[]; frames=0; bad=[]
for i,c in enumerate(cmds):
    t0=time.time(); p.stdin.write(c+'\n'); p.stdin.flush()
    if c=='quit': break
    while True:
        line=p.stdout.readline()
        if line=='': bad.append(('EOF after',c)); break
        if 'frame=' in line:
            m=re.search(r'frame=(\d+)', line); n=int(m.group(1)) if m else -1
            if n>=0:
                fp=os.path.join(out, f'frame{n}.ppm')
                for _ in range(4):
                    if os.path.exists(fp) and os.path.getsize(fp)>100: break
                    time.sleep(0.01)
                if not (os.path.exists(fp) and os.path.getsize(fp)>100): bad.append(('missing frame',c,n))
                else: frames+=1
            lat.append(time.time()-t0)
            break
        if 'repl: saved regions=' in line:
            lat.append(time.time()-t0); break
        if 'repl: command failed' in line:
            bad.append(('failed',c)); break
p.stdin.close(); p.wait(timeout=5)
print('commands', len(cmds), 'frames', frames, 'bad', bad[:5])
if lat:
    print('n',len(lat),'avg_ms',round(1000*sum(lat)/len(lat),1),'min_ms',round(1000*min(lat),1),'max_ms',round(1000*max(lat),1))
