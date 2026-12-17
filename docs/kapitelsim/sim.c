/* Handvoll · Kapitelsimulation aller vier Kapitel und des verbundenen Jahres (Papierregeln aus docs/KAPITEL.md und docs/KAPITEL_SOMMER_HERBST.md).
 * Eigenständiges, deterministisches Modell. Kein Godot-Code.
 * Bauen: gcc -O3 -march=native -o sim sim.c     Aufrufe: siehe main() und LIESMICH.md
 * Auslegungen unklarer Regeln stehen in docs/VERSUCH_KAPITEL.md, Abschnitt "Auslegungen". */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>

enum { K, T, H, I, O, U, F, S, NT };
static const char TL[] = "KTHIOUFS";
static const int KA[NT] = {2, 1, 2, 3, 1, 1, 3, 1};
static const int AR[NT] = {1, 2, 2, 1, 1, 1, 0, 1};
static const int KEEP[NT] = {2, 2, 8, 7, 5, 4, 8, 5}; /* wen der Bot bei freier Wundenwahl zuletzt trifft */
enum { G, A, B, Z };
static const char ZL[] = "GABZ";
enum { H_KUECHE, H_TOPF, H_GERB, H_FAEHR, H_MUEHLE, H_LEHR, H_SPEICHER, H_BRUNNEN, H_SCHUPPEN, H_TANZ, NHAUS };
static const char *HN[NHAUS] = {"Kueche", "Topf", "Gerberei", "Faehrhaus", "Muehle", "Lehrfeuer", "Speicher", "Brunnen", "Faehrschuppen", "Tanzboden"};
#define HB(x) (1u << (x))

/* Gewinne und Vorräte. got = je erreicht, have = noch verfügbar. */
enum { F_RAD, F_LEINE, F_FAEHRHAUS, F_FAEHRFRAU, F_SAAT, F_HAENDLER, F_LAGER, F_HAUPTMANN, F_KARREN,
       F_EIS, F_BOTE, F_MARKT, F_GUTSCHEIN, F_HEIMWEG, F_HEILERIN, F_HOF, F_NACHBARN, F_EXTRA, F_UMWEG,
       F_BRUECKE, F_GLOCKE, F_HEER, F_STEG, F_REISENDE, F_HEIMKEHR,
       F_BRUNNEN_LEER, F_SPEICHER_LEER, F_MUEHLE_LEER, F_SCHUPPEN_LEER, F_FEST_LEER, F_SCHEUNE,
       /* Sommer */ F_ZOLL, F_SAEGEDACH, F_SAEGE, F_LINIE, F_KARAWANE, F_SBRUECKE, F_TRECK, F_RITTER1, F_RITTER2,
       /* Herbst */ F_SAATERNTE, F_KRANKB, F_HEILHAUS, F_KRAEUTER, F_GESTRANDET, F_DEICH1, F_DEICHMUEHLE, F_STADT, F_BELAGERUNG, F_TOR, F_NACHBARN2, NFLAG };
#define FL(x) (1ull << (x))
static const char *FN[NFLAG] = {"Rad", "Leine", "Faehrhaus", "Faehrfrau", "Saat", "Haendler", "Lager", "Hauptmann", "Karren",
    "Eis", "Bote", "Markt", "Gutschein", "Heimweg", "Heilerin", "Hof", "Nachbarn", "Zusatzhandlung", "Umweg",
    "Bruecke", "Glocke", "Heer", "Steg", "Reisende", "Heimkehr", "", "", "", "", "", "",
    "Zollfrau", "Saegedach", "Saegewerk", "Versorgungslinie", "Karawane", "Bruecke", "Treck", "Ritter am Weg", "Ritter am Speicher",
    "Saaternte", "Dorfbrunnen", "Heilhaus", "Kraeuterfrau", "Gestrandete", "Deich Nacht 1", "Deichmuehle", "Stadtfreund", "Belagerung", "Tor", "Nachbarn"};

static int HV_ACT = 4, HV_GMUL = 100, HV_OHNEFEUER = 0, HV_MEHR = 0, GMULFEST = 0, GFRUEH = 1, JAHRREGEL = 0;
/* Entwurfsvarianten: Niederlagenschwelle, wachsende Wunden, schwärende Wunden, Sentas Griff, Ilses Lohn, Falks Kampf */
/* Grundstellung seit 16.12.2026 (Zusage zu ENTWURF_DRUCK.md): Hälfte-Regel, wachsende Wunden, Senta schiebt, Ilse 2, Ottilie 2.
   Der ursprüngliche Entwurf aus KAPITEL.md: HV_MIN=4 HV_SKAL=0 HV_SENTA=0 HV_ILSE=3 HV_OTTI=1 */
static int HV_MIN = 0, HV_SKAL = 4, HV_FAUL = 0, HV_SENTA = 2, HV_ILSE = 2, HV_FALK = 3, HV_LAGER = 2, HV_OTTI = 3;
/* Zugesagt am 16.12.2026 (VERSUCH_SOMMER_HERBST.md): Lager 2 Essen, Senta schiebt 3, Küche nur Rückkehr (2), Gerberei als Felle für morgen (2).
   Erstes Spielblatt: HV_LAGER=0 HV_KUECHE=0 HV_GERB=0 */
static int HV_SCHIEB = 3, HV_KUECHE = 2, HV_GERB = 2, JAHR = 0, HV_ERSATZ = 0;
/* Entwurfsrunde Zuzug: Besondere essen mehr, verwundete Einfache arbeiten weiter, jedes Haus braucht einen Einfachen */
/* Zugesagt am 16.12.2026 (ENTWURF_ZUZUG.md): kein Ersetzen beim Zuzug, Unterhalt: die ersten drei Besonderen essen normal, jeder weitere für zwei */
static int HV_BESESSEN = 2, HV_ZAEH = 0, HV_HAUSKNECHT = 0, HV_BESAB = 3;
/* Runde Bauten: Unterhalt nur an einer Mahlzeit (7), geschenktes Haus nach dem Frühling, zufällige Bauten an jedem Kapitelwechsel */
static int HV_BESMAHL = 0, HV_GABE = 0, HV_MARKT = 0, MAHLTAG = 0;
/* Zugesagt am 16.12.2026 (ENTWURF_BAUTEN.md): Markt an jedem Kapitelwechsel (Haus oder Mensch), Deichmühle eine Portion.
   HV_HEIL: 1 Heilhaus heilt an Mahlzeitabenden, 2 jeden Abend eine verwundete ungespielte Handkarte. HV_LEHR: 0 Ilses Lohn, 1 doppelter erster Einsatz. */
/* Gründungsproben: Ilses und Kunos Kampf, Ottilies Kampf, Scheune hält jede Karte (1). SCHEUNE_NUR_FRUEHLING=1 stellt einen Fehler wieder her, der bis 629ce98 im Jahr steckte. */
/* Grundstellung seit der Gründungsrunde (Zahlen, 16.12.2026): Ilse 2/1, Kuno 2/1, Ottilie 2/2, Scheune als zweiter Feuerplatz (2) */
/* Proben vom 17.12.2026 (ENTWURF_FUENF_PUNKTE.md). Alle 0 oder Grundwert = heutiger Stand.
   HV_WALD: Gefahr auf dem Waldweg (Winter Tag 6). HV_SLEER 1: Senta muss einen Punkt stehen lassen, 2: ein leergeschobenes Ziel gibt keinen Lohn.
   HV_SGEF 1: Gefahr ist vom Schieben ausgenommen. HV_SEIGEN 1: sie schiebt nur von dem Ziel weg, an dem sie gerade war.
   HV_OTTIF 1: auch der naechste Abschluss nach ihr erstattet, 2: kostenlos an einem Ziel, an dem heute schon jemand war, 3: kostenlos auf Arbeit.
   HV_SCHN: so oft je Kapitel haelt die Scheune eine Karte. HV_WEBK, HV_SCHMT: Webstube nur fuer Knechte, Schmiede nur fuer Tageloehnerinnen.
   HV_BACKEX: Backhaus nur bei genauem Abschluss. HV_WACHTAB: Wachturm wirkt erst ab dieser Gefahr. */
/* HV_SCHMT 2: Schmiede nur für Knechte. HV_SCHMT 3: Schmiede gibt dem ersten Einsatz des Tages auf eine Gefahr zwei mehr (jeder Mensch), 4: einen mehr. HV_BACKEX 2: Backhaus nur, wenn die Gefahr schon geschlossen ist, 3: nur beim ersten Einsatz des Tages. HV_KAP 1: Kapelle wirkt nur, solange niemand gestorben ist. */
/* Grundstellung seit der Zusage vom 17.12.2026 (ENTWURF_FUENF_PUNKTE.md): Senta lässt einen Punkt stehen, Ottilie 2/3 und kostenlos an besuchten Zielen,
   Scheune jeden Abend, Vorhut 14, Waldweg 11, Webstube nur Knechte, Schmiede +1 auf den ersten Gefahreneinsatz, Backhaus nur nach der Gefahr, Wachturm ab 8,
   Gefahren im Jahr ab dem Sommer weiter x1,3 (x1,4 war mit den gedaempften Bauten zu hart: 56 %). HV_STAND=1612 stellt den Stand davor wieder her. */
static int HV_KAP = 0, HV_VORHUT = 14, HV_WALD = 11, HV_SLEER = 1, HV_SGEF = 0, HV_SEIGEN = 0, HV_OTTIF = 2, HV_SCHN = 99, HV_WEBK = 1, HV_SCHMT = 4, HV_BACKEX = 2, HV_WACHTAB = 8, JMUL = 130;
static int HV_ILSEK = 2, HV_KUNOK = 2, HV_OTTIK = 2, HV_SCHEUNE = 2, SCHEUNE_NUR_FRUEHLING = 0;
static int HV_MUEHLE = 1, HV_HEIL = 3, HV_LEHR = 1, HV_GABE2 = 0, HV_NEU = 1, MARKTAN = 0;   /* HV_HEIL 3: mit Heilhaus arbeiten verwundete Einfache weiter */
enum { N_WACHT, N_BACK, N_SCHMIEDE, N_WEB, N_TURM, N_BAD, N_RAEUCHER, N_HERBERGE, N_KAPELLE, N_STALL, NNEU };
static const char *NN[NNEU] = {"Wachturm", "Backhaus", "Schmiede", "Webstube", "Glockenturm", "Badehaus", "Raeucherkammer", "Herberge", "Kapelle", "Stall"};   /* HV_BESAB: so viele Besondere essen normal, erst weitere essen mehr */   /* HV_ERSATZ: Essen, das ein ersetzter Einfacher mitnimmt */
static void stand_1612(void);
static void alter_entwurf(void) { HV_MIN = 4; HV_SKAL = 0; HV_SENTA = 0; HV_ILSE = 3; HV_OTTI = 1; HV_LAGER = 0; HV_KUECHE = 0; HV_GERB = 0; HV_BESESSEN = 1; HV_LEHR = 0; HV_HEIL = 1; HV_MUEHLE = 2; HV_ILSEK = 3; HV_KUNOK = 1; HV_OTTIK = 1; HV_SCHEUNE = 0; }   /* Stellschrauben für Gegenproben, über Umgebungsvariablen */

typedef struct {
    double wound, dead, hunger, inc, food, foodend, gainmul, fire, optfest;
    int saat_behalten;
    const char *name;
} Plan;
static const Plan PLAENE[] = {
    {30, 80, 40, 1.0, 4.0, 2.0, 0.5, 3, 14, 0, "Versorgung"},
    {20, 60, 25, 2.5, 1.5, 1.0, 1.5, 3, 14, 1, "Baugewinn"},
    {60, 150, 50, 2.0, 2.0, 1.0, 0.8, 8, 14, 1, "Schonung"},
};
#define NPLAN 3
static const double GAINV[NFLAG] = {8, 8, 25, 12, 12, 15, 3, 30, 15,
    8, 6, 6, 6, 4, 12, 4, 4, 10, 10, 10, 6, 30, 15, 20, 8, 0, 0, 0, 0, 0, 0,
    6, 6, 18, 8, 25, 12, 6, 20, 15,
    0, 5, 18, 8, 10, 6, 20, 10, 25, 12, 10};

typedef struct {
    int ch, day, food, n, way, drawmode, noauto;
    int8_t type[12], wound[12];           /* wound 2 = tot */
    int8_t deck[12], nd, disc[12], nx, fire, held, lehr, muehle, fell;
    uint32_t besitz, neu; int8_t bad, turm, schn;
    uint32_t houses;
    uint64_t got, have;
    uint64_t rng;
} Chap;

typedef struct {
    int limit, wd, wh, deaths, fires, fire_wund, fire_bes, fire_einf, plays, maxkette, festtag, lostday, schuppen;
    int foodmeal[2], minfood;
    int hposs[NHAUS], hused[NHAUS];
    uint64_t loghash, dayhash[8];
} Stat;

typedef struct {
    int8_t rest[4], init[4], spoiled[4];
    int8_t afood, bdone, act, food, nh;
    int8_t hand[6];
    uint8_t inhand[6], band[6], played[6], lehrab[6];
    int8_t help[4][6], nhelp[4];
    uint8_t hedda, kit, pot, ferry, gerb, swap, fest, plays, gplays, fristdone, lastS, ilse, byfood, frist, limit, started, saege, fell, turm, lastT, vor, bes[4], schm;
    uint64_t have;
} Day;

enum { A_PLAY, A_RAD, A_SAAT, A_PAY, A_EXTRA, A_FEST, A_SWAP };
typedef struct { uint8_t kind, hi, tgt, pay, gerb, ferry, kit, s1, s2; } Act;
enum { FR_NONE, FR_WEHR, FR_HAENDLER, FR_TREIBER, FR_PLUEND };

static uint64_t rnd(uint64_t *s) {
    uint64_t z = (*s += 0x9E3779B97F4A7C15ull);
    z = (z ^ (z >> 30)) * 0xBF58476D1CE4E5B9ull;
    z = (z ^ (z >> 27)) * 0x94D049BB133111EBull;
    return z ^ (z >> 31);
}
static int alive(const Chap *c, int p) { return c->wound[p] < 2; }
static int living(const Chap *c) { int k = 0; for (int p = 0; p < c->n; p++) k += alive(c, p); return k; }
static int healthy(const Chap *c) { int k = 0; for (int p = 0; p < c->n; p++) k += c->wound[p] == 0; return k; }
static int basic(int ty) { return ty == K || ty == T; }
static int portionen(const Chap *c) { int k = 0, b = 0, mehr = HV_BESMAHL && MAHLTAG && MAHLTAG != HV_BESMAHL ? 1 : HV_BESESSEN;
    for (int p = 0; p < c->n; p++) if (alive(c, p)) k += basic(c->type[p]) ? 1 : (++b > HV_BESAB + ((c->neu >> N_HERBERGE) & 1) ? mehr : 1);
    return k;
}

static void row(const Chap *c, int day, int8_t r[4]) {
    static const int8_t SP[8][4] = {{4,0,4,0},{5,2,0,2},{0,0,6,2},{6,3,0,0},{4,0,4,0},{5,0,0,4},{3,0,4,0},{8,0,0,2}};
    static const int8_t WI[8][4] = {{7,0,4,1},{6,0,2,2},{7,4,0,0},{5,0,3,2},{5,0,3,1},{13,4,0,4},{3,0,4,1},{13,4,8,3}};
    static const int8_t SO[8][4] = {{5,3,0,2},{4,0,6,0},{0,2,7,2},{3,8,0,0},{7,0,0,4},{4,0,5,4},{5,3,4,0},{10,0,0,6}};
    static const int8_t HE[8][4] = {{4,4,0,0},{0,0,5,3},{0,3,4,3},{6,3,0,2},{5,0,5,0},{4,0,5,3},{0,4,3,0},{14,0,8,3}};
    memcpy(r, (c->ch == 0 ? SP : c->ch == 1 ? WI : c->ch == 2 ? SO : HE)[day - 1], 4);
    /* Im verbundenen Jahr sind die Gefahren ab dem Sommer um drei Zehntel größer (Zahl vom 16.12.2026, ENTWURF_GRUENDUNG.md; davor ein Fünftel). HV_GMUL setzt einen festen Wert für alle Kapitel, HV_GFRUEH=0 nimmt den Frühling aus. */
    { int mul = GMULFEST ? ((c->ch == 0 && GFRUEH == 0) ? 100 : HV_GMUL) : (JAHRREGEL && c->ch != 0 ? JMUL : 100); r[G] = (r[G] * mul + 50) / 100; }
    if (c->ch == 0) {
        if (day == 3 && !(c->got & FL(F_LEINE))) r[B] += 2;
        if (day == 4 && c->way) { r[G] = 4; r[A] = 5; }
    } else if (c->ch == 1) {
        if (day == 2 && !(c->got & FL(F_EIS))) r[B] += 2;
        if (day == 6 && !c->way && HV_VORHUT) r[G] = HV_VORHUT;           /* Probe: fester Wert für die steile Vorhut */
        if (day == 6 && c->way) { r[G] = HV_WALD; r[A] = 2; r[B] = 5; r[Z] = 0; }
        if (day == 7 && !(c->got & FL(F_UMWEG))) r[B] += 2;
        if (day == 8 && !(c->got & FL(F_BRUECKE))) r[G] += 3;
    } else if (c->ch == 2) {
        if (day == 3 && !(c->got & FL(F_SAEGEDACH))) r[B] += 2;
        if (day == 5 && c->way) { r[G] = 4; r[A] = 4; r[B] = 3; r[Z] = 0; }
        if (day == 8 && (c->got & FL(F_SBRUECKE))) r[G] -= 3;
    } else {
        if (day == 3 && !(c->got & FL(F_KRANKB))) r[B] += 2;
        if (day == 5 && c->way) { r[G] = 4; r[A] = 4; r[B] = 0; r[Z] = 0; }
        if (day == 6 && !c->way && !(c->got & FL(F_DEICH1))) r[B] += 3;
        if (day == 6 && c->way) r[B] = 5;
        if (day == 8 && (c->got & FL(F_STADT))) r[G] -= 3;
    }
}

/* Art eines Ziels an diesem Tag. Sommer Tag 6: Z ist die andere Brückenseite (Arbeit). Sommer Tag 8: Z ist die zweite Rittergruppe (Gefahr). */
static int art(const Chap *c, int t) {
    if (c->ch == 2 && c->day == 6 && t == Z) return B;
    if (c->ch == 2 && c->day == 8 && t == Z) return G;
    return t;
}

