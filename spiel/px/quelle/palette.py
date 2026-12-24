"""Die Farben des Spiels. KONTUR ist die einzige dunkle Linie: ein warmes Pflaumenblau, kein Schwarz."""
import numpy as np
P0=dict(ink='2a1c2e',creme='f7e8c9',orange='f28b36',ocker='dda544',rot='d9432f',ziegel='c4593c',oliv='8f8f40',petrol='2a7f84',petrolh='4fb3a8',grau='aeb4b8',graud='737c8a',braun='b0703f',braund='80503a',rosa='f2977f',gelb='ffd050',lila='a97fda',laub='8fbd4c',schiefer='5d6880',tuerkis='84dbd2',stahl='e3ebee',putz='ead9b8',petrold='1e5f68',mauer='cfc0a6',dachblau='4d6f8c',wand='5a4654',wandd='4a3847')
def rgb(n): h=P0.get(n,n); return np.array([int(h[i:i+2],16)/255 for i in(0,2,4)],np.float32)
KONTUR=rgb('ink')
