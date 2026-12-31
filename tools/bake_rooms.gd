extends SceneTree
const Kit=preload("res://tools/mesh_kit.gd")
const CREAM=Color("eee0bc")
const INK=Color("173042")
const WOOD=Color("aa6241")
const SEA=Color("268880")
const OCHRE=Color("fdab39")
const WHITE=Color("fffbed")
const RED=Color("da4938")
const LIME=Color("61ab68")
const TEAL=Color("6adccd")
const PLACES={1:"DHAKA   COMMERCE   COLLEGE",2:"MIRPUR   /   MARKET",4:"PLAZA   /   STUDIO",5:"COMMERCE   HOSTEL",6:"TRUST   ABASHON",7:"MADHABDI   /   HOME",9:"MADHABDI   BAZAR",11:"JARIF   /   WORKSHOP",13:"HPX   /   ESPORTS",16:"ADMISSION   CENTRE",17:"CITY   HOSPITAL",18:"POLICE   STATION",19:"CITY   COURT",20:"MIRPUR   METRO",21:"EAST   METRO",22:"CITY   MALL"}
var k
func table(x:float,z:float,pc:bool):
	k.box(x,.81,z,2.36,.13,.92,WOOD,true)
	k.solid(x,.41,z,2.38,.82,.98)
	for s in [-1,1]:k.box(x+s*.92,.413,z,.13,.826,.62,INK)
	k.box(x,.43,z+.91,.82,.095,.68,INK,true)
	k.box(x,.7,z+1.24,.81,.68,.087,SEA,true)
	for s in [-1,1]:k.box(x+s*.32,.21,z+.92,.08,.42,.58,INK)
	if pc:
		k.box(x,1.06,z,.18,.473,.19,INK)
		k.box(x,1.5,z-.09,1.46,.875,.104,INK)
		k.face(x,1.51,z-.026,1.34,.763,Color("264466"))
		k.signboard(x,1.5,z-.01,"HPX",.46,"ffc044")
		k.box(x,.91,z+.31,.79,.042,.221,INK)
	else:
		k.box(x-.41,.914,z,.62,.08,.421,WHITE)
		k.box(x-.41,.967,z,.62,.034,.421,RED)
		k.tube(x+.67,1.07,z,.078,.37,TEAL)

func rack(x:float,z:float):
	k.box(x,1.41,z,3.61,2.82,.587,WOOD,true)
	for j in 4:
		for i in 16:
			var h:float=.32+.073*((i+j)%4)
			k.box(x-1.58+i*.211,.24+j*.621+h*.5,z+.292,.195,h,.27,[INK,TEAL,OCHRE,WHITE,SEA,RED][(i*5+j)%6])
		k.box(x,.18+j*.621,z+.22,3.52,.127,.524,Color("703a2c"))
