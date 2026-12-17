from itertools import combinations
from functools import lru_cache

# Knecht, Tagelöhnerin, Hedda, Ilse, Falk, Bolko, Ottilie, Kuno (U)
cards = dict(K=(2,1), T=(1,2), H=(2,2), I=(3,1), F=(3,0),
             B=(4,4), O=(1,1), U=(1,1))
hands = list(combinations(sorted(cards),5))
boards = [(w, m, n) for w in (5,8) for m in (3,5) for n in (4,6)]
modes = ['Basis','Drei','Alle','Doppelt','Nachzug','Steg','Paar','Schwer']
results = {}

def test(board, mode):
    wolves, goal, need = board
    @lru_cache(None)
    def search(hand, acts, w, fish, m, food, double, repeat, draw):
        if not w and not m and food >= need:
            return frozenset(['ok'])
        if not hand or (not acts and ('U' not in hand or not w)):
            return frozenset()
        if food + fish + (4 if w else 0) < need:
            return frozenset()
        winners = set()
        for c in hand:
            k,a = cards[c]
            for j,r in enumerate((w,fish,m)):
                free = c == 'U' and j == 0
                if not r or (not acts and not free):
                    continue
                value = (k,a,max(k,a))[j] * (1+double)
                if c == 'F' and j == 0 and w < wolves:
                    value *= 2
                if mode == 'Paar' and j == 2:
                    value = 1
                # A zero play is legal in Godot (e.g. to set up Falk).
                left = [w,fish,m]
                left[j] = max(0,r-value)
                done = left[j] == 0
                turns = acts - (not free) + (done and c == 'O')
                stock = food + (min(fish,value) if j==1 else 0)
                if done and j == 0:
                    stock += 4 if c=='I' else 1
                if done and j == 2 and mode == 'Steg':
                    stock += min(fish,a)
                    left[1] = max(0,fish-a)
                rest = hand.replace(c,'')
                def success(h, rep):
                    if c == 'B':
                        return not left[0] and not left[2] and stock>=need
                    return bool(search(h,turns,*left,stock,c=='H',rep,''))
                if draw:
                    ok = all(success(''.join(sorted(rest+x)),False) for x in draw)
                else:
                    ok = success(rest,repeat) or (repeat and success(hand,False))
                if ok:
                    winners.add(c+str(j))
        return frozenset(winners)
    for h in (hands if mode!="Basis" else [h for size in (4,5,6) for h in combinations(sorted(cards),size)]):
        draw = ''.join(sorted(set(cards)-set(h))) if mode=='Nachzug' else ''
        n = {'Drei':3,'Alle':5}.get(mode,4)
        results[board,mode,''.join(h)] = search(''.join(h),n,wolves,4,
            2 if mode=='Paar' else goal+1 if mode=='Schwer' else goal,0,False,mode=='Doppelt',draw)
    search.cache_clear()

for b in boards:
    for mode in modes:
        test(b,mode)
for mode in modes:
    pairs = [(results[b,'Basis',''.join(h)],results[b,mode,''.join(h)])
             for b in boards for h in hands]
    print(mode, 'solved/unique/gained/lost/disjoint',
          sum(bool(y) for x,y in pairs),sum(len(y)==1 for x,y in pairs),
          sum(not x and bool(y) for x,y in pairs),
          sum(bool(x) and not y for x,y in pairs),
          sum(bool(x and y) and not x&y for x,y in pairs))
for b in boards:
    print(b,[sum(bool(results[b,m,''.join(h)]) for h in hands) for m in modes])

for size in (4,5,6):
    xs = [v for (b,m,h),v in results.items() if m=="Basis" and len(h)==size]
    print(size,len(xs),sum(map(bool,xs)),sum(len(v)==1 for v in xs))
for (b,m,h),y in results.items():
    if m=="Paar":
        x=results[b,'Basis',h]
        if x and y and not x&y: print('change',b,h,sorted(x),sorted(y))

for mode in ('Paar','Schwer'):
    pairs = [(results[b,'Basis',''.join(h)],results[b,mode,''.join(h)])
             for b in boards if b[1]==3 for h in hands]
    print(mode, 'only goal 3: gained/lost/common/disjoint',
          sum(not x and bool(y) for x,y in pairs),sum(bool(x) and not y for x,y in pairs),
          sum(bool(x and y) for x,y in pairs),sum(bool(x and y) and not x&y for x,y in pairs))

assert results[(8,3,6),'Basis','BHIOU']=={'O0','U0'}
assert results[(8,3,6),'Paar','BHIOU']=={'H0','U2'}
assert results[(8,3,6),'Basis','FHIKT'] and not results[(8,3,6),'Paar','FHIKT']
assert [sum(bool(results[b,m,''.join(h)]) for b in boards for h in hands)
        for m in modes] == [223,106,254,307,274,306,264,194]

# Separate early-game check: three basic people drawn from 3+3, plus two specials.
cards.update(k=(2,1),t=(1,2),X=(2,1),Y=(1,2))
hands = [tuple(sorted(base+pair)) for base in combinations('KkXTtY',3)
         for pair in combinations('HIFBOU',2)]
for b in [(5,3,4),(5,3,6)]:
    for mode in ('Start','Paar','Drei','Alle','Doppelt','Schwer'):
        test(b,mode)
        print('Start',b,mode,sum(bool(results[b,mode,''.join(h)]) for h in hands),len(hands))
print("Vergleich abgeschlossen.")
