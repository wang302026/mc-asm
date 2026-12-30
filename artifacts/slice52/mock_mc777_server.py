import socket, struct, json, sys, threading, time

def rvar(c, n=None):
    v=0; s=0; b=b''
    while True:
        x=c.recv(1)
        if not x: raise EOFError
        b+=x; v |= (x[0]&0x7f)<<s; s+=7
        if not (x[0]&0x80): return v,b

def wvar(v):
    out=b''
    while True:
        d=v&0x7f; v>>=7
        if v: out+=bytes([d|0x80])
        else: out+=bytes([d]); return out

srv=socket.socket(); srv.setsockopt(socket.SOL_SOCKET,socket.SO_REUSEADDR,1); srv.bind(('127.0.0.1',25599)); srv.listen(1)
print('mock: listening 127.0.0.1:25599', flush=True)
conn,addr=srv.accept()
ln,_=rvar(conn); frame=b''
while len(frame)<ln:
    x=conn.recv(ln-len(frame));
    if not x: break
    frame+=x
# decode handshake
def rv(buf,i):
    v=0;s=0
    while True:
        b=buf[i]; i+=1; v|=(b&0x7f)<<s; s+=7
        if not (b&0x80): return v,i
i=0; pid,i=rv(frame,i); proto,i=rv(frame,i); hl,i=rv(frame,i); host=frame[i:i+hl].decode(); i+=hl; port=struct.unpack('>H',frame[i:i+2])[0]; i+=2; nxt,i=rv(frame,i)
print(f'mock: handshake pid={pid} proto={proto} host={host} port={port} next={nxt}', flush=True)
ln2,_=rvar(conn); req=conn.recv(ln2)
print(f'mock: status request len={ln2} bytes={req.hex()}', flush=True)
js=json.dumps({"version":{"name":"26.3","protocol":777},"players":{"max":20,"online":3},"description":{"text":"Hello from mock 777"}},separators=(',',':')).encode()
payload=wvar(0)+wvar(len(js))+js
conn.sendall(wvar(len(payload))+payload)
time.sleep(0.2)
conn.close(); srv.close()