/* ---------- Morgen ---------- */
static int GOLD = 0, GMISCH = 0; static int8_t GMORD[12]; static int GMN = 0;   /* Vergleichsläufe für den Godot-Kern (Modus gold) */
static void shuffle_in(Chap *c) {
    for (int i = c->nx - 1; i > 0; i--) { int j = rnd(&c->rng) % (i + 1); int8_t t = c->disc[i]; c->disc[i] = c->disc[j]; c->disc[j] = t; }
    if (GOLD) { GMISCH = 1; GMN = c->nx; memcpy(GMORD, c->disc, c->nx); }
    memcpy(c->deck + c->nd, c->disc, c->nx); c->nd += c->nx; c->nx = 0;
}
static void morning(Chap *c, Day *d) {
    memset(d, 0, sizeof *d);
    row(c, c->day, d->rest);
    if (c->muehle && d->rest[B] > 0) { int m = c->muehle < d->rest[B] ? c->muehle : d->rest[B]; d->rest[B] -= m; c->muehle = 0; }
    if ((c->neu & HB(N_WACHT)) && d->rest[G] > 1 && d->rest[G] >= HV_WACHTAB) d->rest[G]--;                 /* Wachturm */
    if (c->fell && d->rest[G] > 1) { int m = c->fell < d->rest[G] - 1 ? c->fell : d->rest[G] - 1; d->rest[G] -= m; }   /* Felle von gestern: die Gefahr beginnt kleiner */
    c->fell = 0;
    memcpy(d->init, d->rest, 4);
    row(c, c->day, d->init); /* gedruckter Anfangswert für die Essensgrenze auf A */
    d->act = (JAHR && c->ch == 0) ? 3 : HV_ACT; d->food = c->food; d->have = c->have;
    if (c->fire >= 0 && alive(c, c->fire)) d->hand[d->nh++] = c->fire;
    if (c->held >= 0 && alive(c, c->held)) d->hand[d->nh++] = c->held;
    int voll = 5;
    if ((c->neu & HB(N_STALL)) && (c->day == 4 || c->day == 7)) voll = 6;       /* Stall: an Mahlzeittagen eine Karte mehr */
    if (c->have & FL(F_ZOLL)) { voll = 6; c->have &= ~FL(F_ZOLL); d->have = c->have; }   /* Leihgabe der Zollfrau: eine Karte mehr */
    while (d->nh < voll) {
        if (!c->nd) { if (!c->nx) break; shuffle_in(c); }
        d->hand[d->nh++] = c->deck[0];
        memmove(c->deck, c->deck + 1, --c->nd);
    }
    for (int i = 0; i < d->nh; i++) { d->inhand[i] = 1; d->lehrab[i] = (d->hand[i] == c->lehr); if (d->hand[i] == c->bad) d->band[i] = 1; }
    d->turm = c->turm;
    c->fire = c->held = c->lehr = c->bad = -1;
    d->limit = 2;
    if (c->ch == 0 && c->day == 4 && c->way) d->frist = FR_WEHR;
    if (c->ch == 0 && c->day == 6) d->frist = FR_HAENDLER;
    if (c->ch == 2 && c->day == 1) d->frist = FR_PLUEND;
    if (c->ch == 1 && c->day == 3) { d->frist = FR_TREIBER; if (d->have & FL(F_BOTE)) { d->limit = 3; d->have &= ~FL(F_BOTE); } }
}

/* ---------- ein Schritt am Tisch ---------- */
static void feed(Day *d, int done) { int g = d->init[A] - d->afood; if (g > done) g = done; if (g < 0) g = 0; d->food += g; d->afood += g; }
static int8_t SPOSS[NHAUS];
#define AV_GERB 1
#define AV_FERRY 2
#define AV_KIT 4
static int apply(const Chap *c, Day *d, Act a, int *avail) {
    int av = 0;
    if (a.kind != A_SWAP) d->lastS = d->lastT = 0;
    switch (a.kind) {
    case A_FEST:
        if (!(c->houses & HB(H_TANZ)) || (d->have & FL(F_FEST_LEER)) || d->started || d->fest) return 0;
        d->fest = 1; d->have |= FL(F_FEST_LEER); return 1;
    case A_RAD:
        if (!(d->have & FL(F_RAD)) || d->rest[B] <= 0) return 0;
        { int m = d->rest[B] < 2 ? d->rest[B] : 2; d->rest[B] -= m; d->bdone += m; d->have &= ~FL(F_RAD); } return 1;
    case A_SAAT:
        if (c->ch != 0 || c->day != 7 || !(d->have & FL(F_SAAT)) || d->rest[B] <= 0) return 0;
        { int m = d->rest[B] < 2 ? d->rest[B] : 2; d->rest[B] -= m; d->bdone += m; d->have &= ~FL(F_SAAT); } return 1;
    case A_PAY:
        if (c->ch != 0 || c->day != 8 || d->rest[G] <= 0 || d->food <= 0) return 0;
        d->food--; if (--d->rest[G] == 0) d->byfood = 1; return 1;
    case A_EXTRA:
        if (d->turm && !d->act) { d->act = 1; d->turm = 0; return 1; }           /* Glockenturm: einmal je Kapitel */
        if (c->ch == 0 || (c->ch == 1 && c->day != 6 && c->day != 7) || !(d->have & FL(F_EXTRA)) || d->act) return 0;
        d->act = 1; d->have &= ~FL(F_EXTRA); return 1;
    case A_SWAP:
        if (!d->lastS || d->swap || a.s1 == a.s2 || d->rest[a.s1] <= 0 || d->rest[a.s2] <= 0) return 0;
        if (HV_SENTA == 1 && (a.s1 == G || a.s2 == G)) return 0;                       /* Gefahr ist vom Tausch ausgenommen */
        if (HV_SENTA == 3 && abs(d->rest[a.s1] - d->rest[a.s2]) > 3) return 0;          /* nur ähnlich große Reste */
        if (HV_SENTA == 2) {
            if (HV_SGEF && (art(c, a.s1) == G || art(c, a.s2) == G)) return 0;
            if (HV_SEIGEN && a.s1 != d->lastT) return 0;
            int cap = d->rest[a.s1] - (HV_SLEER == 1), m = cap < HV_SCHIEB ? cap : HV_SCHIEB; if (m <= 0) return 0;
            d->rest[a.s1] -= m; d->rest[a.s2] += m; d->swap = 1; d->lastS = d->lastT = 0;
            if (HV_SLEER == 2 && d->rest[a.s1] == 0) d->spoiled[a.s1] = 1;
            return 1; }   /* HV_SCHIEB Punkte von s1 nach s2 schieben */
        { int8_t t = d->rest[a.s1]; d->rest[a.s1] = d->rest[a.s2]; d->rest[a.s2] = t; d->swap = 1; d->lastS = 0; } return 1;
    }
    int i = a.hi, t = a.tgt;
    if (i >= d->nh || !d->inhand[i]) return 0;
    int p = d->hand[i], ty = c->type[p];
    if ((c->wound[p] && !((HV_ZAEH || (HV_HEIL == 3 && (d->have & FL(F_HEILHAUS)))) && basic(ty))) || d->rest[t] <= 0) return 0;
    int ka = ty == F ? HV_FALK : ty == I ? HV_ILSEK : ty == U ? HV_KUNOK : ty == O ? HV_OTTIK : KA[ty], ar = ty == O ? HV_OTTI : AR[ty];
    if (basic(ty)) { if (!HV_SCHMT || (HV_SCHMT < 3 && ty == (HV_SCHMT == 2 ? K : T))) ka += (c->neu >> N_SCHMIEDE) & 1; if (!HV_WEBK || ty == K) ar += (c->neu >> N_WEB) & 1; }
    int k = art(c, t);
    int v = k == G ? ka : k == Z ? (ka > ar ? ka : ar) : ar;
    if (!v) return 0;
    int frei = d->band[i] || (ty == U && k == G) || (ty == O && HV_OTTIF == 2 && d->bes[t]) || (ty == O && HV_OTTIF == 3 && (k == A || k == B));
    if (frei) { if (a.pay) return 0; d->band[i] = 0; }
    else if (a.pay == 1) {
        if (!(c->houses & HB(H_TOPF)) || d->pot || !basic(ty) || d->played[i] || d->food < 2) return 0;
        d->food -= 2; d->pot = 1;
    } else if (a.pay == 2) {
        if (c->ch != 1 || c->day != 8 || !(d->have & FL(F_GLOCKE)) || !basic(ty)) return 0;
        d->have &= ~FL(F_GLOCKE);
    } else { if (d->act < 1) return 0; d->act--; }
    if (!frei && a.pay == 0 && (c->houses & HB(H_TOPF)) && !d->pot && basic(ty) && !d->played[i] && d->food >= 2) SPOSS[H_TOPF] = 1;
    if (d->hedda) v *= 2;
    d->hedda = 0;
    if (HV_LEHR == 1 && d->lehrab[i]) v *= 2;
    if (ty == F && k == G && d->nhelp[t]) v *= 2;
    if ((k == A || k == B) && (d->have & FL(F_SAEGE)) && !d->saege) { v += 2; d->saege = 1; }          /* Sägewerk: erster Einsatz auf Arbeit zählt zwei mehr */
    if (HV_SCHMT >= 3 && k == G && (c->neu & HB(N_SCHMIEDE)) && !d->schm) { v += HV_SCHMT == 3 ? 2 : 1; d->schm = 1; }   /* Probe: Schmiede wie das Sägewerk, erster Einsatz auf eine Gefahr zählt zwei mehr */
    int before = d->rest[t], exact = v == before, done = v < before ? v : before;
    d->rest[t] -= done;
    if (t == A) feed(d, done);
    if (t == B) d->bdone += done;
    int wundziel = k == G || (t == B && c->ch == 1 && c->day == 8) || (t == Z && c->ch == 3 && c->day == 2);
    if (wundziel) { int da = 0; for (int k = 0; k < d->nhelp[t]; k++) da |= d->help[t][k] == i; if (!da) d->help[t][d->nhelp[t]++] = i; }
    int closed = d->rest[t] == 0;
    if (k == G && closed) { d->food += 1 + ((c->neu >> N_RAEUCHER) & 1); if (ty == I || (d->lehrab[i] && !HV_LEHR)) d->food += HV_ILSE; }
    if (t == A && closed && (c->neu & HB(N_BACK)) && (!HV_BACKEX || (HV_BACKEX == 1 && exact) || (HV_BACKEX == 2 && d->rest[G] == 0) || (HV_BACKEX == 3 && !d->started))) d->food += 1;              /* Backhaus */
    if (ty == O && closed && HV_OTTIF < 2) d->act++;
    if (HV_OTTIF == 1) { if (d->vor && closed && ty != O) d->act++; d->vor = (ty == O && !closed); }
    if (HV_OTTIF == 2) d->bes[t] = 1;
    if (ty == H) d->hedda = 1;
    if (ty == I) d->ilse = 1;
    if ((c->houses & HB(H_GERB)) && t == G && closed && v > before && !d->gerb && (HV_GERB || (d->rest[Z] > 0 && art(c, Z) == Z))) {
        av |= AV_GERB; SPOSS[H_GERB] = 1;
        if (a.gerb) { int o = v - before; d->gerb = 1;
            if (HV_GERB == 1) d->food += o < 2 ? o : 2;
            else if (HV_GERB == 2) d->fell = o < 3 ? o : 3;
            else { if (o > d->rest[Z]) o = d->rest[Z]; d->rest[Z] -= o; } }
    } else if (a.gerb) return 0;
    int ret = 0;
    int arbeit = k == A || k == B;
    if (arbeit && closed && !d->ferry && (c->houses & HB(H_FAEHR))) {
        d->ferry = 1; int o = -1;
        for (int z = 1; z < 4; z++) if (z != t && d->rest[z] > 0 && (art(c, z) == A || art(c, z) == B)) { o = z; break; }
        if (o >= 0 && ar > 0) {
            av |= AV_FERRY; SPOSS[H_FAEHR] = 1;
            if (a.ferry) { int w = ar < d->rest[o] ? ar : d->rest[o]; d->rest[o] -= w; if (o == A) feed(d, w); else d->bdone += w; }
        } else if (a.ferry) return 0;
    } else if (a.ferry) return 0;
    if (arbeit && closed && !d->kit && (c->houses & HB(H_KUECHE))) {
        d->kit = 1; av |= AV_KIT; SPOSS[H_KUECHE] = 1;
        if (a.kit) { if (HV_KUECHE != 1) ret = 1; if (HV_KUECHE != 2) d->act++; }
    } else if (a.kit) return 0;
    if (d->fest && exact) { ret = 1; d->band[i] = 1; }
    d->inhand[i] = ret; d->played[i] = 1; d->lehrab[i] = 0;
    d->started = 1;
    if (d->frist && !d->fristdone) { d->plays++; if (t == G) d->gplays++; }
    d->lastS = (ty == S && !d->swap); d->lastT = d->lastS ? t : 0;
    if (d->frist && !d->fristdone && d->plays == d->limit) {
        d->fristdone = 1;
        if (d->frist == FR_WEHR && d->rest[G] > 0 && d->rest[A] > 0) { d->rest[A] = 0; d->spoiled[A] = 1; }
        if (d->frist == FR_HAENDLER && d->rest[G] > 0 && d->rest[Z] > 0) { d->rest[Z] = 0; d->spoiled[Z] = 1; }
        if (d->frist == FR_TREIBER && d->rest[G] > 0 && d->gplays < d->plays && d->rest[A] > 0) { d->rest[A] = 0; d->spoiled[A] = 1; }
        if (d->frist == FR_PLUEND && d->rest[G] > 0) d->food -= d->food < 2 ? d->food : 2;
    }
    if (avail) *avail = av;
    /* Kanonische Form: was den weiteren Verlauf nicht mehr beeinflusst, wird gelöscht */
    for (int z = 0; z < 4; z++) if (d->rest[z] == 0 && d->nhelp[z]) { d->nhelp[z] = 0; memset(d->help[z], 0, sizeof d->help[z]); }
    if (!(c->houses & HB(H_MUEHLE)) || (d->have & FL(F_MUEHLE_LEER))) d->bdone = 0; else if (d->bdone > 2) d->bdone = 2;
    if (d->rest[A] == 0 && !(c->ch == 1 && c->day == 8)) d->afood = 0;
    if (!(c->houses & HB(H_LEHR))) d->ilse = 0;
    if (d->fristdone) d->plays = d->gplays = 0;
    for (int z = 0; z < 4; z++) if (d->rest[z] == 0) d->bes[z] = 0;
    return 1;
}

/* ---------- Abend ---------- */
static int done_t(const Day *d, int t) { return d->init[t] > 0 && d->rest[t] == 0 && !d->spoiled[t]; }
static int open_t(const Day *d, int t) { return d->rest[t] > 0; }
static void gain(Chap *c, int f) { c->got |= FL(f); c->have |= FL(f); }

static void hurt(Chap *c, int p, Stat *st, int hunger) {
    c->wound[p]++;
    if (st) { if (hunger) st->wh++; else st->wd++; if (c->wound[p] == 2) st->deaths++; }
}
/* freie Wahl: gesunde Einfache zuerst, solange genug Gesunde bleiben; sonst Verwundete opfern */
static int pick(const Chap *c, const uint8_t *elig) {
    int best = -1, bv = 1 << 30, hl = healthy(c);
    for (int p = 0; p < c->n; p++) if (elig[p] && alive(c, p)) {
        int v = KEEP[c->type[p]] * 4 + p % 4;
        if (c->wound[p] == 0) v += hl >= (HV_MIN ? HV_MIN : (c->n + 1) / 2) + 2 ? 0 : 200; else v += 100;
        if (v < bv) { bv = v; best = p; }
    }
    return best;
}
static int SCHUTZ2 = -1;   /* zweiter geschützter Platz (Scheune als zweiter Feuerplatz) */
static void wounds_at(Chap *c, const Day *d, int t, int cnt, int fire, Stat *st) {
    uint8_t hit[12] = {0}, elig[12];
    for (int k = 0; k < d->nhelp[t] && cnt; k++) {           /* Kuno fängt eine Wunde ab */
        int p = d->hand[d->help[t][k]];
        if (c->type[p] == U && t == G && c->wound[p] == 0) { cnt--; hit[p] = 1; break; }
    }
    for (int k = 0; k < d->nhelp[t] && cnt; k++) {
        int p = d->hand[d->help[t][k]];
        if (p == fire || p == SCHUTZ2 || hit[p] || !alive(c, p)) continue;
        hurt(c, p, st, 0); hit[p] = 1; cnt--;
    }
    while (cnt) {
        int any = 0;
        memset(elig, 0, sizeof elig);
        for (int i = 0; i < d->nh; i++) { int p = d->hand[i]; if (p != fire && p != SCHUTZ2 && !hit[p] && alive(c, p)) elig[p] = 1, any = 1; }
        if (!any) {
            int rest = 0; for (int i = 0; i < d->nh; i++) { int p = d->hand[i]; if (p != fire && p != SCHUTZ2 && alive(c, p)) rest = 1; }
            if (!rest) return;
            for (int i = 0; i < d->nh; i++) hit[(int)d->hand[i]] = 0;
            continue;
        }
        int p = pick(c, elig); hurt(c, p, st, 0); hit[p] = 1; cnt--;
    }
}
static void heal_one(Chap *c, int skip) {
    int best = -1, bv = -1;
    for (int p = 0; p < c->n; p++) if (c->wound[p] == 1 && p != skip && KEEP[c->type[p]] > bv) { bv = KEEP[c->type[p]]; best = p; }
    if (best >= 0) c->wound[best] = 0;
}
static int wounded(const Chap *c) { int k = 0; for (int p = 0; p < c->n; p++) k += c->wound[p] == 1; return k; }

