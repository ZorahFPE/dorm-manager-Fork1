// Exercise the real reset.js handlers without sending email or contacting Auth.
import {readFile} from 'node:fs/promises';
import vm from 'node:vm';
import assert from 'node:assert/strict';
const js=await readFile(new URL('../reset.js',import.meta.url),'utf8');
async function browser(hash,expired=false){
 const status={},button={}, sent=[];
 const form={password:{value:'new-password'},confirmation:{value:'different'},hidden:true,
  classList:{remove:()=>form.hidden=false,add:()=>form.hidden=true},querySelector:()=>button,reset(){}};
 const auth={async setSession(){return expired?{error:true}:{data:{session:{}}}},async updateUser(input){sent.push(input.password);return {}},async signOut(){return {}}};
 const window={DORM_CONFIG:{},supabase:{createClient:()=>({auth})}};
 vm.runInNewContext(js,{window,document:{querySelector:s=>s==='#recovery'?form:status},URLSearchParams,location:{hash,pathname:'/reset.html'},history:{replaceState(){}}});
 await new Promise(resolve=>setImmediate(resolve));
 return {form,status,sent};
}
const fragment='#type=recovery&access_token=test&refresh_token=test';
assert.equal((await browser('')).form.hidden,true);
assert.match((await browser(fragment,true)).status.textContent,/invalid or expired/);
const {form,status,sent}=await browser(fragment);
assert.equal(form.hidden,false);
await form.onsubmit({preventDefault(){}});
assert.equal(sent.length,0);
form.confirmation.value=form.password.value;
await form.onsubmit({preventDefault(){}});
assert.deepEqual(sent,['new-password']);
assert.match(status.textContent,/Password saved/);
assert.equal(form.hidden,true);
console.log('PASS: missing/expired link, valid recovery, mismatched passwords, password update.');