func _init():
	for id in PLACES:
		k=Kit.new()
		var accent:Color=[INK,SEA,Color("943b29"),Color("405699"),Color("166769")][id%5]
		k.box(0,-.115,0,24,.23,20,CREAM)
		for x in 12:
			for z in 10:k.box(x*2-11,.002,z*2-9,1.973,.009,1.973,Color("d1cbbd") if (x+z)%2 else Color("e8dccb"))
		for s in [-1,1]:
			k.box(s*12,2.5,0,.26,5,20,CREAM,true)
			k.box(0,2.5,s*10,24,5,.26,CREAM,true)
			k.box(0,.51,s*9.85,24,1.02,.08,accent)
			k.box(s*11.85,.51,0,.12,1.02,20,accent)
			for z in [-6,0,6]:
				k.box(s*11.773,2.58,z,.21,2.78,4.2,INK)
				k.box(s*11.643,2.58,z,.091,2.54,3.96,Color("8cc7da"))
				k.box(s*11.56,2.58,z,.11,2.64,.12,WHITE)
				k.box(s*11.56,2.21,z,.11,.12,4.1,WHITE)
			for z in [-7,7]:
				k.tube(s*10,.43,z,.39,.86,WOOD,12,1.48)
				for a in 4:k.blob(s*10+.185*cos(a*1.57),1.53,z+.184*sin(a*1.57),.33,.83,.35,LIME,7)
		k.box(0,5.13,0,24,.25,20,WHITE)
		for x in [-7,0,7]:
			for z in [-5,0,5]:
				k.box(x,4.91,z,3,.15,.751,INK)
				k.box(x,4.829,z,2.85,.12,.62,WHITE)
		k.box(0,2.318,-9.631,13,3.99,.32,accent)
		k.signboard(0,3.417,-9.438,PLACES[id],.81)
		k.box(0,2.811,-9.436,9.1,.048,.054,OCHRE)
		k.box(0,1.69,9.722,3.41,3.38,.242,WOOD)
		k.box(0,1.69,9.53,.12,3.38,.16,INK)
		k.local(0,9.494,PI)
		k.signboard(0,3.698,.004,"EXIT",.62,"163047")
		k.local(0,0)
		if id in [1,16,13,4]:
			for z in [-3,1,5]:
				for x in [-8,-4,4,8]:table(x,z,id in [4,13])
			for x in [-8,8]:rack(x,-9.31)
			k.signboard(0,1.93,-9.415,"HPX   /   TEAM   07" if id in [4,13] else "CLASS   12     /     ROOM   07",.521,"ffca64")
			if id==1:
				k.signboard(-8,3.6,-9.277,"LIBRARY",.54,"163047")
				k.signboard(8,3.6,-9.277,"CANTEEN",.54,"163047")
				k.box(8,.59,-7,4,1.18,1.01,WOOD,true)
				for i in 8:k.tube(6.45+.439*i,1.32,-7,.125,.28,RED if i%2 else TEAL)
		elif id in [5,6,7,17]:
			for x in [-7,7]:
				rack(x,-9.11)
				table(x,-4,true)
				for z in [1,6]:
					k.box(x,.32,z,5,.64,2.51,WOOD,true)
					k.box(x,.73,z,4.97,.24,2.48,WHITE,true)
					k.box(x-1.91,.93,z,.87,.197,1.91,CREAM)
					k.box(x+.729,.904,z,3.504,.145,2.57,accent)
			k.signboard(0,1.71,-9.41,"RAN   /   07" if id!=17 else "RECEPTION",.73,"ffcc77")
		elif id==18:
			k.box(0,.52,-6,7,1.04,1.6,INK,true)
			k.signboard(0,1.8,-9.4,"RECEPTION   /   CITY POLICE",.65,"ffcc77")
			for j in 8:k.box(-9+j*.55,1.6,-7,.08,3.2,.08,INK,true)
			k.box(-7,.44,-5.4,3,.88,1.0,WOOD,true)
		elif id==19:
			k.box(0,.48,-7,16,.96,3.2,WOOD,true)
			k.box(0,1.26,-7,6,1.2,1.3,INK,true)
			k.signboard(0,3.14,-9.4,"HEARING   /   CITY COURT",.70,"ffcc77")
			for z in [-2,2,6]:
				for x in [-5,5]:k.box(x,.47,z,7,.2,.65,WOOD,true)
		elif id in [20,21]:
			k.signboard(0,3.14,-9.4,"PLATFORM  A   /   METRO",.72,"ffcc77")
			for x in [-7,7]:
				k.box(x,.5,-4,4,.98,1.35,INK,true)
				k.box(x,1.3,-4,4,.58,.25,SEA)
			k.box(0,.025,-2,2,.04,15,OCHRE)
		elif id==11:
			for x in [-7,7]:
				for z in [-6,1,6]:
					for y in 4:k.tube(x,.28+.56*y,z,1.04,.535,INK,16)
				rack(x,-9)
			k.signboard(0,1.82,-9.403,"REPAIR   +   TUNING",.721,"ffd253")
		else:
			for x in [-8,-4,4,8]:
				rack(x,-9)
				for z in [-4,2,6]:
					k.box(x,.56,z,2.8,1.12,1.34,WOOD,true)
					for j in 6:
						for a in 2:k.blob(x-1.012+j*.41,1.27,z-.29+.51*a,.216,.24,.217,[LIME,RED,OCHRE][(j+z+6)%3])
		k.save_as("room"+str(id))
	quit()
