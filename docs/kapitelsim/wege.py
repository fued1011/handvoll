"""Paare aus unverändertem Modell 089c249, lediglich Wegwahl und Messpunkte ergänzt."""
from pathlib import Path
import subprocess as sp, tempfile, os, sys
from concurrent.futures import ThreadPoolExecutor

def patch(s,a,b):
    assert s.count(a)==1, a
    return s.replace(a,b)

def run(n,workers):
    s=Path(__file__).with_name("sim.c").read_text()
    s=patch(s,"static void halt(Chap", "static int mess[4][3];\nstatic void halt(Chap")
    s=patch(s,"        halt(c, g);", """        if (c->day==(c->ch==1?4:3)) {
            mess[c->ch][0]=c->food; mess[c->ch][1]=portionen(c);
            mess[c->ch][2]=healthy(c);
        }
        halt(c, g);""")
    s=patch(s,"j.plan = pl;", """j.plan = pl; memset(mess,-1,sizeof mess);
                int flip=atoi(getenv("WEG"));
                if (flip>=0 && pl==0) j.way[flip]^=1;""")
    s=patch(s,"printf(\"J,%d", """for(int b=0;b<4;b++) printf("%d,%d,%d,",mess[b][0],mess[b][1],mess[b][2]);
                printf("J,%d""")
    with tempfile.TemporaryDirectory() as d:
        src=Path(d)/"paar.c"
        src.write_text(s)
        exe=Path(d)/"paar"
        sp.run(["gcc","-O3","-o",exe,src],check=True)
        def job(pair):
            weg,teil=pair
            env=dict(PATH=os.environ["PATH"],WEG=str(weg),HV_BESAB="3",HV_BESESSEN="2",HV_POL="5")
            return sp.check_output([exe,"jahr",str(n),str(teil),str(workers)],env=env,text=True)
        with ThreadPoolExecutor(workers) as pool:
            jobs=[(w,t) for t in range(workers) for w in range(-1,4)]
            for (w,_),out in zip(jobs,pool.map(job,jobs)):
                for line in out.splitlines():
                    print(w,line,sep=",",flush=True)

if __name__=="__main__":
    run(int(sys.argv[1]),int(sys.argv[2]))
