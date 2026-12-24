"""Die Druckpalette, geteilt von allen Schnitten."""
import numpy as np
P0=dict(ink='17110f',creme='f2dcae',orange='f08a2a',ocker='c9862c',rot='c23a1a',ziegel='a63a1c',oliv='7d7428',petrol='1f6a66',petrolh='3f9a8c',grau='8d8a7c',graud='5b5c57',braun='8a4a22',braund='5e3018',rosa='e8795a',gelb='f7bf3a',lila='a86cc0',laub='a3ad3c',schiefer='77808a',tuerkis='74c2ae')
def rgb(n): return np.array([int(P0[n][i:i+2],16)/255 for i in(0,2,4)],np.float32)