/* fire und held sind Handplätze oder -1. Liefert 1, wenn das Dorf den Abend übersteht. */
static int evening(Chap *c, const Day *d, int fi, int he, const Plan *pl, Stat *st) {
    int fire = fi >= 0 ? d->hand[fi] : -1, held = he >= 0 ? d->hand[he] : -1, day = c->day;
    c->food = d->food; c->have = d->have; c->fell = d->fell;
    if (fire >= 0) {
        int warwund = c->wound[fire] == 1;
        if (st) { st->fires++; if (warwund) st->fire_wund++; else if (basic(c->type[fire])) st->fire_einf++; else st->fire_bes++; }
        if (!(c->ch == 3 && day == 4)) c->wound[fire] = 0;      /* erster Frost: das Feuer heilt heute nicht */
        if ((c->houses & HB(H_LEHR)) && (d->ilse || HV_LEHR) && basic(c->type[fire]) && !warwund) { c->lehr = fire; if (st) st->hused[H_LEHR]++; }
        if (c->neu & HB(N_BAD)) c->bad = fire;                                  /* Badehaus: wer am Feuer saß, ist morgen kostenlos */
    }
    c->turm = d->turm;
    if (held >= 0 && --c->schn <= 0) c->have &= ~FL(F_SCHEUNE);
    if (held >= 0 && HV_SCHEUNE == 2 && !(c->ch == 3 && day == 4)) c->wound[held] = 0;
    if (HV_HEIL == 2 && (c->have & FL(F_HEILHAUS))) {                            /* Heilhaus neu: jeden Abend heilt eine ungespielte Handkarte */
        int best = -1; for (int i = 0; i < d->nh; i++) { int p = d->hand[i]; if (p != fire && d->inhand[i] && !d->played[i] && c->wound[p] == 1 && (best < 0 || KEEP[c->type[p]] > KEEP[c->type[best]])) best = p; }
        if (best >= 0) c->wound[best] = 0;
    }
    uint8_t alt[12]; for (int p = 0; p < c->n; p++) alt[p] = c->wound[p] == 1;
    SCHUTZ2 = (HV_SCHEUNE == 2 && held >= 0) ? held : -1;
    int wG = open_t(d, G) ? 1 : 0, wB = 0, lose = 0;
    int wZ = 0;
    if (d->frist == FR_PLUEND && !d->fristdone && d->rest[G] > 0) c->food -= c->food < 2 ? c->food : 2;   /* vorzeitiges Ende löst die Frist aus */
    if (c->ch == 0) switch (day) {
        case 1: if (done_t(d, B)) gain(c, F_RAD); break;
        case 2: if (done_t(d, Z)) gain(c, F_LEINE); break;
        case 3: if (done_t(d, B)) gain(c, F_FAEHRHAUS); if (done_t(d, Z)) gain(c, F_FAEHRFRAU); break;
        case 4: if (!c->way && open_t(d, G)) lose = 2; break;
        case 5: if (done_t(d, B)) { if (pl->saat_behalten && !c->noauto ? 1 : c->noauto) gain(c, F_SAAT); else c->food += 3; } break;
        case 6: if (done_t(d, Z)) gain(c, F_HAENDLER); break;
        case 7: if (done_t(d, B)) { gain(c, F_LAGER); c->food += HV_LAGER; } break;
        case 8: if (open_t(d, G)) wG = 3; else gain(c, F_HAUPTMANN); if (done_t(d, Z)) gain(c, F_KARREN); break;
    } else if (c->ch == 1) switch (day) {
        case 1: if (done_t(d, B)) gain(c, F_EIS); if (done_t(d, Z)) gain(c, F_BOTE); break;
        case 2: if (done_t(d, B)) gain(c, F_MARKT); if (done_t(d, Z)) gain(c, F_GUTSCHEIN); break;
        case 4: if (done_t(d, B)) gain(c, F_HEIMWEG); else lose = 2; if (done_t(d, Z)) gain(c, F_HEILERIN); break;
        case 5: if (done_t(d, B)) gain(c, F_HOF); if (done_t(d, Z)) gain(c, F_NACHBARN);
                if (done_t(d, B) && done_t(d, Z)) gain(c, F_EXTRA);
                break;
        case 6: if (open_t(d, G) && !c->way) wG = 2; if (done_t(d, c->way ? B : Z)) gain(c, F_UMWEG); break;
        case 7: if (done_t(d, B)) gain(c, F_BRUECKE); if (done_t(d, Z)) gain(c, F_GLOCKE); break;
        case 8: if (open_t(d, G)) wG = 3; else gain(c, F_HEER);
                if (open_t(d, B)) wB = 2; else gain(c, F_STEG);
                if (done_t(d, Z)) gain(c, F_REISENDE);
                if (d->afood >= 4) gain(c, F_HEIMKEHR);
                break;
    } else if (c->ch == 2) switch (day) {
        case 1: if (done_t(d, Z)) gain(c, F_ZOLL); break;
        case 2: if (done_t(d, B)) { gain(c, F_SAEGEDACH); gain(c, F_RAD); } break;
        case 3: if (done_t(d, B)) gain(c, F_SAEGE); if (done_t(d, Z)) gain(c, F_EXTRA); break;
        case 5: if (!c->way) { if (open_t(d, G)) wG = 2; if (done_t(d, Z)) { gain(c, F_KARAWANE); c->houses |= HB(H_TANZ); } }
                else if (done_t(d, B)) gain(c, F_LINIE);
                break;
        case 6: if (done_t(d, B) && done_t(d, Z)) gain(c, F_SBRUECKE); break;
        case 7: if (done_t(d, B)) gain(c, F_TRECK); break;
        case 8: if (open_t(d, G)) wG = 2; else gain(c, F_RITTER1);
                if (open_t(d, Z)) lose = (c->got & FL(F_TRECK)) ? 2 : 4; else gain(c, F_RITTER2);
                break;
    } else switch (day) {
        case 1: if (done_t(d, A) && (c->have & FL(F_SAAT))) { c->food += 3; c->have &= ~FL(F_SAAT); gain(c, F_SAATERNTE); } break;
        case 2: if (done_t(d, B)) gain(c, F_KRANKB); if (open_t(d, Z)) wZ = 1; break;
        case 3: if (done_t(d, B)) gain(c, F_HEILHAUS); if (done_t(d, Z)) { gain(c, F_KRAEUTER); gain(c, F_HEILERIN); } break;
        case 4: if (done_t(d, Z) && c->n < 12) { gain(c, F_GESTRANDET); int p = c->n++; c->type[p] = T; c->wound[p] = 0; memmove(c->deck + 1, c->deck, c->nd++); c->deck[0] = p; } break;
        case 5: if (!c->way && done_t(d, B)) gain(c, F_DEICH1); break;
        case 6: if (done_t(d, B)) gain(c, c->way ? F_STADT : F_DEICHMUEHLE); if (done_t(d, Z)) c->food += 3; break;
        case 7: if (done_t(d, B)) for (int p = 0; p < c->n; p++) if (c->wound[p] == 1) c->wound[p] = 0; break;
        case 8: if (open_t(d, G)) wG = 2; else gain(c, F_BELAGERUNG);
                if (open_t(d, B)) lose = 6; else gain(c, F_TOR);
                if (done_t(d, Z)) gain(c, F_NACHBARN2);
                break;
    }
    if (wZ) wounds_at(c, d, Z, wZ, fire, st);
    if (wG && HV_SKAL) wG += d->rest[G] / HV_SKAL;
    if (wG) wounds_at(c, d, G, wG, fire, st);
    if (wB) wounds_at(c, d, B, wB, fire, st);
    if (c->ch == 0 && day == 3 && (c->got & FL(F_FAEHRHAUS))) c->houses |= HB(H_FAEHR);
    if ((c->houses & HB(H_BRUNNEN)) && !(c->have & FL(F_BRUNNEN_LEER)) && !c->noauto) {
        if (wounded(c)) { heal_one(c, -1); c->have |= FL(F_BRUNNEN_LEER); if (st) { st->hused[H_BRUNNEN]++; st->hposs[H_BRUNNEN]++; } }
    }
    if (HV_HEIL == 1 && (c->have & FL(F_HEILHAUS)) && (day == 4 || day == 7)) heal_one(c, -1);      /* Heilhaus: an jedem Mahlzeitabend eine Wunde */
    if (lose) c->food -= lose < c->food ? lose : c->food;
    int meal = day == 4 || day == 7;
    if (c->ch == 0 && day == 7 && (c->got & FL(F_LAGER)) && (c->have & FL(F_HAENDLER)) && !c->noauto) {
        c->have &= ~FL(F_HAENDLER);
        if (wounded(c) && c->food + 2 * !!(c->have & FL(F_FAEHRFRAU)) >= portionen(c)) heal_one(c, -1); else c->food += 3;
    }
    if (meal) {
        MAHLTAG = day; int need = portionen(c); MAHLTAG = 0;
        if (c->got & FL(F_DEICHMUEHLE)) need = need > HV_MUEHLE ? need - HV_MUEHLE : 0;     /* Deichmühle: jede Mahlzeit kostet HV_MUEHLE Essen weniger */
        if ((c->have & FL(F_LINIE)) && day == 7) { c->food += 2; c->have &= ~FL(F_LINIE); }
        if (!c->noauto) {
            if ((c->have & FL(F_FAEHRFRAU)) && (c->food < need || day == 7)) { c->food += 2; c->have &= ~FL(F_FAEHRFRAU); }
            if ((c->houses & HB(H_SPEICHER)) && c->ch != 0 && !(c->have & FL(F_SPEICHER_LEER))) {
                if (c->food < need && st) st->hposs[H_SPEICHER]++;
                if (c->food < need || day == 7) { if (c->food < need && st) st->hused[H_SPEICHER]++; c->food += 2; c->have |= FL(F_SPEICHER_LEER); }
            }
        }
        int miss = need - c->food; if (miss < 0) miss = 0;
        c->food -= need - miss;
        uint8_t hit[12] = {0}, elig[12];
        while (miss) {
            int any = 0; memset(elig, 0, sizeof elig);
            for (int p = 0; p < c->n; p++) if (alive(c, p) && p != fire && p != SCHUTZ2 && !hit[p]) elig[p] = 1, any = 1;
            if (!any) { int rest = 0; for (int p = 0; p < c->n; p++) rest |= alive(c, p) && p != fire && p != SCHUTZ2; if (!rest) break; memset(hit, 0, sizeof hit); continue; }
            int p = pick(c, elig); hurt(c, p, st, 1); hit[p] = 1; miss--;
        }
        if (st) st->foodmeal[day == 7] = c->food;
        if ((c->have & FL(F_HEILERIN)) && wounded(c) && !c->noauto) { heal_one(c, -1); c->have &= ~FL(F_HEILERIN); }
        if (HV_FAUL) for (int p = 0; p < c->n; p++) if (c->wound[p] == 1 && alt[p] && p != fire) { c->wound[p] = 2; if (st) st->deaths++; }
    }
    if (st && c->food < st->minfood) st->minfood = c->food;
    if ((c->houses & HB(H_MUEHLE)) && !(c->have & FL(F_MUEHLE_LEER)) && open_t(d, B) && d->bdone >= 1 && day < 8 && !c->noauto) {
        if (st) st->hposs[H_MUEHLE]++;
        if (d->bdone >= 2 || day >= 5) { c->muehle = d->bdone < 2 ? d->bdone : 2; c->have |= FL(F_MUEHLE_LEER); if (st) st->hused[H_MUEHLE]++; }
    }
    /* Stapel */
    c->fire = fire >= 0 && alive(c, fire) ? fire : -1;
    c->held = held >= 0 && alive(c, held) ? held : -1;
    for (int i = 0; i < d->nh; i++) {
        int p = d->hand[i];
        if (p == fire || p == held || !alive(c, p)) continue;
        if (c->drawmode) c->disc[c->nx++] = p; else c->deck[c->nd++] = p;
    }
    { int k = 0; for (int j = 0; j < c->nd; j++) if (alive(c, c->deck[j])) c->deck[k++] = c->deck[j]; c->nd = k;
      k = 0; for (int j = 0; j < c->nx; j++) if (alive(c, c->disc[j])) c->disc[k++] = c->disc[j]; c->nx = k; }
    if (c->lehr >= 0 && !alive(c, c->lehr)) c->lehr = -1;
    return healthy(c) >= (HV_MIN ? HV_MIN : (c->n + 1) / 2) - (int)(((c->neu >> N_KAPELLE) & 1) && (!HV_KAP || living(c) == c->n));
}

/* ---------- Bewertung eines Abends je Plan ---------- */
static double fireuse(const Chap *c, int ty, const int8_t r[4]) {
    double best = 0;
    for (int t = 0; t < 4; t++) if (r[t] > 0) {
        int v = t == G ? KA[ty] : t == Z ? (KA[ty] > AR[ty] ? KA[ty] : AR[ty]) : AR[ty];
        if (v > r[t]) v = r[t];
        if (v > best) best = v;
    }
    if (ty == I && r[G]) best += 3;
    if (ty == H) best += 2;
    if (ty == F && r[G] >= 4) best += 1.5;
    if (ty == O || ty == S) best += 1;
    if (ty == U && r[G]) best += 1;
    return best - 2.0;
}
static double score(const Chap *c, int ok, const Plan *pl) {
    double s = 0;
    int day = c->day;
    if (!ok) s -= 1e6;
    for (int p = 0; p < c->n; p++) { if (c->wound[p] == 1) s -= pl->wound + (HV_FAUL && day < 7 ? 0.6 * pl->dead : 0); else if (c->wound[p] == 2) s -= pl->dead; }
    s += 3.0 * healthy(c);
    for (int f = 0; f < NFLAG; f++) if (c->got & FL(f)) s += GAINV[f] * pl->gainmul;
    int m = day < 4 ? 4 : day < 7 ? 7 : 0; MAHLTAG = m; int need = portionen(c); MAHLTAG = 0;
    if (m) {
        double proj = c->food + pl->inc * (m - day), sh = need - proj;
        if (c->have & FL(F_FAEHRFRAU)) sh -= 2;
        if (c->ch != 0 && (c->houses & HB(H_SPEICHER)) && !(c->have & FL(F_SPEICHER_LEER))) sh -= 2;
        if (c->got & FL(F_DEICHMUEHLE)) sh -= HV_MUEHLE;
        if (sh > 0) s -= pl->hunger * sh;
        s += pl->food * (c->food < need + 2 ? c->food : need + 2);
    } else s += pl->foodend * (c->ch >= 2 ? 2 : 1) * (c->food < 10 ? c->food : 10);
    if (day < 8) {
        if ((c->houses & HB(H_TANZ)) && !(c->have & FL(F_FEST_LEER))) s += pl->optfest;
        if (c->have & FL(F_RAD)) s += 5;
        if ((c->have & FL(F_EXTRA)) && day < 7) s += 6;
        if (c->fire >= 0) { Chap t = *c; int8_t r[4]; row(&t, day + 1, r); s += pl->fire * fireuse(c, c->type[c->fire], r); }
        if (c->lehr >= 0) s += 4;
        s += 3.0 * c->fell;
        /* ungenutzte Heilung ist etwas wert, sonst nimmt der Bot die erste Wunde umsonst hin */
        if ((c->houses & HB(H_BRUNNEN)) && !(c->have & FL(F_BRUNNEN_LEER))) s += 0.8 * pl->wound;
        if ((c->have & FL(F_HEILERIN)) && day < 7) s += 0.5 * pl->wound;
    }
    return s;
}

/* ---------- Suche über einen Tag ---------- */
#define HSZ (1u << 21)
static uint64_t *HT; static uint32_t *HG; static uint32_t hgen;
static uint64_t hash(const void *v, size_t n) { const uint8_t *b = v; uint64_t h = 1469598103934665603ull; for (size_t i = 0; i < n; i++) { h ^= b[i]; h *= 1099511628211ull; } return h ? h : 1; }
static int seen(uint64_t h) {
    uint32_t i = h & (HSZ - 1);
    while (HG[i] == hgen) { if (HT[i] == h) return 1; i = (i + 1) & (HSZ - 1); }
    HG[i] = hgen; HT[i] = h; return 0;
}
typedef struct { double best; Act path[64]; int np, fire, held; long nodes; } Res;
static const Chap *SC; static const Plan *SP_; static Res *SR; static Act STK[64];
static long NODELIMIT = 150000;
static double FESTPLUS;

static void finish(const Day *d, int depth) {
    int opt[8], no = 0; opt[no++] = -1;
    for (int i = 0; i < d->nh && !HV_OHNEFEUER; i++) if (d->inhand[i] && !d->played[i]) {
        int p = d->hand[i], dup = 0;
        for (int k = 1; k < no; k++) { int q = d->hand[opt[k]]; if (SC->type[q] == SC->type[p] && SC->wound[q] == SC->wound[p] && d->lehrab[opt[k]] == d->lehrab[i]) dup = 1; }
        if (!dup) opt[no++] = i;
    }
    int sch = (SCHEUNE_NUR_FRUEHLING ? !SC->ch : 1) && (d->have & FL(F_SCHEUNE));
    for (int a = 0; a < no; a++) for (int b = 0; b < (sch ? no : 1); b++) {
        int he = b ? opt[b] : -1;
        if (he >= 0 && (he == opt[a] || (!HV_SCHEUNE && !basic(SC->type[(int)d->hand[he]])))) continue;
        Chap c = *SC;
        int ok = evening(&c, d, opt[a], he, SP_, NULL);
        double s = score(&c, ok, SP_) - 0.01 * depth;
        if (he >= 0) { if (HV_SCHEUNE == 2 && SC->day < 8) { int8_t r_[4]; row(&c, SC->day + 1, r_); s += SP_->fire * fireuse(&c, c.type[(int)d->hand[he]], r_) - 3; } else s += 2; }
        if (s > SR->best) { SR->best = s; SR->np = depth; memcpy(SR->path, STK, depth * sizeof(Act)); SR->fire = opt[a]; SR->held = he; }
    }
}
static void dfs(const Day *d, int depth) {
    if (seen(hash(d, sizeof *d))) return;
    SR->nodes++;
    finish(d, depth);
    if (depth >= 60 || SR->nodes > NODELIMIT) return;
    Day n; Act a; memset(&a, 0, sizeof a);
    static const uint8_t K_[] = {A_RAD, A_SAAT, A_PAY, A_EXTRA};
    for (int k = 0; k < 4; k++) { a.kind = K_[k]; n = *d; if (apply(SC, &n, a, NULL)) { STK[depth] = a; dfs(&n, depth + 1); } }
    if (d->lastS && !d->swap) for (int x = 0; x < 4; x++) for (int y = HV_SENTA == 2 ? 0 : x + 1; y < 4; y++) {
        a.kind = A_SWAP; a.s1 = x; a.s2 = y; n = *d;
        if (apply(SC, &n, a, NULL)) { STK[depth] = a; dfs(&n, depth + 1); }
    }
    memset(&a, 0, sizeof a); a.kind = A_PLAY;
    for (int i = 0; i < d->nh; i++) {
        if (!d->inhand[i]) continue;
        int p = d->hand[i], dup = 0;
        for (int j = 0; j < i; j++) if (d->inhand[j]) { int q = d->hand[j];
            if (SC->type[q] == SC->type[p] && SC->wound[q] == SC->wound[p] && d->band[j] == d->band[i] && d->played[j] == d->played[i] && d->lehrab[j] == d->lehrab[i]) {
                int same = 1; for (int t = 0; t < 4; t++) { int a1 = 0, a2 = 0; for (int k = 0; k < d->nhelp[t]; k++) { a1 |= d->help[t][k] == i; a2 |= d->help[t][k] == j; } if (a1 != a2) same = 0; }
                if (same) dup = 1; } }
        if (dup) continue;
        for (int t = 0; t < 4; t++) for (int pay = 0; pay < 3; pay++) {
            a.hi = i; a.tgt = t; a.pay = pay; a.gerb = a.ferry = a.kit = 0;
            int av = 0; n = *d;
            if (!apply(SC, &n, a, &av)) continue;
            STK[depth] = a; dfs(&n, depth + 1);
            for (int m = 1; m < 8; m++) {
                if (m & ~av) continue;
                a.gerb = !!(m & AV_GERB); a.ferry = !!(m & AV_FERRY); a.kit = !!(m & AV_KIT);
                n = *d; if (apply(SC, &n, a, NULL)) { STK[depth] = a; dfs(&n, depth + 1); }
            }
        }
    }
}
static void plan_day(const Chap *c, const Day *d, const Plan *pl, Res *r) {
    hgen++; SC = c; SP_ = pl; SR = r; r->best = -1e18; r->np = 0; r->fire = r->held = -1; r->nodes = 0;
    dfs(d, 0);
    FESTPLUS = -1e18;
    Day f = *d; Act a; memset(&a, 0, sizeof a); a.kind = A_FEST;
    if (apply(c, &f, a, NULL)) {            /* zweiter Durchgang mit ausgerufenem Fest, eigenes Budget */
        Res r2; long vor = r->nodes;
        hgen++; SR = &r2; r2.best = -1e18; r2.np = 0; r2.fire = r2.held = -1; r2.nodes = 0;
        STK[0] = a; dfs(&f, 1);
        FESTPLUS = r2.best - (r->best - (c->day < 8 ? pl->optfest : 0));
        if (r2.best > r->best) *r = r2;
        r->nodes = (r2.nodes > NODELIMIT ? r2.nodes : 0) + (vor > NODELIMIT ? vor : 0) ? NODELIMIT + 1 : vor + r2.nodes;
        SR = r;
    }
}

