// Anleitung als PDF: node drucken.js <ziel.pdf>   (nutzt Chromium ueber Playwright)
const {chromium}=require('playwright'),path=require('path');
(async()=>{const b=await chromium.launch();const p=await b.newPage();await p.goto('file://'+path.join(__dirname,'anleitung.html'));await p.waitForSelector('body[data-fertig]');
const zu=await p.evaluate(()=>[...document.querySelectorAll('section')].map((s,i)=>{const f=s.querySelector('.fuss').getBoundingClientRect().top;const u=Math.max(...[...s.children].filter(e=>!e.classList.contains('fuss')).map(e=>e.getBoundingClientRect().bottom));return (i+1)+': noch '+Math.round((f-u)/3.78)+' mm frei'}));
console.log(zu.join('\n'));await p.pdf({path:process.argv[2],preferCSSPageSize:true,printBackground:true});await b.close()})();
