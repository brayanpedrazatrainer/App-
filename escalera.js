// ── ESCALERA DE PROGRESIÓN (Brayan, 2026-12-29) ──
// La usan app.html (lo que ve la clienta) y admin1.html (panel Entrenar). Solo cálculo: no toca la pantalla ni la base.
// Cada ejercicio del trabajo principal tiene su propio escalón, sin cambiar el nivel de la clienta:
//   0 inicio · 1 más control · 2 más repeticiones · 3 más peso (o llegar a 15 repeticiones si no hay peso)
//   4 una serie más · 5 menos descanso · 6 versión más difícil, y vuelve a empezar
// Lo que marca decide el movimiento: Justa 2 veces seguidas = sube uno · Sobrada = directo a más peso ·
// Al límite = se queda · Al límite 2 veces seguidas = baja uno. Con check-in perfecto y 8 entrenos en 28 días basta una Justa.
// Se guarda en carga_log.escalon: versión×10 + escalón (…6 = llegó al tope, −1 = ese día no cuenta).
const ESCALERA=(function(){
  const SUAVES=['luna_nueva','menguante_b','semana_4'],MAX_SUBEN=2,TOPE=6;
  const MOCHILA_MAX=12,MOCHILA_INI=4,BOTELLA_MAX=2,BOTELLA_INI=1;
  // Con qué se puede cargar en casa cuando no hay más peso (la dosis y el video son los de la versión con mancuerna)
  const CASA={
    sentadilla:['mochila','Sentadilla con mochila','Abraza la mochila contra el pecho.'],
    sentadilla_silla:['mochila','Sentadilla a silla con mochila','Abraza la mochila contra el pecho.'],
    sentadilla_pausa:['mochila','Sentadilla con pausa y mochila','Abraza la mochila contra el pecho.'],
    sentadilla_sumo:['mochila','Sentadilla sumo con mochila','Agárrala con las dos manos, entre las piernas.'],
    sentadilla_lateral:['mochila','Sentadilla lateral con mochila','Abraza la mochila contra el pecho.'],
    peso_muerto_rumano:['mochila','Peso muerto rumano con mochila','Agárrala con las dos manos, pegada a las piernas.'],
    hip_thrust:['mochila','Puente de glúteo con mochila','Ponla sobre la cadera y sujétala con las manos.'],
    empuje_cadera:['mochila','Empuje de cadera con mochila','Ponla sobre la cadera y sujétala con las manos.'],
    remo:['mochila','Remo con mochila a un brazo','Agárrala de la agarradera y llévala hacia la cadera.'],
    press_hombro:['botellas','Press de hombro con botellas','Una botella de agua en cada mano.']
  };
  // Versión más difícil de cada movimiento, solo las que ya tienen video
  const MAS_DIFICIL={
    A:{sentadilla_silla:'sentadilla',sentadilla:'baja_dos_sube_una',sentadilla_sumo:'baja_dos_sube_una',baja_dos_sube_una:'sentadilla_una_pierna',sentadilla_pausa:'desplante_elevado',zancada:'desplante_elevado',desplantes_atras:'desplante_elevado',desplante_elevado:'bulgara',hip_thrust:'empuje_una_pierna',empuje_cadera:'empuje_una_pierna'},
    B:{sentadilla_silla:'sentadilla',sentadilla:'sentadilla_hombros',sentadilla_sumo:'sentadilla_hombros',sentadilla_hombros:'bulgara',sentadilla_pausa:'desplante_elevado',zancada:'desplante_elevado',desplantes_atras:'desplante_elevado',desplante_elevado:'bulgara',hip_thrust:'empuje_una_pierna',empuje_cadera:'empuje_una_pierna'}
  };
  MAS_DIFICIL.C=Object.assign({},MAS_DIFICIL.B,{sentadilla:'bulgara'}); // de la Smith pasa directo a la búlgara
  const POR_LADO=['desplante_elevado','bulgara','baja_dos_sube_una','sentadilla_una_pierna','empuje_una_pierna'];
  const EXTRA={baja_dos_sube_una_A:{n:'Baja con dos piernas, sube con una',v:'https://youtube.com/shorts/8mD9DHn2eik',d:null}};
  // Compuestos (dos patrones en uno): van en el espacio del cardio y solo cuando ya domina cada parte por separado.
  // Dominar = 2 entrenos fuertes seguidos con mancuernas o en gimnasio marcados Justa o Sobrada. Una vez lo logra, queda.
  const SENT=['sentadilla','sentadilla_silla','sentadilla_pausa','sentadilla_sumo'];
  const DOMINIO={sentadilla:SENT,sentadilla_libre:SENT,press:['press_hombro'],bisagra:['peso_muerto_rumano']},DOMINIO_VECES=2;
  const COMPUESTOS={sentadilla_press:['sentadilla','press'],sentadilla_swing:['sentadilla','press','bisagra'],sentadilla_pierna_lateral:['sentadilla']};
  // Los que también se pueden hacer sin mancuernas: aquí cuenta la sentadilla con o sin peso
  const COMPUESTOS_LIBRES={sentadilla_pierna_lateral:['sentadilla_libre']};
  const NOMBRE=['Inicio','Más control','Más repeticiones','Más peso','Una serie más','Menos descanso','Llegó al tope'];

  function base(n){return String(n||'').replace(/\s*\([^)]*\)\s*$/,'').trim();}
  function clave(fam,nombre){return fam||'n:'+base(nombre).toLowerCase();}
  function suave(f){return SUAVES.indexOf(f)>=0;}
  // Día liviano: fase suave o Sesión Suave. Lo liviano es la intención, así que no cuenta para subir y su peso va aparte
  function liviana(fase,tipoSes){return suave(fase)?fase:/suave/i.test(tipoSes||'')?'S':'';}
  function tipoCarga(txt,reps){
    if(/banda/i.test(txt)||/^[^·]*·\s*banda/i.test(reps||''))return 'banda';
    return /mancuerna|goblet|barra|smith|m[áa]quina|maleta|press militar/i.test(txt)&&!/sin mancuerna|sin peso/i.test(txt)?'peso':'cuerpo';
  }
  function mostrada(fam,v,esc){let f=fam;for(let i=0;i<v;i++){const s=(MAS_DIFICIL[esc]||{})[f];if(!s)break;f=s;}return f;}
  function variante(V,fam,esc){
    const g=function(e){return V[fam+'_'+e]||EXTRA[fam+'_'+e];};
    return esc==='C'?(g('C')||g('B')||g('A')):esc==='B'?(g('B')||g('A')):g('A');
  }
  // ¿Ya domina las partes de este compuesto? Devuelve la versión que le toca, o null si sigue con su cardio normal
  function compuesto(id,est,esc,V){
    const d=(est&&est.dom)||{},ok=function(p){return !!p&&p.every(function(g){return d[g]>=DOMINIO_VECES;});};
    return (esc!=='A'&&ok(COMPUESTOS[id])&&V[id+'_B'])||(ok(COMPUESTOS_LIBRES[id])&&V[id+'_A'])||null;
  }
  function redondo(x){return Math.round(x*2)/2;}
  function paso(kg){return kg<10?1.25:kg<20?2.5:5;}
  function mas(kg){return redondo(kg+paso(kg));}
  function menos(kg){return Math.max(1,redondo(kg-paso(kg-0.1)));}
  function claveLim(cl,esc,tipo){return cl+'|'+(tipo==='banda'?'X':esc);} // las bandas no dependen de dónde entrena
  function lim(L,cl,esc,tipo){return esc==='C'&&tipo!=='banda'?null:(L&&L[claveLim(cl,esc,tipo)])||null;}
  function nuevo(){return{v:0,e:0,just:0,sob:0,limi:0,tope:false};}

  // filas: [{clave,fam,esc,fase,fecha,kg,esfuerzo,escalon,nivel,tipo,liviana}] SIN las de hoy. Devuelve el estado de cada movimiento.
  function estados(filas,limites,nivel){
    const E={},K={},D2={},dias={};
    filas.forEach(function(r){(dias[r.fecha]=dias[r.fecha]||[]).push(r);});
    Object.keys(dias).sort().forEach(function(f){
      const D=dias[f];
      // Filas viejas, de antes de la escalera: se calcula qué escalón les habría tocado ese día
      const viejas=D.filter(function(r){return (r.escalon===null||r.escalon===undefined)&&!r.liviana&&E[r.clave];});
      const vistos={};
      Object.keys(DOMINIO).forEach(function(g){
        const m=D.filter(function(r){return DOMINIO[g].indexOf(r.fam)>=0&&(g==='sentadilla_libre'||r.esc!=='A')&&r.esfuerzo&&!r.liviana&&!(r.escalon<0);});
        if(!m.length||D2[g]>=DOMINIO_VECES)return;
        D2[g]=m.some(function(r){return r.esfuerzo===3;})?0:(D2[g]||0)+1;
      });
      elegir(viejas.filter(function(r){return vistos[r.clave]?false:(vistos[r.clave]=1);}).map(function(r){
        const st=E[r.clave],puede=r.tipo!=='cuerpo'&&!lim(limites,r.clave,r.esc,r.tipo);
        return{st:st,d:decidir(st,{puede:puede,version:!!(MAS_DIFICIL[r.esc]||{})[mostrada(r.fam,st.v,r.esc)],sube:true,nivel:nivel})};
      })).forEach(function(x){if(x.d)aplicarMov(x.st,x.d);});
      D.forEach(function(r){
        const st=E[r.clave]=E[r.clave]||nuevo(),cuenta=r.escalon===null||r.escalon===undefined?!r.liviana:r.escalon>=0;
        if(cuenta&&r.escalon>=0&&r.escalon!==null&&r.escalon!==undefined){
          const v=Math.floor(r.escalon/10),e=r.escalon%10;
          if(st.v!==v||st.e!==Math.min(e,5)||st.tope!==(e===TOPE))Object.assign(st,nuevo(),{v:v,e:Math.min(e,5),tope:e===TOPE});
        }
        if(r.kg){
          const m=mostrada(r.fam||r.clave,cuenta?st.v:0,r.esc),l=lim(limites,r.clave,r.esc,r.tipo),casa=l&&CASA[m]&&(l.alterno==='mochila'||l.alterno==='botellas')&&l.desde&&r.fecha>=l.desde;
          const k=m+'|'+(casa?'M':r.esc);
          if(r.liviana)K[k+'|'+r.liviana]=+r.kg;else K[k]=+r.kg;
          K['*'+k]=+r.kg; // el último en cualquier fase, solo para llenar el campo
        }
        if(!cuenta||!r.esfuerzo)return;
        if(st.limi>=2)st.limi=0; // ese día ya se le bajó
        if(r.esfuerzo===1){st.sob=1;st.just=0;st.limi=0;}
        else if(r.esfuerzo===2){st.just++;st.sob=0;st.limi=0;}
        else{st.limi++;st.just=0;st.sob=0;}
        // Si ya la pasaron de nivel, la serie extra y el descanso corto quedan incluidos en el nivel nuevo
        if(r.nivel&&nivel&&r.nivel<nivel&&st.e>=4){const v=st.v;Object.assign(st,nuevo(),{v:v,e:3});}
      });
    });
    return{E:E,K:K,dom:D2};
  }
  function aplicarMov(st,d){Object.assign(st,nuevo(),{v:d.v,e:d.e,tope:!!d.tope});}
  // Qué movimiento le toca. c: {puede: hay más peso, version: hay versión más difícil libre, sube: hoy es día de subir, perfecto, nivel}
  function decidir(st,c){
    if(st.limi>=2){
      if(st.e>0){const e=st.e===4&&c.nivel>=3?2:st.e-1;return{v:st.v,e:e,peso:st.e===3&&c.puede?-1:0,baja:true};}
      return st.v>0?{v:st.v-1,e:5,peso:0,baja:true}:{v:0,e:0,peso:-1,baja:true};
    }
    if(!c.sube||!(st.sob||st.just>=2||(c.perfecto&&st.just>=1)))return null;
    if(st.sob&&c.puede)return{v:st.v,e:Math.max(3,st.e),peso:1};
    let e=st.e+1;
    if(e===4&&c.nivel>=3)e=5; // avanzada ya hace 5 series: no se le suma otra
    if(e<=5)return{v:st.v,e:e,peso:e===3&&c.puede?1:0};
    if(c.version)return{v:st.v+1,e:0,peso:0,nueva:true};
    if(c.puede)return{v:st.v,e:0,peso:1}; // sin versión más difícil pero con más peso: vuelve al inicio, más pesado
    if(c.ocupada||st.tope)return null;
    return{v:st.v,e:5,peso:0,tope:true};
  }
  // Máximo 2 ejercicios suben por entreno: primero los que quedaron sobrados, después los que llevan más veces justas
  function elegir(L){
    const suben=L.filter(function(x){return x.d&&!x.d.baja&&!x.d.tope;}).sort(function(a,b){return (b.st.sob-a.st.sob)||(b.st.just-a.st.just);});
    suben.slice(MAX_SUBEN).forEach(function(x){x.d=null;});
    return L;
  }

  // items: [{clave,fam,esc,nombre,desc,tipo,reps}] del trabajo principal de la sesión, en orden.
  // c: {liviana,cuenta: hoy la escalera aplica, sube, perfecto, nivel, V: variantes {fam_esc:{n,v,d}}, limites, est}
  function sesion(items,c){
    const est=c.est||{E:{},K:{}},en={};items.forEach(function(it){if(it.fam)en[it.fam]=1;});
    // Dos ejercicios distintos pueden subir a la misma versión (zancada y desplantes atrás): solo uno la muestra
    const de={};items.forEach(function(it,i){if(!it.fam||!c.cuenta)return;const f=mostrada(it.fam,(est.E[it.clave]||nuevo()).v,it.esc);if(f!==it.fam&&!en[f]&&de[f]===undefined)de[f]=i;});
    function tomada(f,i){return !!en[f]||(de[f]!==undefined&&de[f]!==i);}
    const L=items.map(function(it,i){
      let st=c.cuenta&&est.E[it.clave]||nuevo(),fam=it.fam?mostrada(it.fam,st.v,it.esc):null;
      // Si su versión más difícil ya está en la sesión como otro ejercicio, hoy hace la original y ese día no cuenta
      const doble=!!fam&&fam!==it.fam&&tomada(fam,i);
      if(doble){st=Object.assign(nuevo(),{e:3});fam=it.fam;}
      const l=lim(c.limites,it.clave,it.esc,it.tipo)||{};
      const va=fam&&fam!==it.fam?variante(c.V,fam,it.esc):null,tipo=va?tipoCarga(va.n+' '+(va.d||'')):it.tipo;
      const m=fam||it.clave,casa=it.esc!=='C'&&CASA[m]||null,enCasa=!!casa&&l.alterno===casa[0],kKg=m+'|'+(enCasa?'M':it.esc);
      let kg=est.K[kKg+(c.liviana?'|'+c.liviana:'')]||null;
      const kgAntes=est.K[m+'|'+it.esc]||null,plural=/mancuernas/i.test((va?va.n:it.nombre)+' '+((va?va.d:it.desc)||''));
      const total=kgAntes?(plural?2*kgAntes:kgAntes):0,maxC=casa&&casa[0]==='mochila'?MOCHILA_MAX:BOTELLA_MAX;
      // ¿Se le puede ofrecer mochila o botellas? Solo si con eso llevaría más peso del que ya usa
      const ofrece=casa&&!enCasa&&l.alterno!=='nada'&&total<maxC&&(tipo==='cuerpo'||(l.clave&&tipo==='peso'&&casa[0]==='mochila'));
      const puede=enCasa?(kg||0)<maxC:tipo!=='cuerpo'&&!l.clave;
      const sig=fam?(MAS_DIFICIL[it.esc]||{})[fam]:null;
      const d=c.cuenta&&!doble?decidir(st,{puede:puede,version:!!sig&&!tomada(sig,i)&&!!variante(c.V,sig,it.esc),ocupada:!!sig&&tomada(sig,i),sube:c.sube,perfecto:c.perfecto,nivel:c.nivel}):null;
      if(d&&d.nueva)de[sig]=i;
      // Si al bajar caería en la versión que ya muestra otro ejercicio, se queda en la suya, más liviana
      if(d&&d.baja&&d.v<st.v){const f=mostrada(it.fam,d.v,it.esc);if(f!==it.fam&&tomada(f,i))Object.assign(d,{v:st.v,e:0,peso:-1});else de[f]=i;}
      return{it:it,st:st,doble:doble,l:l,m:m,enCasa:enCasa,casa:casa,maxC:maxC,ofrece:ofrece,puede:puede,tipo:tipo,kg:kg,total:total,plural:plural,d:d};
    });
    elegir(L);
    return L.map(function(x){
      const it=x.it,d=x.d,v=d?d.v:x.st.v,e=c.cuenta?(d?d.e:x.st.e):0,tope=d?!!d.tope:x.st.tope;
      let kg=x.kg,tipo=x.tipo,enCasa=x.enCasa,puede=x.puede,m=x.m,sube=!!(d&&d.peso>0);
      const o={escalon:c.cuenta&&!x.doble?v*10+(tope?TOPE:e):-1,e:e,nombre:NOMBRE[tope?TOPE:e],tope:tope,mueve:d?(d.baja?-1:1):0,serie:e>=4&&c.nivel<3?1:0};
      if(it.fam&&c.cuenta&&v>0){
        m=mostrada(it.fam,v,it.esc);const va=variante(c.V,m,it.esc);
        if(va&&m!==it.fam){o.variante={fam:m,n:va.n,v:va.v,d:va.d};tipo=tipoCarga(va.n+' '+(va.d||''));if(m!==x.m){kg=(est.K||{})[m+'|'+it.esc]||null;enCasa=false;sube=false;puede=tipo!=='cuerpo'&&!x.l.clave;}}
      }
      const casa=it.esc!=='C'&&CASA[m]||null;
      if(enCasa&&c.cuenta&&casa){
        // Mochila: cada litro de agua es más o menos 1 kg. Botellas: una en cada mano, máximo 2 litros
        const moch=casa[0]==='mochila',vB=variante(c.V,m,'B');
        kg=kg?(sube?kg+(moch?1:0.5):d&&d.peso<0?Math.max(1,kg-(moch?1:0.5)):kg):(moch?Math.max(MOCHILA_INI,Math.floor(x.total)+1):BOTELLA_INI);
        kg=Math.min(kg,x.maxC);
        o.casa=casa[0];o.variante={fam:m,n:casa[1],v:vB?vB.v:null,d:casa[2]+(moch?' Ciérrala bien antes de empezar.':'')};tipo='peso';
      }else if(kg&&d&&d.peso)kg=d.peso>0?mas(kg):menos(kg);
      const carga=tipo!=='cuerpo'&&(puede||enCasa); // todavía puede subir por peso
      o.tipo=tipo;o.kg=kg||null;o.kgRef=o.kg||est.K['*'+m+'|'+it.esc]||null;o.claveLim=claveLim(it.clave,it.esc,it.tipo);o.subePeso=sube&&tipo!=='cuerpo'&&!enCasa;o.subeCasa=sube&&enCasa;
      o.puedeDecirNo=o.subePeso&&(tipo==='banda'||it.esc!=='C');
      o.pregunta=c.cuenta&&x.ofrece&&!o.variante&&(tipo==='cuerpo'?e>=3:true)?x.casa[0]:null;
      o.limitada=!!x.l.clave&&!enCasa;o.conCasa=enCasa;
      if(!c.cuenta)return o;
      o.reps=dosis(it.reps,e,carga,!!o.variante&&(o.casa?m==='remo':POR_LADO.indexOf(m)>=0),enCasa||(tipo==='peso'&&(!!kg||sube||e>=3)));
      if(e>=1)o.control=control(it,m,o.variante);
      return o;
    });
  }
  function control(it,m,va){
    const t=(va?va.n:it.nombre)+' '+m;
    if(!it.fam||/pallof|woodchop|plancha/i.test(t))return 'Hazlo lento y haz una pausa donde más te cuesta.';
    if(/jal[óo]n|remo/i.test(t))return 'Haz una pausa cuando juntas la espalda y regresa en 3 segundos.';
    if(/explosivo/i.test(t))return 'Baja en 3 segundos y sube rápido.';
    if(/hip|puente|empuje_/i.test(t))return 'Sostén 1 segundo arriba y baja en 3 segundos.';
    return 'Baja en 3 segundos y haz una pausa abajo.';
  }
  function dosis(reps,e,carga,lado,quitaPalabra){
    const p=String(reps||'').split('·').map(function(s){return s.trim();}),m=p[0].match(/^(\d+)(?:\s*[–-]\s*(\d+))?\s*(x\s*lado|reps?)$/i);
    if(m){
      const a=+m[1],b=m[2]?+m[2]:a+2,alto=Math.min(20,Math.max(b,a+2)),muy=Math.min(20,alto+3);
      let n=null;
      if(e===2)n=alto;else if(e>=3&&!carga)n=muy;
      const u=lado?'x lado':m[3];
      p[0]=(n||(m[2]?m[1]+'–'+m[2]:m[1]))+' '+u;
    }
    for(let k=1;k<p.length;k++)if(e>=5)p[k]=p[k].replace(/(\d+)\s*s\s*desc/i,function(_,s){return Math.max(30,+s-15)+'s desc';});
    return p.filter(function(s,k){return !(quitaPalabra&&k>0&&/^((mancuerna\s+)?(muy\s+)?(ligera|moderada)|peso corporal)\b/i.test(s));}).join(' · ');
  }
  return{clave:clave,base:base,liviana:liviana,tipoCarga:tipoCarga,estados:estados,sesion:sesion,compuesto:compuesto,NOMBRE:NOMBRE,TOPE:TOPE,mostrada:mostrada};
})();