/* ---------- Ausgabe ---------- */
static int VERB = 0;
static void pact(const Chap *c, const Day *d, Act a, char *o) {
    switch (a.kind) {
    case A_FEST: strcpy(o, "FEST"); return; case A_RAD: strcpy(o, "RAD"); return; case A_SAAT: strcpy(o, "SAAT"); return;
    case A_PAY: strcpy(o, "$"); return; case A_EXTRA: strcpy(o, "EXTRA"); return;
    case A_SWAP: sprintf(o, "<%c%c>", ZL[a.s1], ZL[a.s2]); return;
    }
    sprintf(o, "%c%c%s%s%s%s", TL[c->type[(int)d->hand[a.hi]]], ZL[a.tgt], a.pay == 1 ? "*" : a.pay == 2 ? "@" : "", a.kit ? "!" : "", a.gerb ? "^" : "", a.ferry ? "~" : "");
}

/* ---------- Kapitel ---------- */
typedef struct { int ch, hof, p1, p2, zu, zumode, way, kt, markt, plan, drawmode; uint32_t houses; uint64_t seed; } Cfg;

static void replace_basic(Chap *c, int from, int to) {
    for (int j = 0; j < c->nd; j++) if (c->type[(int)c->deck[j]] == from) { c->type[(int)c->deck[j]] = to; c->wound[(int)c->deck[j]] = 0; return; }
    for (int j = 0; j < c->nx; j++) if (c->type[(int)c->disc[j]] == from) { c->type[(int)c->disc[j]] = to; c->wound[(int)c->disc[j]] = 0; return; }
    if (c->fire >= 0 && c->type[c->fire] == from) { c->type[c->fire] = to; c->wound[c->fire] = 0; }
}
static void setup(Chap *c, const Cfg *g) {
    memset(c, 0, sizeof *c);
    c->ch = g->ch; c->food = 1; c->fire = c->held = c->lehr = c->bad = -1; c->drawmode = g->drawmode; c->rng = g->seed * 0x9E3779B97F4A7C15ull + 12345;
    if (!g->ch) {
        int8_t s[8] = {K, T, (int8_t)g->p1, K, T, K, T, (int8_t)g->p2};
        c->n = 8; memcpy(c->type, s, 8);
        if (g->hof == 0) c->food += 2;
        if (g->hof == 1) c->houses |= HB(H_BRUNNEN);
        if (g->hof == 2) { c->have |= FL(F_SCHEUNE); c->schn = HV_SCHN; }
    } else if (g->ch >= 2) {
        /* Sommer und Herbst: vorbereitetes Dorf. p1, p2 Startwahlen, hof dritte Person, markt vierte Person (-1 = niemand),
           kt Bit 1 behaltene Saat, Bit 2 Sägewerk aus dem Sommer. Herbst bekommt einen Einfachen mehr. */
        int8_t s[12] = {K, T, (int8_t)g->p1, K, T, (int8_t)g->p2, K, T}; int n = 8;
        if (g->hof >= 0) s[n++] = g->hof;
        if (g->ch == 3) { s[n++] = K; if (g->markt >= 0) s[n++] = g->markt; }
        c->n = n; memcpy(c->type, s, n);
        c->food = g->ch == 3 ? 2 : 3; c->houses = g->houses;
        if (g->kt & 1) c->have |= FL(F_SAAT);
        if (g->kt & 2) c->have |= FL(F_SAEGE);
    } else {
        int8_t s[9] = {H, U, F, S, T, I, O, K, K};
        c->n = 9; memcpy(c->type, s, 9);
        if (g->kt) c->type[7] = T;
        c->type[3] = g->p2;   /* S im Entwurf; T oder K als Gegenprobe ohne Senta */
        c->houses = g->houses;
        for (int k = 0; k < HV_MEHR && c->n < 12; k++) c->type[c->n++] = k % 2 ? T : K;   /* Gegenprobe: dickerer Stapel */
    }
    for (int p = 0; p < c->n; p++) c->deck[p] = p;
    c->nd = c->n;
    if (g->drawmode == 2) { memcpy(c->disc, c->deck, c->n); c->nx = c->n; c->nd = 0; shuffle_in(c); }
}
static void halt(Chap *c, const Cfg *g) {
    if (c->ch != 1 && c->day == 3) {
        int da = 0; for (int p = 0; p < c->n; p++) da |= c->type[p] == g->zu && alive(c, p);
        if (g->zu >= 0 && !da && c->n < 12) {
            if (g->zumode == 0) { int p = c->n++; c->type[p] = g->zu; memmove(c->deck + 1, c->deck, c->nd++); c->deck[0] = p; }
            else { replace_basic(c, g->zumode == 1 ? K : T, g->zu); c->food -= c->food < HV_ERSATZ ? c->food : HV_ERSATZ; }
        }
        c->way = g->way;
    }
    if (c->ch == 1 && c->day == 4) {
        if (c->got & FL(F_MARKT)) {
            int zahl = (c->have & FL(F_GUTSCHEIN)) ? 1 : c->food >= 2 ? 2 : 0, tat = 0;
            if (zahl && g->markt == 1) { int kk = 0; for (int p = 0; p < c->n; p++) kk += alive(c, p) && c->type[p] == K; if (kk) { replace_basic(c, K, T); tat = 1; } }
            if (zahl && g->markt == 2 && (c->houses & HB(H_BRUNNEN)) && (c->have & FL(F_BRUNNEN_LEER))) { c->have &= ~FL(F_BRUNNEN_LEER); tat = 1; }
            if (tat) { if (zahl == 1) c->have &= ~FL(F_GUTSCHEIN); else c->food -= 2; }
        }
        c->way = g->way;
    }
}
static int same_multiset(const Chap *c, const int8_t *a, const int8_t *b, int n) {
    int ca[NT * 2] = {0}, cb[NT * 2] = {0};
    for (int i = 0; i < n; i++) { ca[c->type[(int)a[i]] * 2 + (c->wound[(int)a[i]] > 0)]++; cb[c->type[(int)b[i]] * 2 + (c->wound[(int)b[i]] > 0)]++; }
    return !memcmp(ca, cb, sizeof ca);
}
/* liefert 1 bei überstandenem Kapitel */
static uint32_t aktiv(const Chap *c, uint32_t besitz) {
    static const int RUHT[NHAUS] = {H_BRUNNEN, H_LEHR, H_FAEHR, H_MUEHLE, H_TOPF, H_SPEICHER, H_GERB, H_SCHUPPEN, H_TANZ, H_KUECHE};   /* wer zuerst ruht */
    int einf = 0, hat = 0; for (int p = 0; p < c->n; p++) einf += alive(c, p) && basic(c->type[p]);
    for (int h = 0; h < NHAUS; h++) hat += besitz >> h & 1;
    for (int k = 0; k < NHAUS && hat > einf; k++) if (besitz & HB(RUHT[k])) { besitz &= ~HB(RUHT[k]); hat--; }
    return besitz;
}
static int kapitel(const Cfg *g, Chap *c, Stat *st) {
    const Plan *pl = &PLAENE[g->plan];
    for (c->day = 1; c->day <= 8; c->day++) {
        Day d; Res r;
        c->besitz |= c->houses;
        if (HV_HAUSKNECHT) c->houses = aktiv(c, c->besitz);
        memset(SPOSS, 0, sizeof SPOSS);
        if ((c->houses & HB(H_SCHUPPEN)) && !(c->have & FL(F_SCHUPPEN_LEER)) && c->nd >= 4) {
            Chap a = *c, b = *c; Day da, db; Res ra, rb;
            for (int k = 0; k < 2; k++) { int8_t t = b.deck[k]; b.deck[k] = b.deck[b.nd - 2 + k]; b.deck[b.nd - 2 + k] = t; }
            morning(&a, &da); morning(&b, &db);
            if (!same_multiset(c, da.hand, db.hand, da.nh)) {
                st->hposs[H_SCHUPPEN]++;
                plan_day(&a, &da, pl, &ra); plan_day(&b, &db, pl, &rb);
                if (rb.best > ra.best + (c->day == 8 ? 0.5 : 8)) { *c = *c; for (int k = 0; k < 2; k++) { int8_t t = c->deck[k]; c->deck[k] = c->deck[c->nd - 2 + k]; c->deck[c->nd - 2 + k] = t; } c->have |= FL(F_SCHUPPEN_LEER); st->hused[H_SCHUPPEN]++; st->schuppen = c->day; }
            }
            memset(SPOSS, 0, sizeof SPOSS);
        }
        GMISCH = 0;
        Chap cvor = *c;
        morning(c, &d);
        Day d0 = d;
        plan_day(c, &d, pl, &r);
        if (GOLD) {
            printf("{\"tag\":%d,\"typ\":\"", c->day); for (int p = 0; p < c->n; p++) putchar(TL[c->type[p]]);
            printf("\",\"wund\":\""); for (int p = 0; p < c->n; p++) putchar('0' + c->wound[p]);
            printf("\",\"essen\":%d,\"weg\":%d,\"stapel_vor\":[", c->food, c->way); for (int k = 0; k < cvor.nd; k++) printf("%s%d", k ? "," : "", cvor.deck[k]);
            printf("],\"misch\":["); if (GMISCH) for (int k = 0; k < GMN; k++) printf("%s%d", k ? "," : "", GMORD[k]);
            printf("],\"hand\":["); for (int i = 0; i < d0.nh; i++) printf("%s%d", i ? "," : "", d0.hand[i]);
            printf("],\"rest\":[%d,%d,%d,%d],\"handlungen\":%d,\"zuege\":[", d0.rest[0], d0.rest[1], d0.rest[2], d0.rest[3], d0.act);
            for (int k = 0; k < r.np; k++) { Act a = r.path[k]; printf("%s\"", k ? "," : "");
                if (a.kind == A_PLAY) printf("p%d%c%s", a.hi, ZL[a.tgt], a.ferry ? "~" : "");
                else if (a.kind == A_SWAP) printf("s%c%c", ZL[a.s1], ZL[a.s2]);
                else printf("%s", a.kind == A_RAD ? "rad" : a.kind == A_SAAT ? "saat" : a.kind == A_PAY ? "zahl" : "x");
                putchar('"'); }
            printf("],\"feuer\":%d,\"scheune\":%d,\"saat_behalten\":%d,", r.fire, r.held, pl->saat_behalten);
        }
        if (r.nodes > NODELIMIT) st->limit++;
        char line[512] = "", tok[16]; int plays = 0;
        for (int k = 0; k < r.np; k++) {
            pact(c, &d, r.path[k], tok); strcat(line, tok); strcat(line, " ");
            Act a = r.path[k];
            if (a.kind == A_PLAY) { plays++; if (a.kit) st->hused[H_KUECHE]++; if (a.gerb) st->hused[H_GERB]++; if (a.ferry) st->hused[H_FAEHR]++; if (a.pay == 1) st->hused[H_TOPF]++; }
            if (a.kind == A_FEST) { st->hused[H_TANZ]++; st->festtag = c->day; }
            apply(c, &d, a, NULL);
        }
        for (int h = 0; h < NHAUS; h++) if (SPOSS[h]) st->hposs[h]++;
        if (FESTPLUS > 0.5) st->hposs[H_TANZ]++;
        if ((c->houses & HB(H_LEHR)) && d.ilse) { for (int i = 0; i < d.nh; i++) if (d.inhand[i] && !d.played[i] && basic(c->type[(int)d.hand[i]]) && !c->wound[(int)d.hand[i]]) { st->hposs[H_LEHR]++; break; } }
        st->plays += plays; if (plays > st->maxkette) st->maxkette = plays;
        if (VERB) {
            printf("Tag %d  Hand ", c->day);
            for (int i = 0; i < d0.nh; i++) printf("%c%s", TL[c->type[(int)d0.hand[i]]], c->wound[(int)d0.hand[i]] ? "'" : "");
            printf("  Tisch G%d A%d B%d Z%d  | %s| Feuer %c", d0.rest[G], d0.rest[A], d0.rest[B], d0.rest[Z], line, r.fire >= 0 ? TL[c->type[(int)d.hand[r.fire]]] : '-');
            if (r.held >= 0) printf(" Scheune %c", TL[c->type[(int)d.hand[r.held]]]);
        }
        int wv = st->wd + st->wh, tv = st->deaths;
        int ok = evening(c, &d, r.fire, r.held, pl, st);
        uint64_t dh = hash(line, strlen(line)) ^ (uint64_t)(r.fire >= 0 ? c->type[(int)d.hand[r.fire]] + 1 : 0) * 1315423911ull;
        st->dayhash[c->day - 1] = dh; st->loghash = (st->loghash ^ dh) * 1099511628211ull;
        if (VERB) printf(" | Rest G%d A%d B%d Z%d  Essen %d  Wunden +%d Tote +%d  gesund %d/%d  [%ld Stellungen]\n", d.rest[G], d.rest[A], d.rest[B], d.rest[Z], c->food, st->wd + st->wh - wv, st->deaths - tv, healthy(c), living(c), r.nodes);
        if (GOLD) {
            static const char *FN[9] = {"rad", "leine", "faehrhaus", "faehrfrau", "saat", "haendler", "lager", "hauptmann", "karren"};
            printf("\"rest_abend\":[%d,%d,%d,%d],\"handlungen_abend\":%d,\"essen_abend\":%d,\"wund_abend\":\"", d.rest[0], d.rest[1], d.rest[2], d.rest[3], d.act, c->food);
            for (int p = 0; p < c->n; p++) putchar('0' + c->wound[p]);
            printf("\",\"hat\":["); { int e = 0; for (int f = 0; f < 9; f++) if (c->have & FL(f)) printf("%s\"%s\"", e++ ? "," : "", FN[f]); }
            printf("],\"brunnen_leer\":%d,\"ok\":%d,", !!(c->have & FL(F_BRUNNEN_LEER)), ok);
        }
        if (!ok) { if (GOLD) printf("\"zuzug\":\"\"}\n"); st->lostday = c->day; return 0; }
        { int nvor = c->n; halt(c, g); if (GOLD) { printf("\"zuzug\":\""); if (c->n > nvor) putchar(TL[c->type[c->n - 1]]); printf("\",\"weg_danach\":%d}\n", c->way); } }
    }
    c->day = 8;
    return 1;
}
static int run(const Cfg *g, Chap *c, Stat *st) {
    setup(c, g); memset(st, 0, sizeof *st); st->minfood = 99; st->loghash = 1469598103934665603ull;
    return kapitel(g, c, st);
}

