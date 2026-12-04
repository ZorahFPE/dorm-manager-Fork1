// Dedicated redirect target for Supabase's default browser (implicit) email flow.
(() => {
  const form=document.querySelector("#recovery"), status=document.querySelector("#status");
  const params=new URLSearchParams(location.hash.slice(1));
  const fail=()=>{status.textContent="This recovery link is invalid or expired. Return to login to request a new one.";};
  if(params.get("type")!=="recovery" || !params.get("access_token") || !params.get("refresh_token")){fail();return;}
  const {SUPABASE_URL,SUPABASE_ANON_KEY}=window.DORM_CONFIG;
  const client=window.supabase.createClient(SUPABASE_URL,SUPABASE_ANON_KEY,{auth:{detectSessionInUrl:false,persistSession:false}});
  history.replaceState(null,"",location.pathname);
  client.auth.setSession({access_token:params.get("access_token"),refresh_token:params.get("refresh_token")}).then(({data,error})=>{
    if(error||!data.session){fail();return;}
    status.textContent="Enter your new password twice."; form.classList.remove("hidden");
  }).catch(fail);
  form.onsubmit=async event=>{
    event.preventDefault();
    if(form.password.value!==form.confirmation.value){status.textContent="The passwords don’t match.";return;}
    const submit=form.querySelector("button");submit.disabled=true;
    try{
      const {error}=await client.auth.updateUser({password:form.password.value});
      if(error)throw error;
      form.reset();form.classList.add("hidden");status.textContent="Password saved. Return to login and use your new password.";
      await client.auth.signOut({scope:"local"});
    }catch(err){status.textContent=err.message;}finally{submit.disabled=false;}
  };
})();
