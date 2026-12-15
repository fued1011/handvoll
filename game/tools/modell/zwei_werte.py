import random, itertools
random.seed(7)
def day(deck, hand_n, acts, g, w=6, opp=4):
    hand = random.sample(deck, hand_n)
    best=None
    # jede Karte: 0=nicht, 1=Gefahr, 2=Arbeit, 3=Gelegenheit
    for assign in itertools.product(range(4), repeat=hand_n):
        if sum(1 for a in assign if a) > acts: continue
        k = sum(hand[i][0] for i,a in enumerate(assign) if a==1)
        ar = sum(hand[i][1] for i,a in enumerate(assign) if a==2)
        op = sum(max(hand[i]) for i,a in enumerate(assign) if a==3)
        val = (0 if k>=g else -6) + min(ar,w) + (3 if op>=opp else 0)
        off = sum(1 for i,a in enumerate(assign) if (a==1 and hand[i][0]<hand[i][1]) or (a==2 and hand[i][1]<hand[i][0]))
        key=(val,-off)
        if best is None or key>best[0]: best=(key,off,val)
    return best[1]>0, best[2]
def run(name, deck, g):
    n=4000; offs=0; vals=0
    for _ in range(n):
        o,v=day(deck,5,3,g); offs+=o; vals+=v
    return offs/n, vals/n
two=[(2,1)]*3+[(1,2)]*3+[(3,1),(1,3)]
steil=[(3,0)]*3+[(0,3)]*3+[(3,1),(1,3)]
for g in (3,4,5,6,7):
    a=run("2/1",two,g); b=run("3/0",steil,g)
    print(f"Gefahr {g}: Profil 2/1+1/2 -> fremd eingesetzt an {a[0]*100:4.0f}% der Tage | Profil 3/0+0/3 -> {b[0]*100:4.0f}%")

print("--- Varianten, Profil 2/1+1/2, Gefahr 4 ---")
def day2(deck, hand_n, acts, dangers, w):
    hand = random.sample(deck, hand_n); L=len(dangers)
    best=None
    for assign in itertools.product(range(L+2), repeat=hand_n):   # 0 nicht, 1..L Gefahren, L+1 Arbeit
        if sum(1 for a in assign if a) > acts: continue
        val=0
        for d in range(L):
            k=sum(hand[i][0] for i,a in enumerate(assign) if a==d+1)
            val += 0 if k>=dangers[d] else -6
        ar=sum(hand[i][1] for i,a in enumerate(assign) if a==L+1)
        val += min(ar,w)
        off=sum(1 for i,a in enumerate(assign) if (1<=a<=L and hand[i][0]<hand[i][1]) or (a==L+1 and hand[i][1]<hand[i][0]))
        key=(val,-off)
        if best is None or key>best[0]: best=(key,off)
    return best[1]>0
def rate(deck,hand_n,acts,dangers,w,n=1500):
    return sum(day2(deck,hand_n,acts,dangers,w) for _ in range(n))/n*100
for label,args in [("wie jetzt: 5 Karten, 3 Handlungen, 1 Gefahr 4, Arbeit 6",(two,5,3,[4],6)),
                   ("4 Handlungen",(two,5,4,[4],6)),
                   ("5 Handlungen (alle spielen)",(two,5,5,[4],6)),
                   ("2 Gefahren 3+3, 4 Handlungen",(two,5,4,[3,3],6)),
                   ("2 Gefahren 4+3, 5 Handlungen",(two,5,5,[4,3],6)),
                   ("1 Gefahr 6, 5 Handlungen, Arbeit 10",(two,5,5,[6],10))]:
    print(f"{rate(*args):4.0f}%  {label}")