/* ---------- das verbundene Jahr ---------- */
typedef struct { int hof, p1, p2, pol, way[4], bau1, bau2, plan, zu[4], ausb, ziel, mwahl; uint64_t seed; } Jahr;
static int besondere(const Chap *c) { int k = 0; for (int p = 0; p < c->n; p++) k += alive(c, p) && !basic(c->type[p]); return k; }
static int naechster(const Chap *c, const Jahr *j) {       /* nächster Besonderer, der noch nicht im Dorf ist */
    for (int k = 0; k < 4; k++) { int da = 0; for (int p = 0; p < c->n; p++) da |= c->type[p] == j->zu[k]; if (!da) return j->zu[k]; }
    return -1;
}
static const char *KN[4] = {"Fruehling", "Sommer", "Herbst", "Winter"};
/* Rang der neuen Häuser am Markt (kleiner ist begehrter, gerade Zahlen zwischen den alten; -1 = nicht im Angebot) */
static int NEURANG[NNEU] = {6, 2, 4, 0, 12, 14, -1, 10, 8, -1};   /* Räucherkammer (zu stark) und Stall (wirkungslos) sind nicht im Angebot */
static void weiter(Chap *c, int ch, const Jahr *j) {
    c->houses |= c->besitz;
    if (c->ch == 0) {
        if (j->hof == 0) c->houses |= HB(H_SPEICHER);                       /* der Hof bleibt als Haus */
        if ((c->got & FL(F_HAUPTMANN)) && j->ausb == 1) {                      /* Gegenprobe: statt des Hauses wird ein Knecht zu einem Besonderen */
            int da = 0; for (int p = 0; p < c->n; p++) da |= c->type[p] == j->zu[3] && alive(c, p);
            if (!da) replace_basic(c, K, j->zu[3]);
        } else if (c->got & FL(F_HAUPTMANN)) c->houses |= ((c->houses & HB(H_SPEICHER)) || j->bau1) ? HB(H_LEHR) : HB(H_SPEICHER);
    }
    if (c->ch == 2 && (c->got & FL(F_RITTER1)) && (c->got & FL(F_RITTER2))) {
        int da = 0; for (int p = 0; p < c->n; p++) da |= c->type[p] == j->zu[3] && alive(c, p);
        if (j->ausb == 2 && !da) replace_basic(c, K, j->zu[3]); else c->houses |= j->bau2 ? HB(H_GERB) : HB(H_KUECHE);
    }
    if (c->ch == 3) {
        if ((c->got & FL(F_NACHBARN2)) && c->n < 12) { int p = c->n++; c->type[p] = K; c->wound[p] = 0; c->deck[c->nd++] = p; }
        if ((c->got & FL(F_BELAGERUNG)) && (c->got & FL(F_TOR))) c->houses |= HB(H_SCHUPPEN);
    }
    if (HV_GABE && c->ch == 0) { if (HV_GABE <= NHAUS) c->houses |= HB(HV_GABE - 1); else c->have |= FL(HV_GABE == 11 ? F_SAEGE : HV_GABE == 12 ? F_HEILHAUS : F_DEICHMUEHLE), c->got |= FL(HV_GABE == 11 ? F_SAEGE : HV_GABE == 12 ? F_HEILHAUS : F_DEICHMUEHLE); }
    if (c->ch == 0 && (c->got & FL(F_KARREN)) && c->nd > 1) {              /* Karren: ein gesunder Bewohner ist für die erste Sommerhand gesichert */
        int best = -1; for (int q = 0; q < c->nd; q++) { int p = c->deck[q]; if (c->wound[p] == 0 && (best < 0 || KEEP[c->type[p]] > KEEP[c->type[(int)c->deck[best]]])) best = q; }
        if (best > 0) { int8_t p = c->deck[best]; memmove(c->deck + 1, c->deck, best); c->deck[0] = p; }
    }
    if (HV_GABE2 && c->ch == 0) c->neu |= HB(HV_GABE2 - 1);
    if (MARKTAN) {                                                         /* Markt: ein Mensch aus dem Zuzug oder ein Haus aus zweien */
        int wer = naechster(c, j);
        if (j->mwahl && besondere(c) < j->ziel && wer >= 0 && c->n < 12) { int p = c->n++; c->type[p] = wer; c->wound[p] = 0; memmove(c->deck + 1, c->deck, c->nd++); c->deck[0] = p; }
        else {
            /* Rang nach gemessenem Jahreswert, Stand ENTWURF_BAUTEN.md und Runde Häuser */
            static const int ALT[8] = {H_GERB, H_KUECHE, H_BRUNNEN, H_TANZ, H_SCHUPPEN, H_SPEICHER, H_LEHR, H_FAEHR};
            int kand[20], rang[20], nk = 0;
            for (int q = 0; q < 8; q++) if (!((c->houses | c->besitz) & HB(ALT[q]))) { kand[nk] = ALT[q]; rang[nk++] = q * 2 + 1; }
            if (HV_NEU) for (int q = 0; q < NNEU; q++) if (!(c->neu & HB(q)) && NEURANG[q] >= 0) { kand[nk] = 100 + q; rang[nk++] = NEURANG[q]; }
            if (nk) {
                uint64_t z = j->seed * 1000003ull + c->ch * 31 + 4242;
                int a = rnd(&z) % nk, b = nk > 1 ? (a + 1 + rnd(&z) % (nk - 1)) % nk : a, w = rang[a] <= rang[b] ? a : b;
                if (kand[w] >= 100) c->neu |= HB(kand[w] - 100); else c->houses |= HB(kand[w]);
            }
        }
    }
    for (int k = 0; k < HV_MARKT; k++) {                                   /* Markt am Kapitelwechsel: ein zufälliges Haus, das noch fehlt */
        static const int POOL[8] = {H_KUECHE, H_GERB, H_FAEHR, H_LEHR, H_SPEICHER, H_BRUNNEN, H_SCHUPPEN, H_TANZ};
        int frei[8], nf = 0; for (int q = 0; q < 8; q++) if (!(c->houses & HB(POOL[q]))) frei[nf++] = POOL[q];
        if (nf) { uint64_t z = j->seed * 1000003ull + c->ch * 31 + k * 7 + 99; c->houses |= HB(frei[rnd(&z) % nf]); }
    }
    c->ch = ch; c->day = 0; c->muehle = 0;
    c->have &= ~(FL(F_BRUNNEN_LEER) | FL(F_SPEICHER_LEER) | FL(F_MUEHLE_LEER) | FL(F_SCHUPPEN_LEER) | FL(F_FEST_LEER) | FL(F_EXTRA) | FL(F_ZOLL) | FL(F_LINIE) | FL(F_BOTE) | FL(F_GLOCKE) | FL(F_HAENDLER));
    if (j->hof == 2) { c->have |= FL(F_SCHEUNE); c->schn = HV_SCHN; }
    c->turm = (c->neu >> N_TURM) & 1;
}
/* liefert das Kapitel der Niederlage (0..3) oder 4 bei geschafftem Jahr */
static int jahr(const Jahr *j, Chap *c, Stat *st, int *essen, int *gesund, int *leute, uint64_t *got4) {
    static const int FOLGE[4] = {0, 2, 3, 1};
    Cfg g = {0, j->hof, j->p1, j->p2, j->pol ? j->zu[0] : -1, (j->pol == 2 || j->pol == 4) ? 1 : 0, j->way[0], 0, 0, j->plan, 2, 0, j->seed};
    if (MARKTAN) { g.zu = -1; g.zumode = 0; }
    setup(c, &g); memset(st, 0, sizeof *st); st->minfood = 99; st->loghash = 1469598103934665603ull;
    JAHR = 1; JAHRREGEL = 1;
    for (int k = 0; k < 4; k++) {
        if (k) weiter(c, FOLGE[k], j);
        g.ch = FOLGE[k]; g.way = j->way[k]; g.markt = FOLGE[k] == 1 ? 2 : 0;   /* Winterhalt: verbrauchten Brunnen auffüllen */
        if (MARKTAN) { g.zu = (k < 3 && besondere(c) < j->ziel) ? naechster(c, j) : -1; g.zumode = 0; }
        else g.zu = ((j->pol == 1 || j->pol == 2) && k < 3) || ((j->pol == 3 || j->pol == 4) && k == 0) || (j->pol == 5 && k < 2) ? j->zu[k] : -1;   /* 5: zweimal dazu */
        if (!MARKTAN) g.zumode = (j->pol == 2 || j->pol == 4) ? 1 : 0;
        if (VERB) { printf("--- %s  Menschen %d (Besondere %d)  Essen %d  Bauten:", KN[k], living(c), besondere(c), c->food); for (int h = 0; h < NHAUS; h++) if (c->houses & HB(h)) printf(" %s", HN[h]); for (int h = 0; h < NNEU; h++) if (c->neu & HB(h)) printf(" %s", NN[h]); printf("\n"); }
        int ok = kapitel(&g, c, st);
        essen[k] = c->food; gesund[k] = healthy(c); leute[k] = living(c); got4[k] = c->got;
        if (!ok) { JAHR = 0; return k; }
    }
    JAHR = 0;
    return 4;
}

/* ---------- Nachspielen fester Zugfolgen (Regression und Regeltests) ---------- */
static int find(const Chap *c, const Day *d, char L) {
    const char *q = strchr(TL, L); if (!q) return -1;
    for (int i = 0; i < d->nh; i++) if (d->inhand[i] && c->type[(int)d->hand[i]] == q - TL && !c->wound[(int)d->hand[i]]) return i;
    return -1;
}
static int script(const Chap *c, Day *d, const char *s) {
    char buf[256]; strcpy(buf, s);
    for (char *tk = strtok(buf, " "); tk; tk = strtok(NULL, " ")) {
        Act a; memset(&a, 0, sizeof a);
        if (!strcmp(tk, "FEST")) a.kind = A_FEST; else if (!strcmp(tk, "RAD")) a.kind = A_RAD; else if (!strcmp(tk, "SAAT")) a.kind = A_SAAT;
        else if (!strcmp(tk, "$")) a.kind = A_PAY; else if (!strcmp(tk, "EXTRA")) a.kind = A_EXTRA;
        else if (tk[0] == '<') { a.kind = A_SWAP; if (tk[1] == '>') { a.s1 = B; a.s2 = Z; } else { a.s1 = strchr(ZL, tk[1]) - ZL; a.s2 = strchr(ZL, tk[2]) - ZL; } }
        else {
            a.kind = A_PLAY; int i = find(c, d, tk[0]); if (i < 0) return 0;
            a.hi = i; a.tgt = strchr(ZL, tk[1]) - ZL;
            for (const char *x = tk + 2; *x; x++) { if (*x == '*') a.pay = 1; if (*x == '@') a.pay = 2; if (*x == '!') a.kit = 1; if (*x == '^') a.gerb = 1; if (*x == '~') a.ferry = 1; }
        }
        if (!apply(c, d, a, NULL)) return 0;
    }
    return 1;
}
static int FAILS = 0, CHECKS = 0;
#define CHECK(x, msg) do { CHECKS++; if (!(x)) { FAILS++; printf("FEHLER %s (Zeile %d)\n", msg, __LINE__); } } while (0)

static void regression(void) {
    static const char *SPR[8] = {"HG KG TB TB", "KG IG TA KZ", "HB TB KZ", "HG KG TA OA", "KG KG TB TB", "KG IG HZ KZ", "IG TB TB", "HG KG KG TZ"};
    static const int SPF[8] = {2, 8, 8, 3, 4, 8, 3, 4}, SPA[8] = {0, 0, 1, 1, 0, 0, 1, 0};
    static const char *WIN[8] = {"UG HB TB FG SZ", "HG KG IB KB! KZ", "UG FG TA IA SA", "UG KG KG OB HB! HZ", "FG IG TB OB! OZ", "KA KA* UG HA! HZ FG", "IG TB KB OB SZ", "FEST KB UG SZ <> HB HA HZ FG FZ"};
    static const int WIF[8] = {2, 3, 8, 0, 4, 7, 2, 7}, WIA[8] = {0, 0, 0, 0, 2, 1, 0, 0};
    for (int ch = 0; ch < 2; ch++) {
        Cfg g = {ch, 1, H, ch ? S : I, O, 0, 0, 0, 0, 1, 0, (1u << NHAUS) - 1, 0};
        Chap c; setup(&c, &g); c.noauto = 1;
        for (c.day = 1; c.day <= 8; c.day++) {
            Day d; morning(&c, &d);
            int ok = script(&c, &d, (ch ? WIN : SPR)[c.day - 1]);
            CHECK(ok, "Referenzzug nicht legal");
            CHECK(!d.rest[0] && !d.rest[1] && !d.rest[2] && !d.rest[3], "Referenztag nicht leer");
            int act = d.act;
            ok = evening(&c, &d, -1, -1, &PLAENE[1], NULL);
            CHECK(ok, "Referenzweg verloren");
            CHECK(c.food == (ch ? WIF : SPF)[c.day - 1], "Essen weicht vom Referenzweg ab");
            CHECK(act == (ch ? WIA : SPA)[c.day - 1], "Resthandlungen weichen vom Referenzweg ab");
            if (VERB) printf("%s Tag %d Essen %d Handlungen %d\n", ch ? "Winter" : "Fruehling", c.day, c.food, act);
            halt(&c, &g);
        }
        CHECK(healthy(&c) == c.n, "Referenzweg mit Wunden");
    }
}
/* kleiner Baukasten für Regeltests */
static void mk(Chap *c, int ch, int day, const char *leute, uint32_t houses, int food) {
    memset(c, 0, sizeof *c); c->ch = ch; c->day = day; c->food = food; c->houses = houses; c->fire = c->held = c->lehr = c->bad = -1;
    c->n = strlen(leute); for (int p = 0; p < c->n; p++) { c->type[p] = strchr(TL, leute[p]) - TL; c->deck[p] = p; } c->nd = c->n;
    c->got = FL(F_LEINE) | FL(F_EIS) | FL(F_UMWEG) | FL(F_BRUECKE);
}
static void tisch(Day *d, int g, int a, int b, int z) { int8_t r[4] = {g, a, b, z}; memcpy(d->rest, r, 4); memcpy(d->init, r, 4); d->frist = 0; }
static void regeltests(void) {
    Chap c; Day d; const Plan *pl = &PLAENE[1];
    /* 1 Wunde trifft den ersten Helfer an der Gefahr, nicht den zweiten */
    mk(&c, 0, 1, "KTKTKTHI", 0, 5); morning(&c, &d); tisch(&d, 9, 0, 0, 0);
    CHECK(script(&c, &d, "TG KG"), "t1"); evening(&c, &d, -1, -1, pl, NULL);
    CHECK(c.wound[1] == 1 && c.wound[0] == 0, "Wunde nicht beim ersten Helfer");
    /* 2 Feuer schützt den Helfer nicht (er ist gespielt), aber eine Handkarte: freie Wunde geht an andere */
    mk(&c, 0, 1, "KTKTKTHI", 0, 5); morning(&c, &d); tisch(&d, 9, 0, 0, 0);
    evening(&c, &d, 0, -1, pl, NULL);
    CHECK(c.wound[0] == 0 && wounded(&c) == 1 && c.fire == 0, "Feuerplatz nicht geschuetzt");
    /* 3 Zweite Wunde entfernt die Karte, Verwundete sind nicht einsetzbar, Feuer heilt */
    mk(&c, 0, 1, "KTKTKTHI", 0, 5); c.wound[0] = 1; morning(&c, &d); tisch(&d, 9, 0, 0, 0);
    CHECK(find(&c, &d, 'K') == 2, "Verwundeter einsetzbar");
    { Chap e = c; evening(&e, &d, 0, -1, pl, NULL); CHECK(e.wound[0] == 0, "Feuer heilt nicht"); }
    c.wound[1] = c.wound[2] = c.wound[3] = c.wound[4] = 1; evening(&c, &d, -1, -1, pl, NULL);
    CHECK(living(&c) == 7 && c.nd == 7, "Tod entfernt die Karte nicht");
    /* 4 Hunger: fehlende Portion ist eine Wunde, Feuerplatz ausgenommen */
    mk(&c, 0, 4, "KTKTKTHI", 0, 6); c.way = 1; morning(&c, &d); tisch(&d, 0, 0, 0, 0);
    evening(&c, &d, 0, -1, pl, NULL);
    CHECK(c.food == 0 && wounded(&c) == 2 && c.wound[0] == 0, "Hungerwunden falsch");
    /* 5 Niederlage unter vier Gesunden */
    mk(&c, 0, 1, "KTKTK", 0, 5); c.wound[0] = c.wound[1] = 1; morning(&c, &d); tisch(&d, 0, 0, 0, 0);
    CHECK(evening(&c, &d, -1, -1, pl, NULL) == 0, "Niederlage nicht erkannt");
    /* 6 Kuno: kostenlos bei null Handlungen, fängt eine Wunde ab */
    mk(&c, 0, 1, "KTKTU", 0, 5); morning(&c, &d); tisch(&d, 9, 0, 9, 0); d.act = 0;
    CHECK(!script(&c, &d, "KG"), "Einsatz ohne Handlung moeglich");
    CHECK(script(&c, &d, "UG"), "Kuno nicht kostenlos"); CHECK(d.act == 0, "Kuno kostet");
    evening(&c, &d, -1, -1, pl, NULL); CHECK(wounded(&c) == 0, "Kuno faengt nicht ab");
    /* 7 Ottilie: Einsatz muss bezahlbar sein, Abschluss erstattet */
    mk(&c, 0, 1, "OKTKT", 0, 5); morning(&c, &d); tisch(&d, 0, 1, 0, 1); d.act = 0;
    CHECK(!script(&c, &d, "OA"), "Ottilie ohne Handlung"); d.act = 1;
    CHECK(script(&c, &d, "OA") && d.act == 1, "Ottilie erstattet nicht");
    /* 8 Hedda und Falk: vierfach */
    mk(&c, 0, 1, "HFKTU", 0, 5); morning(&c, &d); tisch(&d, 20, 0, 0, 0);
    CHECK(script(&c, &d, "UG HG FG") && d.rest[G] == 20 - 1 - 2 - 12, "Hedda Falk vierfach");
    /* 9 A zahlt höchstens den gedruckten Wert, Überschuss verfällt */
    mk(&c, 0, 1, "HTKTU", 0, 0); morning(&c, &d); tisch(&d, 0, 3, 0, 0);
    CHECK(script(&c, &d, "HA TA") && d.food == 3, "A zahlt falsch");
    /* 10 Küche: Rückkehr und Handlung, einmal am Tag, Person liegt nie doppelt auf der Hand */
    mk(&c, 1, 1, "TTKKH", HB(H_KUECHE), 0); morning(&c, &d); tisch(&d, 0, 2, 2, 0);
    CHECK(script(&c, &d, "TA!") && d.act == 4 && d.inhand[0] == 1, "Kueche Rueckkehr");
    CHECK(script(&c, &d, "TB") && d.inhand[0] == 0 && d.inhand[1] == 1, "Kueche zweimal");
    { Day e = d; CHECK(!script(&c, &e, "TB!"), "Kueche auf geschlossenem Ziel"); }
    mk(&c, 1, 1, "TTKKH", HB(H_KUECHE), 0); morning(&c, &d); tisch(&d, 0, 2, 2, 0);
    CHECK(script(&c, &d, "TA") && !script(&c, &d, "TB!"), "Kueche nach Verzicht noch offen");
    /* 11 Fest und Küche zugleich: eine Rückkehr, Band und Erstattung */
    mk(&c, 1, 1, "TTKKH", HB(H_KUECHE) | HB(H_TANZ), 0); morning(&c, &d); tisch(&d, 0, 2, 0, 1);
    CHECK(script(&c, &d, "FEST TA!") && d.act == 4 && d.band[0] && d.inhand[0], "Fest und Kueche");
    { int k = 0; for (int i = 0; i < d.nh; i++) k += d.inhand[i]; CHECK(k == 5, "Doppelkarte"); }
    CHECK(script(&c, &d, "TZ") && d.act == 4 && !d.inhand[0], "Band nicht kostenlos");
    { Chap e; mk(&e, 1, 2, "TTKKH", HB(H_TANZ), 0); e.have = d.have; Day f; morning(&e, &f); CHECK(!script(&e, &f, "FEST"), "Fest zweimal im Kapitel"); }
    /* 12 Topf: nur Einfache, nur erster Einsatz, zwei Essen, einmal am Tag */
    mk(&c, 1, 1, "KKHTT", HB(H_TOPF), 5); morning(&c, &d); tisch(&d, 9, 0, 9, 0);
    CHECK(!script(&c, &d, "HG*"), "Topf fuer Hedda"); CHECK(script(&c, &d, "KG*") && d.food == 3 && d.act == 4, "Topf zahlt falsch");
    CHECK(!script(&c, &d, "KG*"), "Topf zweimal"); d.food = 1; d.pot = 0; CHECK(!script(&c, &d, "KG*"), "Topf ohne Essen");
    /* 13 Gerberei: nur Überschuss, nur bis zum Rest, freiwillig */
    mk(&c, 1, 1, "IKHTT", HB(H_GERB), 0); morning(&c, &d); tisch(&d, 2, 0, 0, 3);
    CHECK(script(&c, &d, "IG^") && d.rest[Z] == 2 && d.food == 4, "Gerberei Uebertrag");
    mk(&c, 1, 1, "IKHTT", HB(H_GERB), 0); morning(&c, &d); tisch(&d, 3, 0, 0, 3);
    CHECK(!script(&c, &d, "IG^"), "Gerberei ohne Ueberschuss");
    /* 14 Fährhaus vor Küche: zweite Arbeit mit unverdoppeltem Wert, dann Rückkehr */
    mk(&c, 1, 1, "HTKKU", HB(H_FAEHR) | HB(H_KUECHE), 0); morning(&c, &d); tisch(&d, 0, 4, 4, 0);
    CHECK(script(&c, &d, "HB TB~!") && d.rest[A] == 2 && d.food == 2 && d.inhand[1] && d.act == 3, "Faehrhaus und Kueche");
    /* 15 Senta: Tausch nur direkt nach ihrem Einsatz, einmal, nur offene Ziele */
    mk(&c, 1, 1, "SKHTT", 0, 0); morning(&c, &d); tisch(&d, 9, 0, 2, 0);
    CHECK(script(&c, &d, "SG <GB>") && d.rest[G] == 2 && d.rest[B] == 8, "Senta tauscht nicht");
    CHECK(!script(&c, &d, "<GB>"), "Senta zweimal");
    mk(&c, 1, 1, "SKHTT", 0, 0); morning(&c, &d); tisch(&d, 9, 0, 2, 0);
    CHECK(script(&c, &d, "SG KG") && !script(&c, &d, "<GB>"), "Tausch nicht direkt nach Senta");
    { Day e; mk(&c, 1, 1, "SKHTT", 0, 0); morning(&c, &e); tisch(&e, 9, 0, 1, 0); CHECK(script(&c, &e, "SB") && !script(&c, &e, "<GB>"), "Tausch mit geschlossenem Ziel"); }
    /* 16 Fristen: Händler, Fischwehr, Treiber samt Bote */
    mk(&c, 0, 6, "KTKTH", 0, 0); morning(&c, &d);
    CHECK(script(&c, &d, "KZ TG") && d.rest[Z] == 0 && d.spoiled[Z], "Haendler bleibt trotz offener Gefahr");
    evening(&c, &d, -1, -1, pl, NULL); CHECK(!(c.got & FL(F_HAENDLER)), "Haendler faelschlich gerettet");
    mk(&c, 0, 4, "KTKTH", 0, 0); c.way = 1; morning(&c, &d);
    CHECK(script(&c, &d, "TA KA") && d.rest[A] == 0 && d.spoiled[A] && d.food == 3, "Fischwehr verdirbt nicht");
    mk(&c, 1, 3, "KTKTH", 0, 0); morning(&c, &d);
    CHECK(script(&c, &d, "KG KG") && d.rest[A] == 4, "Treiber trotz zwei Einsaetzen auf G");
    mk(&c, 1, 3, "KTKTH", 0, 0); morning(&c, &d);
    CHECK(script(&c, &d, "TA KG") && d.spoiled[A] && d.food == 2, "Treiber nehmen Fang nicht");
    mk(&c, 1, 3, "KTKTH", 0, 0); c.have = FL(F_BOTE); morning(&c, &d);
    CHECK(script(&c, &d, "TA TA") && !d.spoiled[A] && script(&c, &d, "KG") && d.rest[A] == 0, "Bote verschiebt nicht");
    /* 17 Erwerb und Tausch: Zuzug vorn, Ersetzen am selben Platz, Fährhaus ab dem nächsten Morgen */
    { Cfg g = {0, 0, H, I, F, 0, 0, 0, 0, 1, 0, 0, 0}; Chap e; setup(&e, &g); e.day = 3; halt(&e, &g); CHECK(e.n == 9 && e.type[(int)e.deck[0]] == F, "Zuzug nicht vorn");
      g.zumode = 2; setup(&e, &g); e.day = 3; halt(&e, &g); CHECK(e.n == 8 && e.type[1] == F, "Ersetzen nicht am selben Platz"); }
    mk(&c, 0, 3, "HTKTK", 0, 0); morning(&c, &d); CHECK(script(&c, &d, "HB TB"), "t17");
    CHECK(!(c.houses & HB(H_FAEHR)), "Faehrhaus zu frueh"); evening(&c, &d, -1, -1, pl, NULL); CHECK(c.houses & HB(H_FAEHR), "Faehrhaus fehlt");
    /* 18 Hauptmann: Essen zählt, letzter bezahlter Punkt ohne Jagdlohn, drei Wunden bei offener Gefahr */
    mk(&c, 0, 8, "KTKTH", 0, 8); morning(&c, &d);
    CHECK(script(&c, &d, "$ $ $ $ $ $ $ $") && d.food == 0 && d.rest[G] == 0, "Abgabe");
    evening(&c, &d, -1, -1, pl, NULL); CHECK(c.got & FL(F_HAUPTMANN), "Hauptmann nicht los");
    mk(&c, 0, 8, "KTKTHKT", 0, 0); morning(&c, &d); evening(&c, &d, -1, -1, pl, NULL); CHECK(wounded(&c) == 3, "Hauptmann drei Wunden");
    /* 19 Lehrfeuer: Einfacher am Feuer bekommt morgen Ilses Lohn, einmal */
    mk(&c, 1, 1, "IKTTH", HB(H_LEHR), 0); morning(&c, &d); tisch(&d, 3, 0, 0, 0);
    CHECK(script(&c, &d, "IG"), "t19"); evening(&c, &d, 1, -1, pl, NULL); CHECK(c.lehr == 1, "Lehrfeuer merkt nicht");
    c.day = 2; morning(&c, &d); tisch(&d, 2, 0, 0, 0); CHECK(script(&c, &d, "KG") && d.food == 8, "Lehrfeuer zahlt nicht");
    /* 20 Mühle und Brunnen: einmal im Kapitel */
    mk(&c, 1, 1, "KTKTH", HB(H_MUEHLE) | HB(H_BRUNNEN), 0); morning(&c, &d); tisch(&d, 0, 0, 6, 0);
    CHECK(script(&c, &d, "TB"), "t20"); c.wound[4] = 1; evening(&c, &d, -1, -1, pl, NULL);
    CHECK(c.muehle == 2 && c.wound[4] == 0 && (c.have & FL(F_BRUNNEN_LEER)), "Muehle oder Brunnen");
    c.day = 2; morning(&c, &d); CHECK(d.rest[B] == 0 && c.muehle == 0, "Muehle uebertraegt nicht");
    /* 21 Fährschuppen und Stapel: offene Reihenfolge legt die Hand unter den Stapel, Feuerkarte zuerst */
    mk(&c, 0, 1, "KTHKTKTI", 0, 5); morning(&c, &d); tisch(&d, 0, 0, 0, 0); evening(&c, &d, 2, -1, pl, NULL);
    c.day = 2; morning(&c, &d); CHECK(c.type[(int)d.hand[0]] == H && c.type[(int)d.hand[3]] == I && d.nh == 5, "Stapelfolge");
    /* 22 Glocke und Zusatzhandlung */
    mk(&c, 1, 8, "KTKTH", 0, 0); c.have = FL(F_GLOCKE); morning(&c, &d); d.act = 0;
    CHECK(!script(&c, &d, "HG@") && script(&c, &d, "KG@") && !script(&c, &d, "TG@"), "Glocke");
    mk(&c, 1, 6, "KTKTH", 0, 0); c.have = FL(F_EXTRA); morning(&c, &d); d.act = 0;
    CHECK(script(&c, &d, "EXTRA KG") && !script(&c, &d, "EXTRA"), "Zusatzhandlung");
    /* 23 Fest: Rückkehr nur bei genauem Treffer, Band erneuert sich, kein Band durch Haushilfe */
    mk(&c, 1, 1, "HKTTU", HB(H_TANZ) | HB(H_GERB), 0); morning(&c, &d); tisch(&d, 2, 0, 4, 2);
    CHECK(script(&c, &d, "FEST HG HB") && d.band[0] && d.act == 3 && d.rest[B] == 0, "Fest Kette");
    CHECK(script(&c, &d, "HZ") && d.act == 3, "Band nach zweitem Treffer");
}

