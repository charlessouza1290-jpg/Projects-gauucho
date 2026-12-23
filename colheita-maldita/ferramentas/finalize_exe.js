const fs=require('fs'),path=require('path');
const ResEdit=require('resedit');
const dir='/home/hatch/workspace/colheita-maldita/v03/dist31/Colheita Maldita-win32-x64';
const exe=path.join(dir,'Colheita Maldita.exe');
// enxuga locales e arquivos dispensáveis
for(const f of fs.readdirSync(path.join(dir,'locales')))
  if(!['pt-BR.pak','en-US.pak'].includes(f))fs.rmSync(path.join(dir,'locales',f));
for(const f of ['LICENSES.chromium.html','vk_swiftshader.dll','vk_swiftshader_icd.json','vulkan-1.dll'])
  fs.rmSync(path.join(dir,f),{force:true});
// troca o ícone do executável
const data=fs.readFileSync(exe);
const nt=ResEdit.NtExecutable.from(data,{ignoreCert:true});
const res=ResEdit.NtExecutableResource.from(nt);
const groups=ResEdit.Resource.IconGroupEntry.fromEntries(res.entries);
console.log('icon groups:',groups.map(g=>g.id));
const iconFile=ResEdit.Data.IconFile.from(
  fs.readFileSync('/home/hatch/workspace/colheita-maldita/v03/desktop/icon.ico'));
for(const g of groups)
  ResEdit.Resource.IconGroupEntry.replaceIconsForResource(
    res.entries,g.id,1033,iconFile.icons.map(i=>i.data));
res.outputResource(nt);
const out=Buffer.from(nt.generate());
fs.writeFileSync(exe,out);
console.log('exe bytes:',data.length,'->',out.length);
