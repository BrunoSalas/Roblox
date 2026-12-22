import json
from lineas import G
D=json.load(open('/root/w/durs.json'))
INI={
1:[.12,1.5,5.35,6.85,9.25,10.95,12.05,17.0,19.0,19.75,23.5,26.0],
2:[.12,1.85,4.55,5.75,7.3,8.55,10.4,12.4,14.0,15.05,17.2,18.9,21.6],
3:[.1,1.7,4.65,5.65,6.55,8.7,10.95,13.15,16.4,18.65,21.2],
4:[.1,1.45,5.0,6.2,7.0,8.6,10.5,15.0,18.0,20.8,22.45],
5:[.35,1.65,5.3,6.9,9.4,11.15,14.3,16.05,17.2,18.7,22.1],
6:[.2,1.3,4.4,5.8,7.8,10.05,10.95,11.9,14.4,15.7,17.5],
7:[.1,1.35,4.8,6.2,7.9,9.35,11.5,12.7,15.7,18.6]}
TOTAL={1:28.2,2:23.6,3:23.0,4:24.4,5:24.4,6:19.8,7:20.8}
OFF={(e,2) for e in range(1,8)}
def lineas(e): return [(l[0],l[1],INI[e][i],round(INI[e][i]+D[f'{e}.{i+1}'],2),(e,i+1) in OFF) for i,l in enumerate(G[e])]
def lua():
    o='-- generado: tiempos reales de las voces\nlocal T = {total = {}}\n'
    for e in INI:
        L=lineas(e)
        for a,b in zip(L,L[1:]): assert b[2]>=a[3]-.02,(e,a,b)
        assert TOTAL[e]>L[-1][3]
        o+=f'T.total[{e}] = {TOTAL[e]}\nT[{e}] = {{'+', '.join('{"%s", %.2f, %.2f}'%('Voz' if x[4] else x[0],x[2],x[3]) for x in L)+'}\n'
    return o+'return T\n'
if __name__=='__main__': open('/root/w/lua/Tiempos.lua','w').write(lua()); print(lua())