static void neue_regeln(void) {
    Chap c; Day d; const Plan *pl = &PLAENE[1];
    HV_MIN = 0; HV_SKAL = 4; HV_SENTA = 2; HV_ILSE = 2; HV_OTTI = 2; HV_LAGER = 2; HV_SCHIEB = 3; HV_KUECHE = 2; HV_GERB = 2; HV_BESESSEN = 2; HV_BESAB = 3; HV_LEHR = 1; HV_HEIL = 3; HV_MUEHLE = 1; HV_ILSEK = 2; HV_KUNOK = 2; HV_OTTIK = 2; HV_SCHEUNE = 2;
    /* Hälfte: 9 Menschen brauchen 5 Gesunde, Tote zählen in die Grundmenge */
    mk(&c, 1, 1, "KTKTKTKTH", 0, 9); c.wound[0] = c.wound[1] = c.wound[2] = c.wound[3] = 1; morning(&c, &d); tisch(&d, 0, 0, 0, 0);
    CHECK(evening(&c, &d, -1, -1, pl, NULL) == 1, "fuenf von neun gesund muss reichen");
    mk(&c, 1, 1, "KTKTKTKTH", 0, 9); c.wound[0] = c.wound[1] = c.wound[2] = c.wound[3] = 1; c.wound[8] = 2; c.nd = 8; morning(&c, &d); tisch(&d, 0, 0, 0, 0);
    CHECK(evening(&c, &d, -1, -1, pl, NULL) == 0, "Tote senken die Schwelle");
    /* wachsende Wunden: Rest 9 sind 1 + 2 Wunden, Rest 3 ist eine */
    mk(&c, 1, 1, "KTKTKTKTH", 0, 9); morning(&c, &d); tisch(&d, 9, 0, 0, 0); evening(&c, &d, -1, -1, pl, NULL); CHECK(wounded(&c) == 3, "Rest 9 sind drei Wunden");
    mk(&c, 1, 1, "KTKTKTKTH", 0, 9); morning(&c, &d); tisch(&d, 3, 0, 0, 0); evening(&c, &d, -1, -1, pl, NULL); CHECK(wounded(&c) == 1, "Rest 3 ist eine Wunde");
    /* Senta schiebt zwei Punkte, einmal, nur direkt nach ihrem Einsatz, in beide Richtungen */
    mk(&c, 1, 1, "SKHTT", 0, 0); morning(&c, &d); tisch(&d, 9, 0, 3, 0);
    CHECK(script(&c, &d, "SB <GB>") && d.rest[G] == 6 && d.rest[B] == 5, "Senta schiebt nicht");
    CHECK(!script(&c, &d, "<GB>"), "Senta schiebt zweimal");
    mk(&c, 1, 1, "SKHTT", 0, 0); morning(&c, &d); tisch(&d, 9, 0, 3, 0);
    CHECK(script(&c, &d, "SG <BG>") && d.rest[G] == 11 && d.rest[B] == 0, "Schieben Richtung");
    /* Ilse 2 Essen, Ottilie Arbeit 2 */
    mk(&c, 1, 1, "IOKTT", 0, 0); morning(&c, &d); tisch(&d, 2, 0, 2, 0);
    CHECK(script(&c, &d, "IG OB") && d.food == 3 && d.rest[B] == 0 && d.act == 3, "Ilse 2 oder Ottilie 2");
    /* Küche: nur die Person kommt zurück, keine Handlung */
    mk(&c, 1, 1, "TTKKH", HB(H_KUECHE), 0); morning(&c, &d); tisch(&d, 0, 2, 2, 0);
    CHECK(script(&c, &d, "TA!") && d.act == 3 && d.inhand[0] == 1, "Kueche nur Rueckkehr");
    /* Gerberei: Überschuss wird Felle, die Gefahr von morgen beginnt kleiner, höchstens 3, nie unter 1 */
    mk(&c, 1, 1, "FHKTT", HB(H_GERB), 0); morning(&c, &d); tisch(&d, 2, 0, 0, 0);
    CHECK(script(&c, &d, "HG FG^") == 0, "Felle ohne Abschluss"); 
    mk(&c, 1, 1, "FHKTT", HB(H_GERB), 0); morning(&c, &d); tisch(&d, 3, 0, 0, 0);
    CHECK(script(&c, &d, "KG FG^") && d.fell == 3, "Felle hoechstens drei"); evening(&c, &d, -1, -1, pl, NULL);
    c.day = 2; morning(&c, &d); CHECK(d.rest[G] == 6 - 3 && c.fell == 0, "Felle wirken nicht");
    /* Lehrfeuer neu: der Einfache vom Feuer zählt morgen beim ersten Einsatz doppelt, ohne Ilse */
    mk(&c, 1, 1, "KTTHF", HB(H_LEHR), 0); morning(&c, &d); tisch(&d, 0, 0, 0, 0); evening(&c, &d, 0, -1, pl, NULL); CHECK(c.lehr == 0, "Lehrfeuer merkt nicht");
    c.day = 2; morning(&c, &d); tisch(&d, 9, 0, 0, 0); CHECK(script(&c, &d, "KG TG") && d.rest[G] == 9 - 4 - 1, "Lehrfeuer doppelt nur einmal");
    /* Heilhaus neu: verwundete Einfache arbeiten, Besondere nicht */
    mk(&c, 1, 1, "KTTHF", 0, 0); c.have |= FL(F_HEILHAUS); c.wound[0] = c.wound[3] = 1; morning(&c, &d); tisch(&d, 9, 0, 0, 0);
    { Act a; memset(&a, 0, sizeof a); a.kind = A_PLAY; a.tgt = G; a.hi = 0; Day e = d; CHECK(apply(&c, &e, a, NULL) == 1, "verwundeter Knecht arbeitet nicht"); a.hi = 3; e = d; CHECK(apply(&c, &e, a, NULL) == 0, "verwundete Hedda arbeitet"); }
    /* Deichmühle spart eine Portion; neue Häuser: Wachturm, Schmiede, Webstube, Backhaus, Kapelle, Herberge */
    mk(&c, 1, 1, "KTTHF", 0, 0); c.neu = HB(N_WACHT) | HB(N_SCHMIEDE) | HB(N_WEB) | HB(N_BACK); morning(&c, &d); tisch(&d, 5, 3, 0, 0); d.rest[G] = 4;
    CHECK(script(&c, &d, "KG TA") && d.rest[G] == 1 && d.rest[A] == 0 && d.food == 4, "Schmiede Webstube Backhaus");
    mk(&c, 1, 1, "KTKTKTKTH", 0, 9); c.neu = HB(N_KAPELLE); c.wound[0] = c.wound[1] = c.wound[2] = c.wound[3] = c.wound[4] = 1; morning(&c, &d); tisch(&d, 0, 0, 0, 0);
    CHECK(evening(&c, &d, -1, -1, pl, NULL) == 1, "Kapelle senkt die Schwelle nicht");
    mk(&c, 0, 4, "KTKTHIFO", 0, 8); c.way = 1; c.neu = HB(N_HERBERGE); morning(&c, &d); tisch(&d, 0, 0, 0, 0); evening(&c, &d, -1, -1, pl, NULL); CHECK(c.food == 0 && wounded(&c) == 0, "Herberge");
    /* Gründungsrunde: Ilse, Kuno und Ottilie haben Kampf 2; die Scheune ist ein zweiter Feuerplatz für jede Karte */
    mk(&c, 1, 1, "IUOKT", 0, 0); morning(&c, &d); tisch(&d, 9, 0, 0, 0); CHECK(script(&c, &d, "IG UG OG") && d.rest[G] == 3 && d.act == 2, "Kampfwerte der Gruendung");
    mk(&c, 0, 1, "HKTKTKTI", 0, 5); c.have |= FL(F_SCHEUNE); c.wound[0] = 1; morning(&c, &d); tisch(&d, 9, 0, 0, 0); evening(&c, &d, 1, 0, pl, NULL);
    CHECK(c.wound[0] == 0 && c.held == 0 && c.fire == 1 && wounded(&c) == 3 && !(c.have & FL(F_SCHEUNE)), "Scheune als zweiter Feuerplatz");
    /* Unterhalt: der vierte Besondere isst für zwei */
    mk(&c, 0, 4, "KTKTHIFO", 0, 9); c.way = 1; morning(&c, &d); tisch(&d, 0, 0, 0, 0); evening(&c, &d, -1, -1, pl, NULL); CHECK(c.food == 0 && wounded(&c) == 0, "Unterhalt vierter Besonderer");
    mk(&c, 0, 4, "KTKTKHIF", 0, 8); c.way = 1; morning(&c, &d); tisch(&d, 0, 0, 0, 0); evening(&c, &d, -1, -1, pl, NULL); CHECK(c.food == 0 && wounded(&c) == 0, "drei Besondere essen normal");
    /* Lager gibt zwei Essen */
    mk(&c, 0, 7, "TTKKH", 0, 20); morning(&c, &d); CHECK(script(&c, &d, "TB TB"), "l1"); evening(&c, &d, -1, -1, pl, NULL); CHECK(c.food == 20 + 2 - 5, "Lager");
}

