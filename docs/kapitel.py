"""Zwei Referenzwege ohne Feuer, Verletzungen und freiwillige Zusatzbauten."""
from collections import Counter

werte = dict(K=(2,1),T=(1,2),H=(2,2),F=(3,0),U=(1,1),I=(3,1),O=(1,1),S=(1,1))
# Gefahr, Nahrung A, Arbeit B, Rettung Z. Stern = Topf, Küche mit !, Tanz nur im Finale.
fruehling = [
 ((4,0,4,0),"HG KG TB TB"),
 ((5,2,0,2),"KG IG TA KZ"),
 ((0,0,6,2),"HB TB KZ"),
 ((6,3,0,0),"HG KG TA OA"),
 ((4,0,4,0),"KG KG TB TB"),
 ((5,0,0,4),"KG IG HZ KZ"),
 ((3,0,4,0),"IG TB TB"),
 ((8,0,0,2),"HG KG KG TZ")]
winter = [
 ((7,0,4,1),"UG HB TB FG SZ"),
 ((6,0,2,2),"HG KG IB KB! KZ"),
 ((7,4,0,0),"UG FG TA IA SA"),
 ((5,0,3,2),"UG KG KG OB HB! HZ"),
 ((5,0,3,1),"FG IG TB OB! OZ"),
 ((13,4,0,4),"KA KA* UG HA! HZ FG"),
 ((3,0,4,1),"IG TB KB OB SZ"),
 ((13,4,8,3),"KB UG SZ <> HB HA HZ FG FZ")]


def lauf(kalt):
    stapel = "HUFSTIOKK" if kalt else "KTHKTKTI"
    essen = 1
    for tag,(t,folge) in enumerate(winter if kalt else fruehling,1):
        if tag==4 and not kalt:
            stapel = "O"+stapel
        hand = Counter(stapel[:5])
        print(tag,stapel[:5],end=" ")
        stapel = stapel[5:]+stapel[:5]
        rest = list(t)
        ap,vor,belegt = 4,"",False
        frei = Counter()
        topf = kueche = kalt
        for schritt in folge.split():
            if schritt=="<>":
                assert vor=="S" and min(rest[2:])>0
                rest[2],rest[3] = rest[3],rest[2]
                continue
            p,z = schritt[:2]
            i = "GABZ".index(z)
            assert hand[p] and rest[i],schritt
            hand[p]-=1
            if "*" in schritt:
                assert topf and essen>=2 and p in "KT"
                topf=False
                essen-=2
            elif frei[p]:
                frei[p]-=1
            elif not (p=="U" and i==0):
                ap-=1
            assert ap>=0,schritt
            a = max(werte[p]) if i==3 else werte[p][int(i>0)]
            a *= (2 if vor=="H" else 1)*(2 if p=="F" and not i and belegt else 1)
            exakt = a==rest[i]
            if i==1:
                essen+=min(a,rest[i])
            rest[i]=max(0,rest[i]-a)
            if not i:
                belegt=True
                if not rest[i]:
                    essen+=1+3*(p=="I")
            if p=="O" and not rest[i]:
                ap+=1
            if "!" in schritt:
                assert kueche and i in (1,2) and not rest[i]
                kueche=False
                hand[p]+=1
                ap+=1
            if kalt and tag==8 and exakt:
                hand[p]+=1
                frei[p]+=1
            vor=p
        assert not any(rest),rest
        if tag in (4,7):
            essen-=len(stapel)
        assert essen>=0
        print(essen,ap)


if __name__=="__main__":
    lauf(False)
    lauf(True)
