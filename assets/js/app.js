document.addEventListener('DOMContentLoaded',()=>{
  document.querySelectorAll('[data-confirm]').forEach(el=>el.addEventListener('click',e=>{if(!confirm(el.dataset.confirm))e.preventDefault()}));
  document.querySelectorAll('form[data-confirm]').forEach(form=>form.addEventListener('submit',e=>{if(!confirm(form.dataset.confirm))e.preventDefault()}));
  document.querySelectorAll('input[type="file"][multiple]').forEach(input=>input.addEventListener('change',()=>{if(input.files.length>8){alert('يمكن اختيار 8 صور كحد أقصى.');input.value='';}}));
});