static void stand_1612(void) { HV_VORHUT = 0; HV_WALD = 8; HV_SLEER = 0; HV_OTTIF = 0; HV_OTTI = 2; HV_SCHN = 1; HV_WEBK = 0; HV_SCHMT = 0; HV_BACKEX = 0; HV_WACHTAB = 0; JMUL = 130; }
/* Proben vom 17.12.2026: die Schalter für Senta, Ottilie, Bauten und Waldweg (jeweils Probe, danach zurück auf den Grundwert) */
static void proben_fuenf(void) {
    Chap c; Day d;
    /* Senta: einen Punkt stehen lassen */
    HV_SLEER = 1; mk(&c, 1, 1, "SKHTT", 0, 0); morning(&c, &d); tisch(&d, 9, 0, 3, 0);
    CHECK(script(&c, &d, "SG <BG>") && d.rest[B] == 1 && d.rest[G] == 10, "Senta laesst einen Punkt stehen");
    mk(&c, 1, 1, "SKHTT", 0, 0); morning(&c, &d); tisch(&d, 9, 0, 1, 0);
    CHECK(script(&c, &d, "SG") && !script(&c, &d, "<BG>"), "Senta schiebt den letzten Punkt"); HV_SLEER = 0;
    /* Senta: leergeschobenes Ziel gibt keinen Lohn */
    HV_SLEER = 2; mk(&c, 1, 1, "SKHTT", 0, 0); morning(&c, &d); tisch(&d, 9, 0, 3, 0);
    CHECK(script(&c, &d, "SG <BG>") && d.rest[B] == 0 && !done_t(&d, B), "leergeschoben gibt Lohn"); HV_SLEER = 0;
    mk(&c, 1, 1, "SKHTT", 0, 0); morning(&c, &d); tisch(&d, 9, 0, 3, 0);
    CHECK(script(&c, &d, "SG <BG>") && done_t(&d, B), "Grundstellung: leergeschoben zaehlt");
    /* Senta: Gefahr ausgenommen; nur vom eigenen Ziel weg */
    HV_SGEF = 1; mk(&c, 1, 1, "SKHTT", 0, 0); morning(&c, &d); tisch(&d, 9, 4, 3, 0);
    CHECK(script(&c, &d, "SB") && !script(&c, &d, "<GB>") && !script(&c, &d, "<BG>") && script(&c, &d, "<AB>") && d.rest[A] == 1 && d.rest[B] == 5, "Gefahr ausgenommen"); HV_SGEF = 0;
    HV_SEIGEN = 1; mk(&c, 1, 1, "SKHTT", 0, 0); morning(&c, &d); tisch(&d, 9, 4, 3, 0);
    CHECK(script(&c, &d, "SG") && !script(&c, &d, "<AB>") && script(&c, &d, "<GA>") && d.rest[G] == 5 && d.rest[A] == 7, "nur vom eigenen Ziel"); HV_SEIGEN = 0;
    /* Ottilie: der nächste Abschluss nach ihr erstattet */
    HV_OTTIF = 1; mk(&c, 1, 1, "OHKTT", 0, 0); morning(&c, &d); tisch(&d, 4, 0, 6, 0); d.act = 3;
    CHECK(script(&c, &d, "OG") && d.act == 2 && script(&c, &d, "KG") && d.act == 2, "Vorarbeit erstattet nicht");
    CHECK(script(&c, &d, "TB") && d.act == 1, "Vorarbeit gilt nur fuer den naechsten Einsatz");
    /* Ottilie: kostenlos, wo heute schon jemand war */
    HV_OTTIF = 2; mk(&c, 1, 1, "OHKTT", 0, 0); morning(&c, &d); tisch(&d, 9, 0, 2, 0); d.act = 1;
    CHECK(script(&c, &d, "KG") && d.act == 0 && !script(&c, &d, "OB") && script(&c, &d, "OG") && d.rest[G] == 5, "Ottilie hilft nicht kostenlos");
    mk(&c, 1, 1, "OHKTT", 0, 0); morning(&c, &d); tisch(&d, 9, 0, 2, 0); d.act = 2;
    CHECK(script(&c, &d, "OB") && d.act == 1, "Ottilie erstattet trotz Probe 2");
    /* Ottilie: kostenlos auf Arbeit */
    HV_OTTIF = 3; mk(&c, 1, 1, "OHKTT", 0, 0); morning(&c, &d); tisch(&d, 9, 0, 6, 0); d.act = 0;
    CHECK(script(&c, &d, "OB") && d.rest[B] == 4, "Ottilie auf Arbeit nicht kostenlos");
    mk(&c, 1, 1, "OHKTT", 0, 0); morning(&c, &d); tisch(&d, 9, 0, 6, 0); d.act = 0; CHECK(!script(&c, &d, "OG"), "Ottilie auf Gefahr kostenlos"); HV_OTTIF = 0;
    /* Webstube nur Knechte, Schmiede nur Tagelöhnerinnen, Backhaus nur genau, Wachturm ab 6 */
    HV_WEBK = HV_SCHMT = 1; mk(&c, 1, 1, "KKTTH", 0, 0); c.neu = HB(N_SCHMIEDE) | HB(N_WEB); morning(&c, &d); tisch(&d, 9, 9, 0, 0); d.act = 4;
    CHECK(script(&c, &d, "KG TA KA TG") && d.rest[G] == 5 && d.rest[A] == 5, "Webstube oder Schmiede eingeschraenkt"); HV_WEBK = HV_SCHMT = 0;
    HV_BACKEX = 1; mk(&c, 1, 1, "KTTHF", 0, 0); c.neu = HB(N_BACK); morning(&c, &d); tisch(&d, 0, 1, 0, 0); CHECK(script(&c, &d, "TA") && d.food == 1, "Backhaus ungenau");
    mk(&c, 1, 1, "KTTHF", 0, 0); c.neu = HB(N_BACK); morning(&c, &d); tisch(&d, 0, 2, 0, 0); CHECK(script(&c, &d, "TA") && d.food == 3, "Backhaus genau"); HV_BACKEX = 0;
    HV_WACHTAB = 6; mk(&c, 0, 1, "KTTHF", 0, 0); c.neu = HB(N_WACHT); morning(&c, &d); CHECK(d.rest[G] == 4, "Wachturm unter 6");
    mk(&c, 0, 8, "KTTHF", 0, 0); c.neu = HB(N_WACHT); morning(&c, &d); CHECK(d.rest[G] == 7, "Wachturm ab 6"); HV_WACHTAB = 0;
    HV_SCHMT = 2; mk(&c, 1, 1, "KKTTH", 0, 0); c.neu = HB(N_SCHMIEDE); morning(&c, &d); tisch(&d, 9, 0, 0, 0); d.act = 4;
    CHECK(script(&c, &d, "KG TG") && d.rest[G] == 5, "Schmiede nur Knechte"); HV_SCHMT = 0;
    HV_SCHMT = 3; mk(&c, 1, 1, "KKTTH", 0, 0); c.neu = HB(N_SCHMIEDE); morning(&c, &d); tisch(&d, 9, 0, 0, 0); d.act = 4;
    CHECK(script(&c, &d, "HG KG") && d.rest[G] == 1, "Schmiede erster Einsatz"); HV_SCHMT = 0;
    HV_BACKEX = 2; mk(&c, 1, 1, "KTTHF", 0, 0); c.neu = HB(N_BACK); morning(&c, &d); tisch(&d, 2, 2, 0, 0); CHECK(script(&c, &d, "TA") && d.food == 2, "Backhaus bei offener Gefahr");
    mk(&c, 1, 1, "KTTHF", 0, 0); c.neu = HB(N_BACK); morning(&c, &d); tisch(&d, 2, 2, 0, 0); CHECK(script(&c, &d, "KG TA") && d.food == 4, "Backhaus nach der Gefahr");
    HV_BACKEX = 3; mk(&c, 1, 1, "KTTHF", 0, 0); c.neu = HB(N_BACK); morning(&c, &d); tisch(&d, 2, 2, 0, 0); CHECK(script(&c, &d, "KG TA") && d.food == 3, "Backhaus nicht beim ersten Einsatz");
    mk(&c, 1, 1, "KTTHF", 0, 0); c.neu = HB(N_BACK); morning(&c, &d); tisch(&d, 2, 2, 0, 0); CHECK(script(&c, &d, "TA") && d.food == 3, "Backhaus beim ersten Einsatz"); HV_BACKEX = 0;
    { const Plan *pl = &PLAENE[0]; HV_KAP = 1; mk(&c, 1, 1, "KTKTKTKTH", 0, 9); c.neu = HB(N_KAPELLE); c.wound[0] = c.wound[1] = c.wound[2] = c.wound[3] = 1; c.wound[4] = 2; morning(&c, &d); tisch(&d, 0, 0, 0, 0);
      CHECK(evening(&c, &d, -1, -1, pl, NULL) == 0, "Kapelle wirkt trotz eines Toten"); HV_KAP = 0; }
    /* Waldweg */
    { int8_t r[4]; mk(&c, 1, 6, "KTTHF", 0, 0); c.way = 1; row(&c, 6, r); CHECK(r[G] == 8, "Waldweg 8"); HV_WALD = 10; row(&c, 6, r); CHECK(r[G] == 10, "Waldweg 10"); HV_WALD = 8; }
    /* Scheune zweimal je Kapitel */
    { const Plan *pl = &PLAENE[0]; mk(&c, 0, 1, "HKTKTKTI", 0, 5); c.have |= FL(F_SCHEUNE); c.schn = 2; morning(&c, &d); tisch(&d, 0, 0, 0, 0); evening(&c, &d, 1, 0, pl, NULL);
      CHECK((c.have & FL(F_SCHEUNE)) && c.schn == 1, "Scheune zweimal: nach dem ersten Mal weg"); }
}

/* Die Grundstellung selbst: was ohne Schalter gilt */
static void grundstellung_1712(void) {
    Chap c; Day d; const Plan *pl = &PLAENE[0]; int8_t r[4];
    mk(&c, 1, 1, "SKHTT", 0, 0); morning(&c, &d); tisch(&d, 9, 0, 3, 0);
    CHECK(script(&c, &d, "SG <BG>") && d.rest[B] == 1 && d.rest[G] == 10, "Grundstellung: Senta laesst einen Punkt");
    mk(&c, 1, 1, "OHKTT", 0, 0); morning(&c, &d); tisch(&d, 9, 0, 6, 0); d.act = 1;
    CHECK(script(&c, &d, "KG OG") && d.rest[G] == 5 && d.act == 0 && !script(&c, &d, "TB"), "Grundstellung: Ottilie hilft kostenlos");
    mk(&c, 1, 1, "OHKTT", 0, 0); morning(&c, &d); tisch(&d, 9, 0, 3, 0); d.act = 2;
    CHECK(script(&c, &d, "OB") && d.rest[B] == 0 && d.act == 1, "Grundstellung: Ottilie Arbeit 3, keine Erstattung");
    mk(&c, 0, 1, "HKTKTKTI", 0, 5); c.have |= FL(F_SCHEUNE); c.schn = HV_SCHN; morning(&c, &d); tisch(&d, 0, 0, 0, 0); evening(&c, &d, 1, 0, pl, NULL);
    CHECK((c.have & FL(F_SCHEUNE)) && c.held == 0, "Grundstellung: Scheune jeden Abend");
    mk(&c, 1, 6, "KTTHF", 0, 0); row(&c, 6, r); CHECK(r[G] == 14, "Grundstellung: Vorhut 14"); c.way = 1; row(&c, 6, r); CHECK(r[G] == 11, "Grundstellung: Waldweg 11");
    JAHRREGEL = 1; mk(&c, 1, 6, "KTTHF", 0, 0); row(&c, 6, r); CHECK(r[G] == 14, "Vorhut waechst nicht mit"); row(&c, 3, r); CHECK(r[G] == 9, "Winter Tag 3 mal 1,3");
    c.ch = 0; row(&c, 8, r); CHECK(r[G] == 8, "Fruehling bleibt"); JAHRREGEL = 0;
    mk(&c, 1, 1, "KKTTH", 0, 0); c.neu = HB(N_SCHMIEDE) | HB(N_WEB) | HB(N_BACK); morning(&c, &d); tisch(&d, 6, 4, 0, 0); d.act = 4;
    CHECK(script(&c, &d, "KG KG TA") && d.rest[G] == 1 && d.rest[A] == 2 && script(&c, &d, "TA") && d.food == 4, "Grundstellung: Schmiede, Webstube, Backhaus bei offener Gefahr");
    mk(&c, 1, 1, "KKTTH", 0, 0); c.neu = HB(N_WEB) | HB(N_BACK); morning(&c, &d); tisch(&d, 2, 2, 0, 0); d.act = 4;
    CHECK(script(&c, &d, "KG KA") && d.food == 4, "Grundstellung: Knecht webt, Backhaus nach der Gefahr");
    mk(&c, 0, 1, "KTTHF", 0, 0); c.neu = HB(N_WACHT); morning(&c, &d); CHECK(d.rest[G] == 4, "Grundstellung: Wachturm unter 8");
    mk(&c, 0, 8, "KTTHF", 0, 0); c.neu = HB(N_WACHT); morning(&c, &d); CHECK(d.rest[G] == 7, "Grundstellung: Wachturm ab 8");
}

static void sommer_herbst(void) {
    Chap c; Day d; const Plan *pl = &PLAENE[1];
    /* zweite Rittergruppe: Z zählt Kampf, Kuno ist dort kostenlos, Falk verdoppelt je Gruppe getrennt */
    mk(&c, 2, 8, "KFUTT", 0, 5); morning(&c, &d); CHECK(d.rest[G] == 10 && d.rest[Z] == 6, "Ritterzeile");
    d.act = 2; CHECK(script(&c, &d, "UZ KG FZ") && d.rest[Z] == 0 && d.rest[G] == 8 && d.act == 0 && d.food == 6, "zweite Gruppe");
    evening(&c, &d, -1, -1, pl, NULL); CHECK((c.got & FL(F_RITTER2)) && !(c.got & FL(F_RITTER1)) && wounded(&c) == 4, "Ritter am Weg offen: 2 + 2 Wunden");
    mk(&c, 2, 8, "KFUTT", 0, 5); c.got |= FL(F_TRECK); morning(&c, &d); CHECK(script(&c, &d, "KG"), "s2"); evening(&c, &d, -1, -1, pl, NULL); CHECK(c.food == 3, "Treck halbiert den Raub");
    /* Plünderer nehmen nach dem zweiten Einsatz zwei Essen, wenn die Gefahr steht */
    mk(&c, 2, 1, "KTTKH", 0, 5); morning(&c, &d); CHECK(script(&c, &d, "TA TA") && d.food == 5 + 3 - 2, "Pluenderer");
    mk(&c, 2, 1, "KTTKH", 0, 5); morning(&c, &d); CHECK(script(&c, &d, "HG KG") && d.food == 6, "Pluenderer bei gehaltener Gefahr");
    /* Brücke: Z ist Arbeit, beide Seiten nötig */
    mk(&c, 2, 6, "TTKKH", 0, 5); morning(&c, &d); CHECK(script(&c, &d, "TZ TZ") && d.rest[Z] == 0, "andere Seite zaehlt Arbeit");
    evening(&c, &d, -1, -1, pl, NULL); CHECK(!(c.got & FL(F_SBRUECKE)), "halbe Bruecke zaehlt");
    /* Sägewerk: erster Einsatz auf Arbeit zwei mehr, einmal am Tag */
    mk(&c, 3, 2, "TTKKH", 0, 5); c.have |= FL(F_SAEGE); morning(&c, &d); tisch(&d, 0, 0, 9, 0); CHECK(script(&c, &d, "TB TB") && d.rest[B] == 9 - 4 - 2, "Saegewerk");
    /* Befunde des Prüfers vom 16.12.2026: Sägewerk gilt für A und B und nur für den ersten Arbeitseinsatz des Tages */
    mk(&c, 3, 2, "TTKKH", 0, 0); c.have |= FL(F_SAEGE); morning(&c, &d); tisch(&d, 0, 8, 9, 0);
    CHECK(script(&c, &d, "TA TB") && d.rest[A] == 4 && d.rest[B] == 7, "Saegewerk auf Versorgung");
    /* Fährhaus gibt den Arbeitswert der Person weiter, Ottilie also 2 */
    mk(&c, 1, 1, "OTKKH", HB(H_FAEHR), 0); morning(&c, &d); tisch(&d, 0, 2, 5, 0);
    CHECK(script(&c, &d, "OA~") && d.rest[B] == 3, "Faehrhaus mit Ottilie");
    /* Plünderer nehmen auch bei vorzeitigem Tagesende */
    mk(&c, 2, 1, "KTTKH", 0, 5); morning(&c, &d); CHECK(script(&c, &d, "TA") && d.food == 7, "p1"); evening(&c, &d, -1, -1, pl, NULL); CHECK(c.food == 5, "Pluenderer bei fruehem Ende");
    /* Seuche trifft zuerst, wer am offenen Ziel half */
    mk(&c, 3, 2, "KTKTKTHI", 0, 5); morning(&c, &d); CHECK(script(&c, &d, "TZ"), "s"); evening(&c, &d, -1, -1, pl, NULL); CHECK(c.wound[1] == 1 && wounded(&c) == 1, "Seuche trifft Helfer");
    /* Leihgabe: sechs Karten, einmal */
    mk(&c, 2, 2, "KTKTKTHI", 0, 5); c.have |= FL(F_ZOLL); morning(&c, &d); CHECK(d.nh == 6 && !(c.have & FL(F_ZOLL)), "Leihgabe");
    /* erster Frost: das Feuer heilt nicht, schützt aber */
    mk(&c, 3, 4, "KTKTKTHI", 0, 20); c.wound[0] = 1; morning(&c, &d); tisch(&d, 0, 0, 0, 0); evening(&c, &d, 0, -1, pl, NULL); CHECK(c.wound[0] == 1 && c.fire == 0, "Frost");
    /* Gestrandete: ein Mensch mehr, vorn im Stapel, isst mit */
    mk(&c, 3, 4, "KTKTKTHI", 0, 20); morning(&c, &d); CHECK(script(&c, &d, "KZ"), "s9"); evening(&c, &d, -1, -1, pl, NULL);
    CHECK(c.n == 9 && c.type[(int)c.deck[0]] == T && c.food == 20 - 9, "Gestrandete");
    /* Seuche: offenes Z im kranken Dorf kostet eine Wunde */
    mk(&c, 3, 2, "KTKTKTHI", 0, 5); morning(&c, &d); evening(&c, &d, -1, -1, pl, NULL); CHECK(wounded(&c) == 1, "Seuche");
    /* Deichmühle: Mahlzeit kostet zwei weniger */
    mk(&c, 3, 7, "KTKTKTHI", 0, 7); c.got |= FL(F_DEICHMUEHLE); morning(&c, &d); tisch(&d, 0, 0, 0, 0); evening(&c, &d, -1, -1, pl, NULL); CHECK(c.food == 0 && wounded(&c) == 0, "Deichmuehle");
}

static void line(const Cfg *g, int ok, const Chap *c, const Stat *s) {
    printf("%d,%d,%c,%c,%c,%d,%d,%d,%d,%s,%d,%u,%llu,", g->ch, g->hof, TL[g->p1], TL[g->p2], g->zu < 0 ? '-' : TL[g->zu], g->zumode, g->way, g->kt, g->markt, PLAENE[g->plan].name, g->drawmode, g->houses, (unsigned long long)g->seed);
    printf("%d,%d,%llu,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,", ok, s->lostday, (unsigned long long)c->got, s->wd, s->wh, s->deaths, c->food, s->foodmeal[0], s->foodmeal[1], s->minfood, s->fires, s->fire_wund, s->fire_bes, s->fire_einf, s->plays, s->maxkette, s->festtag, healthy(c));
    for (int h = 0; h < NHAUS; h++) printf("%d,%d,", s->hposs[h], s->hused[h]);
    printf("%d,%llx", s->limit, (unsigned long long)s->loghash);
    for (int k = 0; k < 8; k++) printf(",%llx", (unsigned long long)s->dayhash[k]);
    printf("\n");
}
static void runline(Cfg *g) { Chap c; Stat s; int ok = run(g, &c, &s); line(g, ok, &c, &s); }

