"""Die Farben des Buchs: Pigmente statt Bildschirmfarben. P0 sind die Namen, mit denen die Modelle belegt sind, BUCH das Pigment dazu. KONTUR ist Sepiatinte, Schwarz gibt es nicht."""
import numpy as np
P0=dict(ink='2a1c2e',creme='f7e8c9',orange='f28b36',ocker='dda544',rot='d9432f',ziegel='c4593c',oliv='8f8f40',petrol='2a7f84',petrolh='4fb3a8',grau='aeb4b8',graud='737c8a',braun='b0703f',braund='80503a',rosa='f2977f',gelb='ffd050',lila='a97fda',laub='8fbd4c',schiefer='5d6880',tuerkis='84dbd2',stahl='e3ebee',putz='ead9b8',petrold='1e5f68',mauer='cfc0a6',dachblau='4d6f8c',wand='5a4654',wandd='4a3847')
BUCH=dict(ink='3b2620',creme='fdf4dc',orange='e8842c',ocker='e6b43c',rot='cf3322',ziegel='c4492f',oliv='7f8c3a',petrol='2450a0',petrolh='3f86c6',grau='b9bfc4',graud='7f8794',braun='b5773f',braund='7d4c2c',rosa='eda08c',gelb='f6c944',lila='8d5bb5',laub='5e9a45',schiefer='4a5470',tuerkis='7ec8c4',stahl='f2f5f4',putz='f3e4c4',petrold='1b3a7c',mauer='d9c8a4',dachblau='2f5a9e',wand='f0dfb8',wandd='e2cb9b')
WAGEN=dict(petrol='c93526',petrold='a3281e',petrolh='c93526',rot='2a56a8',braund='8a5630')      # der Wagen ist zinnoberrot, das Dach blau abgesetzt
def rgb(n): h=P0.get(n,n); return np.array([int(h[i:i+2],16)/255 for i in(0,2,4)],np.float32)
def hx(h): return np.array([int(h[i:i+2],16)/255 for i in(0,2,4)],np.float32)
KONTUR=hx('432a1e')
