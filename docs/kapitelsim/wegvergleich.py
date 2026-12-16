"""Auswertung der Wegpaare, Python 3.10+."""
import csv,sys,statistics as st
from collections import defaultdict, Counter

rows={}
for line in csv.reader(sys.stdin):
    w=int(line[0])
    assert line[13]=="J"
    key=(int(line[14]),line[15],w)
    assert key not in rows
    rows[key]=line

def win(r):
    return int(r[27]=="4")

def report(data):
    n=len(data)
    if not n: return
    a,b=[sum(win(x[k]) for x in data) for k in (0,1)]
    diff=sum(win(i)!=win(j) for i,j in data)
    clusters=defaultdict(list)
    for i,j in data:
        clusters[i[14]].append(win(i)-win(j))
    mu=(a-b)/n
    se=sum((sum(v)-mu*len(v))**2 for v in clusters.values())**0.5/n
    print(n,a,b,diff,round(100*mu,2),round(196*se,2))

assert len(rows)==3600 and {k[0] for k in rows}==set(range(240))
print("Basis / Limit",sum(k[2]==-1 for k in rows),sum(int(r[-1])>0 for r in rows.values()))
for k,ch in enumerate((0,2,3,1)):
    pairs=[]
    pos=1+3*ch
    for (sd,pl,w),r in rows.items():
        if w!=-1: continue
        s=rows[sd,pl,k]
        assert r[13:20]==s[13:20] and r[24:27]==s[24:27]
        assert [i for i in range(4) if r[20+i]!=s[20+i]]==[k]
        assert r[pos:pos+3]==s[pos:pos+3]
        if r[pos]=="-1": continue
        pairs.append((r,s) if r[20+k]=="0" else (s,r))
    print("Kapitel",k,"alle / knapp / genug / Gesunde / verletzt")
    report(pairs)
    for flag in (True,False):
        report([(a,b) for a,b in pairs if (int(a[pos])<int(a[pos+1]))==flag])
    for flag in (True,False):
        report([(a,b) for a,b in pairs if (int(a[pos+2])==8+min(k,2))==flag])
    idx=37+3*k
    print("Essen und Gesunde am Kapitelende, beide überlebt")
    for j in (idx,idx+1):
        d=[int(a[j])-int(b[j]) for a,b in pairs if min(int(a[27]),int(b[27]))>k]
        print(len(d),round(st.mean(d),2),sum(x>0 for x in d),sum(x<0 for x in d))
    print("Beispiele 0,1")
    for i in (0,1):
        for a,b in pairs:
            if win(a)-win(b)==1-2*i:
                print(a[14:16], a[pos:pos+3],a[idx:idx+3],b[idx:idx+3],a[27:29],b[27:29])
                break
    # Vorab definierte Regel: bei zu wenig Essen den Versorgungsweg.
    # Herbst: Mühle bei Knappheit. Winter: Vorhut mit mehr Nahrung.
    def auswahl(pair):
        a,b=pair
        arm=int(a[pos])<int(a[pos+1])
        return int(arm if k<2 else not arm)
    print("Vorratsregel",sum(win(pair[auswahl(pair)]) for pair in pairs))
    print("Ohne Suchlimit-Markierung")
    report([(a,b) for a,b in pairs if int(a[-1])==int(b[-1])==0])
    print("Spielpläne")
    for pl in sorted({a[15] for a,b in pairs}):
        print(pl,end=" ")
        report([(a,b) for a,b in pairs if a[15]==pl])
    print("Wie viele Startwerte kippen je nach Plan in beide Richtungen?")
    v=defaultdict(set)
    for a,b in pairs:
        v[a[14]].add(win(a)-win(b))
    print(sum({1,-1}<=x for x in v.values()))
    # Vorgegebene Vergleichsgruppen, keine Kenntnis des späteren Ziehens
    train=[p for p in pairs if int(p[0][14])<120]
    test=[p for p in pairs if int(p[0][14])>=120]
    def richtung(ps):
        return int(sum(win(a)-win(b) for a,b in ps)<0)
    if train and test:
        fix=richtung(train)
        print("Kontrolle n, fest, Vorrat, planabhängig, immer 0, immer 1",len(test),
              sum(win(p[fix]) for p in test),sum(win(p[auswahl(p)]) for p in test),
              sum(win(p[richtung([q for q in train if q[0][15]==p[0][15]])]) for p in test),
              sum(win(a) for a,b in test),sum(win(b) for a,b in test))