int main(int argc, char **argv) {
    HT = malloc(HSZ * sizeof *HT); HG = calloc(HSZ, sizeof *HG);
    if (getenv("HV_ACT")) HV_ACT = atoi(getenv("HV_ACT"));
    if (getenv("HV_GMUL")) { HV_GMUL = atoi(getenv("HV_GMUL")); GMULFEST = 1; }
    if (getenv("HV_GFRUEH")) GFRUEH = atoi(getenv("HV_GFRUEH"));
    { static const char *nm[] = {"HV_MIN", "HV_SKAL", "HV_FAUL", "HV_SENTA", "HV_ILSE", "HV_FALK", "HV_LAGER", "HV_OTTI", "HV_SCHIEB", "HV_KUECHE", "HV_GERB"}; int *pv[] = {&HV_MIN, &HV_SKAL, &HV_FAUL, &HV_SENTA, &HV_ILSE, &HV_FALK, &HV_LAGER, &HV_OTTI, &HV_SCHIEB, &HV_KUECHE, &HV_GERB};
      for (int k = 0; k < 11; k++) if (getenv(nm[k])) *pv[k] = atoi(getenv(nm[k])); }
    if (getenv("HV_ERSATZ")) HV_ERSATZ = atoi(getenv("HV_ERSATZ"));
    if (getenv("HV_BESESSEN")) HV_BESESSEN = atoi(getenv("HV_BESESSEN"));
    if (getenv("HV_BESAB")) HV_BESAB = atoi(getenv("HV_BESAB"));
    { static const char *nm[] = {"HV_MUEHLE", "HV_HEIL", "HV_LEHR", "HV_GABE2", "HV_NEU", "HV_ILSEK", "HV_KUNOK", "HV_OTTIK", "HV_SCHEUNE", "SCHEUNE_NUR_FRUEHLING"}; int *pv[] = {&HV_MUEHLE, &HV_HEIL, &HV_LEHR, &HV_GABE2, &HV_NEU, &HV_ILSEK, &HV_KUNOK, &HV_OTTIK, &HV_SCHEUNE, &SCHEUNE_NUR_FRUEHLING};
      for (int k = 0; k < 10; k++) if (getenv(nm[k])) *pv[k] = atoi(getenv(nm[k])); }
    if (getenv("HV_BESMAHL")) HV_BESMAHL = atoi(getenv("HV_BESMAHL"));
    if (getenv("HV_GABE")) HV_GABE = atoi(getenv("HV_GABE"));
    if (getenv("HV_MARKT")) HV_MARKT = atoi(getenv("HV_MARKT"));
    if (getenv("HV_ZAEH")) HV_ZAEH = atoi(getenv("HV_ZAEH"));
    if (getenv("HV_HAUSKNECHT")) HV_HAUSKNECHT = atoi(getenv("HV_HAUSKNECHT"));
    if (getenv("HV_MEHR")) HV_MEHR = atoi(getenv("HV_MEHR"));
    if (getenv("HV_OHNEFEUER")) HV_OHNEFEUER = atoi(getenv("HV_OHNEFEUER"));
    if (getenv("HV_STAND") && atoi(getenv("HV_STAND")) == 1612) stand_1612();
    if (getenv("HV_KAP")) HV_KAP = atoi(getenv("HV_KAP"));
    if (getenv("HV_OTTI")) HV_OTTI = atoi(getenv("HV_OTTI"));
    { static const char *nm[] = {"HV_VORHUT", "HV_SLEER", "HV_SGEF", "HV_SEIGEN", "HV_OTTIF", "HV_SCHN", "HV_WEBK", "HV_SCHMT", "HV_BACKEX", "HV_WACHTAB", "HV_WALD"}; int *pv[] = {&HV_VORHUT, &HV_SLEER, &HV_SGEF, &HV_SEIGEN, &HV_OTTIF, &HV_SCHN, &HV_WEBK, &HV_SCHMT, &HV_BACKEX, &HV_WACHTAB, &HV_WALD};
      for (int k = 0; k < 11; k++) if (getenv(nm[k])) *pv[k] = atoi(getenv(nm[k])); }
    const char *m = argc > 1 ? argv[1] : "test";
    if (!strcmp(m, "test")) {
        VERB = argc > 2;
        int o_[11] = {HV_VORHUT, HV_WALD, HV_SLEER, HV_OTTIF, HV_OTTI, HV_SCHN, HV_WEBK, HV_SCHMT, HV_BACKEX, HV_WACHTAB, JMUL};
        stand_1612();                 /* alle älteren Prüfungen laufen auf dem Stand vor dem 17.12.2026 */
        alter_entwurf();              /* Referenzwege und Regeltests prüfen das ursprüngliche Spielblatt */
        regression(); int r = CHECKS; regeltests();
        neue_regeln();
        sommer_herbst();
        proben_fuenf();
        HV_VORHUT = o_[0]; HV_WALD = o_[1]; HV_SLEER = o_[2]; HV_OTTIF = o_[3]; HV_OTTI = o_[4]; HV_SCHN = o_[5]; HV_WEBK = o_[6]; HV_SCHMT = o_[7]; HV_BACKEX = o_[8]; HV_WACHTAB = o_[9]; JMUL = o_[10];
        grundstellung_1712();
        printf("%s %d/%d (Referenzwege %d, Regeln %d)\n", FAILS ? "TESTS FEHLGESCHLAGEN" : "TESTS OK", CHECKS - FAILS, CHECKS, r, CHECKS - r);
        return FAILS != 0;
    }
    /* show ch hof p1 p2 zu zumode way kt markt plan drawmode houses seed */
    if (!strcmp(m, "show") || !strcmp(m, "one")) {
        if (argc < 15) { fprintf(stderr, "show ch hof p1 p2 zu zumode way kt markt plan drawmode houses seed\n"); return 2; }
        Cfg g = {atoi(argv[2]), atoi(argv[3]), (int)(strchr(TL, argv[4][0]) - TL), (int)(strchr(TL, argv[5][0]) - TL), argv[6][0] == '-' ? -1 : (int)(strchr(TL, argv[6][0]) - TL),
                 atoi(argv[7]), atoi(argv[8]), atoi(argv[9]), atoi(argv[10]), atoi(argv[11]), atoi(argv[12]), (uint32_t)strtoul(argv[13], 0, 0), strtoull(argv[14], 0, 0)};
        if (!strcmp(m, "one")) { runline(&g); return 0; }
        VERB = 1; Chap c; Stat s; int ok = run(&g, &c, &s);
        printf("%s  Essen %d  gesund %d/%d  Wunden %d (Hunger %d) Tote %d  Gewinne:", ok ? "UEBERSTANDEN" : "VERLOREN", c.food, healthy(&c), living(&c), s.wd + s.wh, s.wh, s.deaths);
        for (int f = 0; f < NFLAG; f++) if ((c.got & FL(f)) && FN[f][0]) printf(" %s", FN[f]);
        printf("\nHaeuser genutzt:"); for (int h = 0; h < NHAUS; h++) if (s.hused[h]) printf(" %s x%d", HN[h], s.hused[h]); printf("\n");
        return 0;
    }
    /* grid <fruehling|winter|haeuser> N teil von  -> CSV auf stdout */
    int N = argc > 2 ? atoi(argv[2]) : 20, teil = argc > 3 ? atoi(argv[3]) : 0, von = argc > 4 ? atoi(argv[4]) : 1, teil0 = teil;
    long nr = 0;
#define LAUF(g) do { for (int dm = 0; dm < 3; dm++) for (int sd = 0; sd < (dm ? N : 1); sd++) { g.drawmode = dm; g.seed = sd + 1; runline(&g); } } while (0)
    if (!strcmp(m, "fruehling")) {
        static const int P1[3] = {H, O, F}, P2[3] = {I, U, S}, ZU[3] = {O, F, U};
        for (int hof = 0; hof < 3; hof++) for (int a = 0; a < 3; a++) for (int b = 0; b < 3; b++) for (int z = -1; z < 3; z++) for (int zm = 0; zm < 3; zm++) for (int way = 0; way < 2; way++) for (int pl = 0; pl < NPLAN; pl++) {
            if (z < 0 && zm) continue;
            if (z >= 0 && (ZU[z] == P1[a] || ZU[z] == P2[b])) continue;
            if (nr++ % von != teil) continue;
            Cfg g = {0, hof, P1[a], P2[b], z < 0 ? -1 : ZU[z], zm, way, 0, 0, pl, 0, 0, 0};
            LAUF(g);
        }
    } else if (!strcmp(m, "winter")) {
        uint32_t all = (1u << NHAUS) - 1, ref = HB(H_KUECHE) | HB(H_TOPF) | HB(H_TANZ);
        uint32_t sets[40]; int ns = 0;
        sets[ns++] = all; sets[ns++] = 0; sets[ns++] = ref; sets[ns++] = all & ~(HB(H_KUECHE) | HB(H_TOPF));
        for (int h = 0; h < NHAUS; h++) sets[ns++] = all & ~HB(h);
        for (int h = 0; h < NHAUS; h++) sets[ns++] = HB(h);
        for (int si = 0; si <= ns; si++) for (int kt = 0; kt < 2; kt++) for (int mk_ = 0; mk_ < 3; mk_++) for (int way = 0; way < 2; way++) for (int pl = 0; pl < NPLAN; pl++) {
            int ohne_senta = si == ns;                    /* Gegenprobe: Tagelöhnerin statt Senta, alle Häuser */
            uint32_t hs = ohne_senta ? all : sets[si];
            if (si >= 1 && (kt || mk_)) continue;        /* Dorfvarianten nur mit allen Häusern, Hausproben am Referenzdorf */
            if (nr++ % von != teil) continue;
            Cfg g = {1, 0, H, ohne_senta ? T : S, -1, 0, way, kt, mk_, pl, 0, hs, 0};
            for (int dm = 0; dm < 3; dm++) { if (dm == 1 && si >= 4) continue; for (int sd = 0; sd < (dm ? N : 1); sd++) { g.drawmode = dm; g.seed = sd + 1; runline(&g); } }
        }
    } else if (!strcmp(m, "winterkurz")) {             /* Gegenproben: drei Ausstattungen, beide Wege, drei Pläne, Start gemischt */
        uint32_t all = (1u << NHAUS) - 1, sets[3] = {all, HB(H_KUECHE) | HB(H_TOPF) | HB(H_TANZ), 0};
        for (int si = 0; si < 3; si++) for (int p2 = 0; p2 < 2; p2++) for (int way = 0; way < 2; way++) for (int pl = 0; pl < NPLAN; pl++) {
            if (nr++ % von != teil) continue;
            Cfg g = {1, 0, H, p2 ? T : S, -1, 0, way, 0, 0, pl, 2, sets[si], 0};
            for (int sd = 0; sd < N; sd++) { g.seed = sd + 1; runline(&g); }
        }
    } else if (!strcmp(m, "hausprobe")) {              /* jedes Haus einzeln weglassen, Start gemischt; für Gegenproben */
        uint32_t all = (1u << NHAUS) - 1;
        for (int si = -2; si < NHAUS; si++) for (int way = 0; way < 2; way++) for (int pl = 0; pl < NPLAN; pl++) {
            if (nr++ % von != teil) continue;
            Cfg g = {1, 0, H, S, -1, 0, way, 0, 0, pl, 2, si == -2 ? all : si == -1 ? 0 : all & ~HB(si), 0};
            for (int sd = 0; sd < N; sd++) { g.seed = sd + 1; runline(&g); }
        }
    } else if (!strcmp(m, "jahr") || !strcmp(m, "jahrzeig")) {
        /* jahr N teil von: zufällig gezogene Dörfer, Wege und Bauwahlen, je Startwert drei Pläne (gepaart). Zwei getrennte Zufallsströme. */
        static const int P1[3] = {H, O, F}, P2[3] = {I, U, S};
        int zeig = m[4] == 'z'; if (zeig) { VERB = 1; von = 1; teil = 0; }
        for (int i = zeig ? N : 0; i < (zeig ? N + 1 : N); i++) {
            if (i % von != teil) continue;
            uint64_t z = 0xABCDEFull + (uint64_t)i * 7919;
            Jahr j; memset(&j, 0, sizeof j);
            j.hof = rnd(&z) % 3; j.p1 = P1[rnd(&z) % 3]; { static const int POL_[4] = {0, 3, 5, 1}; int ps = getenv("HV_POLSATZ") ? atoi(getenv("HV_POLSATZ")) : 4;   /* 3 und 5: frühere Regelsätze mit Ersetzen, für alte Berichte */
              j.p2 = P2[rnd(&z) % 3]; uint64_t w = rnd(&z); j.pol = ps == 4 ? POL_[w % 4] : (int)(w % ps); }   /* 0 niemand, 3 einmal, 5 zweimal, 1 dreimal dazunehmen; 2 und 4 (ersetzen) nur noch über HV_POL */
            { const char *e;   /* HV_P1, HV_P2, HV_HOF legen die Gründung fest (für Proben an einem Menschen oder Hof) */
              if ((e = getenv("HV_P1")) && strchr(TL, e[0])) j.p1 = (int)(strchr(TL, e[0]) - TL);
              if ((e = getenv("HV_P2")) && strchr(TL, e[0])) j.p2 = (int)(strchr(TL, e[0]) - TL);
              if ((e = getenv("HV_HOF"))) j.hof = atoi(e); }
            for (int k = 0; k < 4; k++) j.way[k] = rnd(&z) % 2;
            j.bau1 = rnd(&z) % 2; j.bau2 = rnd(&z) % 2; j.seed = i + 1;
            { int rest[6], nr_ = 0; static const int SP_[6] = {H, I, O, U, F, S};
              for (int k = 0; k < 6; k++) if (SP_[k] != j.p1 && SP_[k] != j.p2) rest[nr_++] = SP_[k];
              for (int k = nr_ - 1; k > 0; k--) { int q = rnd(&z) % (k + 1); int t = rest[k]; rest[k] = rest[q]; rest[q] = t; }
              for (int k = 0; k < 4; k++) j.zu[k] = rest[k]; }
            MARKTAN = !(getenv("HV_POLSATZ") || getenv("HV_POL") || getenv("HV_OHNEMARKT"));
            { uint64_t w2 = z ^ 0x5151; j.ziel = 3 + rnd(&w2) % 3; j.mwahl = 0; (void)rnd(&w2); }   /* Markt nur mit Häusern (Zusage 16.12.2026); HV_MWAHL=1 stellt die Menschenwahl wieder her */      /* eigener Strom, damit ältere Reihen gleich bleiben */
            if (getenv("HV_ZIEL")) j.ziel = atoi(getenv("HV_ZIEL"));
            if (getenv("HV_MWAHL")) j.mwahl = atoi(getenv("HV_MWAHL"));
            if (MARKTAN) j.pol = j.ziel * 10 + j.mwahl;
            if (getenv("HV_POL")) j.pol = atoi(getenv("HV_POL"));
            if (getenv("HV_AUSB")) j.ausb = atoi(getenv("HV_AUSB"));
            for (int pl = (zeig ? teil0 : 0); pl < (zeig ? teil0 + 1 : NPLAN); pl++) {
                j.plan = pl;
                Chap c; Stat st; int essen[4] = {0}, gesund[4] = {0}, leute[4] = {0}; uint64_t got4[4] = {0};
                int e = jahr(&j, &c, &st, essen, gesund, leute, got4);
                if (zeig) { printf("%s nach %s\n", e == 4 ? "JAHR GESCHAFFT" : "VERLOREN im", e == 4 ? "dem Winter" : KN[e]); continue; }
                printf("J,%d,%s,%d,%c,%c,%d,%d,%d,%d,%d,%d,%d,%c%c%c,%d,%d,%d,%d,%d,%d,%d,%d,%u,%llu", i, PLAENE[pl].name, j.hof, TL[j.p1], TL[j.p2], j.pol, j.way[0], j.way[1], j.way[2], j.way[3], j.bau1, j.bau2,
                       TL[j.zu[0]], TL[j.zu[1]], TL[j.zu[2]], e, st.lostday, c.n, living(&c), healthy(&c), st.deaths, st.wd, st.wh, c.houses | c.besitz, (unsigned long long)c.got);
                for (int k = 0; k < 4; k++) printf(",%d,%d,%d", essen[k], gesund[k], leute[k]);
                printf(",%d,%d,%d,%d,%u\n", st.fires, st.fire_wund, st.maxkette, st.limit, c.neu);
            }
        }
    } else if (!strcmp(m, "gold")) {                   /* gold N: N Frühlingskapitel des Jahres als Vergleichsläufe, eine JSON-Zeile je Tag, davor eine Kopfzeile je Lauf */
        static const int P1[3] = {H, O, F}, P2[3] = {I, U, S}, ZUG[6] = {H, I, O, U, F, S};
        JAHR = 1; JAHRREGEL = 1;
        for (int i = 0; i < N; i++) {
            uint64_t z = 0x60D0ull + (uint64_t)i * 104729;
            Cfg g; memset(&g, 0, sizeof g);
            g.hof = rnd(&z) % 3; g.p1 = P1[rnd(&z) % 3]; g.p2 = P2[rnd(&z) % 3]; g.way = rnd(&z) % 2; g.plan = rnd(&z) % NPLAN; g.drawmode = 2; g.seed = i + 1;
            do g.zu = ZUG[rnd(&z) % 6]; while (g.zu == g.p1 || g.zu == g.p2); if (rnd(&z) % 4 == 0) g.zu = -1;
            Chap c; Stat st; setup(&c, &g); memset(&st, 0, sizeof st);
            printf("{\"lauf\":%d,\"hof\":%d,\"p1\":\"%c\",\"p2\":\"%c\",\"plan\":\"%s\",\"start_stapel\":[", i, g.hof, TL[g.p1], TL[g.p2], PLAENE[g.plan].name);
            for (int k = 0; k < c.nd; k++) printf("%s%d", k ? "," : "", c.deck[k]);
            printf("],\"essen\":%d}\n", c.food);
            GOLD = 1; kapitel(&g, &c, &st); GOLD = 0;
        }
    } else if (!strcmp(m, "zeilen")) {                 /* druckt die Tischzeilen des verbundenen Jahres, beide Wege */
        static const int FOLGE[4] = {0, 2, 3, 1}; static const char *KNM[4] = {"Fruehling", "Sommer", "Herbst", "Winter"};
        JAHRREGEL = 1;
        for (int k = 0; k < 4; k++) for (int way = 0; way < 2; way++) {
            Chap c; memset(&c, 0, sizeof c); c.ch = FOLGE[k]; c.way = way;
            c.got = FL(F_LEINE) | FL(F_EIS) | FL(F_UMWEG) | FL(F_BRUECKE) | FL(F_SAEGEDACH) | FL(F_KRANKB) | FL(F_DEICH1);
            printf("%s Weg %d:", KNM[k], way);
            for (int day = 1; day <= 8; day++) { int8_t r[4]; row(&c, day, r); printf("  %d/%d/%d/%d", r[0], r[1], r[2], r[3]); }
            printf("\n");
        }
    } else if (!strcmp(m, "einhaus")) {                /* einhaus <haus> N: alle Häuser gegen alle ohne dieses eine, Winter, Start gemischt */
        uint32_t all = (1u << NHAUS) - 1; int h = N; N = teil ? teil : 40;
        for (int si = 0; si < 2; si++) for (int way = 0; way < 2; way++) for (int pl = 0; pl < NPLAN; pl++) {
            Cfg g = {1, 0, H, S, -1, 0, way, 0, 0, pl, 2, si ? all & ~HB(h) : all, 0};
            for (int sd = 0; sd < N; sd++) { g.seed = sd + 1; runline(&g); }
        }
    } else if (!strcmp(m, "sommer") || !strcmp(m, "herbst")) {
        int ch = m[0] == 's' ? 2 : 3;
        static const int P1[3] = {H, O, F}, P2[3] = {I, U, S}, P3[3] = {-1, F, U}, ZU[3] = {-1, O, S};
        uint32_t fs = HB(H_FAEHR) | HB(H_SPEICHER);
        uint32_t so[4] = {HB(H_FAEHR), fs, HB(H_FAEHR) | HB(H_LEHR), fs | HB(H_KUECHE)};
        uint32_t he[4] = {fs, fs | HB(H_KUECHE), fs | HB(H_KUECHE) | HB(H_LEHR) | HB(H_TANZ), fs | HB(H_TANZ) | HB(H_SCHUPPEN)};
        for (int a = 0; a < 3; a++) for (int b = 0; b < 3; b++) for (int c3 = 0; c3 < 3; c3++) for (int hs = 0; hs < 4; hs++) for (int z = 0; z < 3; z++) for (int way = 0; way < 2; way++) for (int pl = 0; pl < NPLAN; pl++) {
            if (P3[c3] == P1[a] || P3[c3] == P2[b]) continue;
            if (ZU[z] >= 0 && (ZU[z] == P1[a] || ZU[z] == P2[b] || ZU[z] == P3[c3])) continue;
            if (ch == 3 && P3[c3] < 0) continue;            /* Herbst immer mit dritter Person */
            if (nr++ % von != teil) continue;
            Cfg g = {ch, P3[c3], P1[a], P2[b], ZU[z], 0, way, ch == 3 ? 3 : 0, ch == 3 ? (P1[a] == O ? H : O) : 0, pl, 2, ch == 2 ? so[hs] : he[hs], 0};
            for (int sd = 0; sd < N; sd++) { g.seed = sd + 1; runline(&g); }
        }
    } else { fprintf(stderr, "unbekannt: %s\n", m); return 2; }
    return 0;
}
