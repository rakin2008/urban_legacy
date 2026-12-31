extends RefCounted
const VERSION := 2
var selected := 0
var people := {}
var writable := true
var path: String

func read_file(file:String) -> ConfigFile:
	if not FileAccess.file_exists(file):return null
	var text:=FileAccess.get_file_as_string(file)
	if text.begins_with("; UL-SAVE"):
		var cut:=text.rfind("\n; UL11 ")
		if cut<0 or text.left(cut).sha256_text()!=text.substr(cut+8).strip_edges():return null
	var cfg := ConfigFile.new()
	if cfg.load(file)!=OK or not cfg.has_section("game"):return null
	var v=cfg.get_value("session","version",0)
	if v is int and v==VERSION and not text.begins_with("; UL-SAVE"):
		var raw:=FileAccess.get_file_as_string(file)
		var marker:=raw.rfind("\n; UL11 ")
		if marker<0 or raw.left(marker).sha256_text()!=raw.substr(marker+8).strip_edges():return null
	if not v is int or v>VERSION or v<0:return cfg
	var cash=cfg.get_value("game","wallet",0)
	if not cash is int or cash<0:return null
	return cfg

func restore(file:String) -> ConfigFile:
	path=file
	writable=true
	people.clear()
	var cfg:=read_file(path) if not path.is_empty() else ConfigFile.new()
	if cfg==null:
		for suffix in [".tmp",".bak",".next"]:
			cfg=read_file(path+suffix)
			if cfg!=null:break
	if cfg==null:
		writable=not (FileAccess.file_exists(path) or FileAccess.file_exists(path+".bak"))
		cfg=ConfigFile.new()
	var version=cfg.get_value("session","version",0)
	if typeof(version)!=TYPE_INT or version>VERSION or version<0:
		writable=false
		cfg=ConfigFile.new()
		version=0
	var who=cfg.get_value("session","selected",0)
	selected=who if typeof(who)==TYPE_INT and who>=0 and who<12 else 0
	var saved=cfg.get_value("session","people",{})
	for i in 12:
		var record=saved.get(i,{}) if saved is Dictionary else {}
		people[i]=record.duplicate(true) if record is Dictionary else {}
		var clean:={}
		var items=people[i].get("items",{})
		if items is Dictionary:
			for key in items:
				if key is String and items[key] is int and items[key]>=0:clean[key]=items[key]
		people[i]["items"]=clean
	var inventory=cfg.get_value("game","inventory9",{})
	if inventory is Dictionary and version<2:
		for key in ["fruit","ul10_snacks"]:
			var count=inventory.get(key,0)
			if count is int and count>=0:people[selected].items[key]=count
	return cfg

func commit(cfg:ConfigFile) -> bool:
	if not writable or path.is_empty():return false
	cfg.set_value("session","version",VERSION)
	cfg.set_value("session","selected",selected)
	cfg.set_value("session","people",people)
	var tmp:=path+".tmp"
	var raw:="; UL-SAVE\n"+cfg.encode_to_text()
	var writer:=FileAccess.open(path+".writing",FileAccess.WRITE)
	if writer==null:return false
	writer.store_string(raw+"\n; UL11 "+raw.sha256_text()+"\n")
	writer.close()
	if read_file(path+".writing")==null:return false
	if DirAccess.rename_absolute(path+".writing",tmp)!=OK:return false
	var old:=read_file(path)
	if old!=null:
		if DirAccess.copy_absolute(path,path+".next")!=OK:return false
		if DirAccess.rename_absolute(path+".next",path+".bak")!=OK:return false
	return DirAccess.rename_absolute(tmp,path)==OK
