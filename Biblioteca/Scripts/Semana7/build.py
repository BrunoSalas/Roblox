import glob,os,shutil,sys; from armar import armar
S=[(os.path.basename(f)[:-4],'ModuleScript','RS',open(f).read()) for f in sorted(glob.glob('lua/*.lua')) if 'client' not in f]
S.append(('Rodaje_Semana7','LocalScript','SPS',open('lua/Rodaje.client.lua').read()))
eps=sys.argv[1]; mini=sys.argv[2] if len(sys.argv)>2 else 'nil'; v=''
S.append(('Config','ModuleScript','RS',f'return {{eps = "{eps}", mini = {mini}}}'))
out=f'/mnt/user-data/outputs/Semana7{v}.rbxl'
armar('/mnt/user-data/uploads/Roblox/Biblioteca/CiudadMax_Final_ConMax.rbxl',out,S); print([s[0] for s in S],os.path.getsize(out))
