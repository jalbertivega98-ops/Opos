export type { InterviewQuestion } from "./question-type";
import type { InterviewQuestion } from "./question-type";

const ITEM = { status: "published" as const, aiGenerated: true as const };

export const INTERVIEW_QUESTIONS: InterviewQuestion[] = [
  {
    id: "norma",
    ...ITEM,
    slugs: [],
    competency: {
      es: "Normas y conducta",
      ca: "Normes i conducta",
    },
    prompt: {
      es: "Cuéntame una vez en la que una norma te resultó incómoda y qué hiciste.",
      ca: "Explica'm una vegada en què una norma et va resultar incòmoda i què vas fer.",
    },
    looksFor: {
      es: "Si distingues la molestia de saltarte la norma. Buscan un hecho concreto, no la frase «yo siempre cumplo».",
      ca: "Si distingues la molèstia de saltar-te la norma. Busquen un fet concret, no la frase «jo sempre compleixo».",
    },
    structure: {
      es: "Qué norma era, qué te pedía el momento, qué decidiste y qué consecuencia tuvo.",
      ca: "Quina norma era, què et demanava el moment, què vas decidir i quina conseqüència va tenir.",
    },
  },
  {
    id: "error",
    ...ITEM,
    slugs: [],
    competency: { es: "Responsabilidad", ca: "Responsabilitat" },
    prompt: {
      es: "Habla de un error tuyo que afectó a otras personas. ¿Qué hiciste después?",
      ca: "Parla d'un error teu que va afectar altres persones. Què vas fer després?",
    },
    looksFor: {
      es: "Si el error es tuyo de verdad y si cuentas la reparación, no solo la disculpa.",
      ca: "Si l'error és teu de veritat i si expliques la reparació, no només la disculpa.",
    },
    structure: {
      es: "El error en una frase, a quién afectó, qué hiciste en las horas siguientes y qué cambiaste después.",
      ca: "L'error en una frase, a qui va afectar, què vas fer les hores següents i què vas canviar després.",
    },
  },
  {
    id: "enfado",
    ...ITEM,
    slugs: [],
    competency: { es: "Autocontrol", ca: "Autocontrol" },
    prompt: {
      es: "Describe una situación en la que te enfadaste. ¿Qué hiciste en los minutos siguientes?",
      ca: "Descriu una situació en què et vas enfadar. Què vas fer els minuts següents?",
    },
    looksFor: {
      es: "Si reconoces la emoción y una conducta observable. Un «nunca me enfado» no se puede comprobar.",
      ca: "Si reconeixes l'emoció i una conducta observable. Un «mai m'enfado» no es pot comprovar.",
    },
    structure: {
      es: "Qué pasó, qué sentiste, qué hiciste (o qué evitaste hacer) y cómo acabó.",
      ca: "Què va passar, què vas sentir, què vas fer (o què vas evitar fer) i com va acabar.",
    },
  },
  {
    id: "cambio",
    ...ITEM,
    slugs: [],
    competency: { es: "Adaptación", ca: "Adaptació" },
    prompt: {
      es: "Cuéntame un plan importante que se torció y cómo lo rehiciste.",
      ca: "Explica'm un pla important que es va tòrcer i com el vas refer.",
    },
    looksFor: {
      es: "Si el cambio es real y si cuentas qué soltaste, no solo que «te adaptas bien».",
      ca: "Si el canvi és real i si expliques què vas deixar anar, no només que «t'adaptes bé».",
    },
    structure: {
      es: "El plan inicial, qué cambió, qué decidiste y el resultado.",
      ca: "El pla inicial, què va canviar, què vas decidir i el resultat.",
    },
  },
  {
    id: "equipo",
    ...ITEM,
    slugs: [],
    competency: { es: "Trabajo con otras personas", ca: "Treball amb altres persones" },
    prompt: {
      es: "Habla de un desacuerdo en un equipo. ¿Qué hiciste tú, no el grupo?",
      ca: "Parla d'un desacord en un equip. Què vas fer tu, no el grup?",
    },
    looksFor: {
      es: "Tu parte. Si solo cuentas lo que hicieron los demás, no hay conducta que valorar.",
      ca: "La teva part. Si només expliques el que van fer els altres, no hi ha conducta per valorar.",
    },
    structure: {
      es: "El desacuerdo en una frase, qué dijiste o qué propusiste, y cómo quedó.",
      ca: "El desacord en una frase, què vas dir o què vas proposar, i com va quedar.",
    },
  },
  {
    id: "motivo",
    ...ITEM,
    slugs: ["guardia-civil-cabos-guardias", "policia-nacional-basica", "mossos-esquadra"],
    competency: { es: "Motivo de la elección", ca: "Motiu de l'elecció" },
    prompt: {
      es: "¿Por qué este cuerpo y no otro trabajo de seguridad o de atención al público?",
      ca: "Per què aquest cos i no una altra feina de seguretat o d'atenció al públic?",
    },
    looksFor: {
      es: "Un motivo concreto y comprobable. No hace falta un discurso sobre la vocación.",
      ca: "Un motiu concret i comprovable. No cal un discurs sobre la vocació.",
    },
    structure: {
      es: "Qué conoces de la función, qué experiencia tuya se le parece y qué estás dispuesto a aceptar del puesto.",
      ca: "Què coneixes de la funció, quina experiència teva s'hi assembla i què estàs disposat a acceptar del lloc.",
    },
  },
  {
    id: "sacrificio",
    ...ITEM,
    slugs: ["guardia-civil-cabos-guardias"],
    competency: {
      es: "Espíritu de sacrificio y abnegación",
      ca: "Esperit de sacrifici i abnegació",
    },
    prompt: {
      es: "Cuéntame algo que mantuviste durante meses aunque te costara, y qué dejaste de hacer para sostenerlo.",
      ca: "Explica'm una cosa que vas mantenir durant mesos encara que et costés, i què vas deixar de fer per sostenir-la.",
    },
    looksFor: {
      es: "Una renuncia real, con tiempo y coste. No un adjetivo.",
      ca: "Una renúncia real, amb temps i cost. No un adjectiu.",
    },
    structure: {
      es: "Qué sostuviste, durante cuánto tiempo, qué sacrificaste y cómo acabó.",
      ca: "Què vas sostenir, durant quant de temps, què vas sacrificar i com va acabar.",
    },
  },
  {
    id: "meta",
    ...ITEM,
    slugs: ["policia-nacional-basica"],
    competency: { es: "Orientación hacia las metas", ca: "Orientació cap a les metes" },
    prompt: {
      es: "Elige una meta de más de un año. ¿Cómo supiste si ibas bien y qué cambiaste cuando no ibas bien?",
      ca: "Tria una meta de més d'un any. Com vas saber si anaves bé i què vas canviar quan no hi anaves?",
    },
    looksFor: {
      es: "Una meta con un criterio de avance, no solo el deseo de «ser policía».",
      ca: "Una meta amb un criteri d'avenç, no només el desig de «ser policia».",
    },
    structure: {
      es: "La meta, el indicador que mirabas, un momento en que no cuadraba y el ajuste.",
      ca: "La meta, l'indicador que miraves, un moment en què no quadrava i l'ajust.",
    },
  },
  {
    id: "presion",
    ...ITEM,
    slugs: [],
    competency: {
      es: "Autocontrol",
      ca: "Autocontrol",
    },
    prompt: {
      es: "Cuéntame una vez en la que tuviste que decidir rápido, con poca información y alguien esperando tu respuesta.",
      ca: "Explica'm una vegada en què vas haver de decidir de pressa, amb poca informació i algú esperant la teva resposta.",
    },
    looksFor: {
      es: "Si mantienes la calma y sabes explicar por qué elegiste. Vale más una decisión razonada que acabó regular que un éxito de suerte.",
      ca: "Si mantens la calma i saps explicar per què vas triar. Val més una decisió raonada que va acabar regular que un èxit de sort.",
    },
    structure: {
      es: "La situación, qué sabías y qué no, qué decidiste y por qué, y qué harías igual o distinto.",
      ca: "La situació, què sabies i què no, què vas decidir i per què, i què faries igual o diferent.",
    },
  },
  {
    id: "critica",
    ...ITEM,
    slugs: [],
    competency: {
      es: "Responsabilidad y madurez",
      ca: "Responsabilitat i maduresa",
    },
    prompt: {
      es: "Habla de una crítica que te hicieron y que te molestó. ¿Qué hiciste con ella?",
      ca: "Parla d'una crítica que et van fer i que et va molestar. Què en vas fer?",
    },
    looksFor: {
      es: "Si separas lo que te dolió de lo que tenía de razón, y si cambiaste algo visible.",
      ca: "Si separes el que et va doldre del que tenia de raó, i si vas canviar alguna cosa visible.",
    },
    structure: {
      es: "Quién te la hizo, qué decía, cómo reaccionaste en el momento y qué cambiaste después.",
      ca: "Qui te la va fer, què deia, com vas reaccionar en el moment i què vas canviar després.",
    },
  },
  {
    id: "calmar",
    ...ITEM,
    slugs: [],
    competency: {
      es: "Habilidades sociales y comunicación",
      ca: "Habilitats socials i comunicació",
    },
    prompt: {
      es: "Describe una vez en la que tuviste que tratar con alguien muy alterado. ¿Qué dijiste y qué hiciste?",
      ca: "Descriu una vegada en què vas haver de tractar amb algú molt alterat. Què vas dir i què vas fer?",
    },
    looksFor: {
      es: "Escucha, tono y límites. Buscan frases y gestos concretos, no «lo calmé».",
      ca: "Escolta, to i límits. Busquen frases i gestos concrets, no «el vaig calmar».",
    },
    structure: {
      es: "Quién era, por qué estaba así, las dos o tres cosas que hiciste y cómo terminó.",
      ca: "Qui era, per què estava així, les dues o tres coses que vas fer i com va acabar.",
    },
  },
  {
    id: "iniciativa",
    ...ITEM,
    slugs: [],
    competency: {
      es: "Responsabilidad y madurez",
      ca: "Responsabilitat i maduresa",
    },
    prompt: {
      es: "Cuéntame algo de lo que te hiciste cargo sin que nadie te lo pidiera.",
      ca: "Explica'm alguna cosa de la qual et vas fer càrrec sense que ningú t'ho demanés.",
    },
    looksFor: {
      es: "Si ves lo que hace falta y respondes de ello hasta el final, también cuando sale mal.",
      ca: "Si veus el que cal i en respons fins al final, també quan surt malament.",
    },
    structure: {
      es: "Qué viste, por qué lo asumiste tú, qué hiciste y qué resultado tuvo.",
      ca: "Què vas veure, per què ho vas assumir tu, què vas fer i quin resultat va tenir.",
    },
  },
  {
    id: "companero",
    ...ITEM,
    slugs: [],
    competency: {
      es: "Normas y conducta",
      ca: "Normes i conducta",
    },
    prompt: {
      es: "¿Qué harías si un compañero se saltara una norma pequeña delante de ti? Cuéntame algo parecido que te haya pasado.",
      ca: "Què faries si un company se saltés una norma petita davant teu? Explica'm alguna cosa semblant que t'hagi passat.",
    },
    looksFor: {
      es: "Que no tapes la falta ni dramatices. Que hables primero con la persona y sepas cuándo hay que comunicarlo.",
      ca: "Que no tapis la falta ni la dramatitzis. Que parlis primer amb la persona i sàpigues quan cal comunicar-ho.",
    },
    structure: {
      es: "Un caso real o muy parecido, qué hiciste o dirías, a quién y por qué en ese orden.",
      ca: "Un cas real o molt semblant, què vas fer o diries, a qui i per què en aquest ordre.",
    },
  },
  {
    id: "mejora",
    ...ITEM,
    slugs: [],
    competency: {
      es: "Autoconocimiento",
      ca: "Autoconeixement",
    },
    prompt: {
      es: "¿Qué rasgo tuyo te costaría más en el día a día del puesto y qué haces ya para mejorarlo?",
      ca: "Quin tret teu et costaria més en el dia a dia de la feina i què fas ja per millorar-lo?",
    },
    looksFor: {
      es: "Un punto débil real y relacionado con el trabajo, con una acción en marcha. Un «soy demasiado perfeccionista» no convence.",
      ca: "Un punt feble real i relacionat amb la feina, amb una acció en marxa. Un «sóc massa perfeccionista» no convenç.",
    },
    structure: {
      es: "El rasgo, una situación en la que se notó, qué haces ahora y cómo sabes si mejora.",
      ca: "El tret, una situació en què es va notar, què fas ara i com saps si millora.",
    },
  },
  {
    id: "turnos",
    ...ITEM,
    slugs: [],
    competency: {
      es: "Adaptación",
      ca: "Adaptació",
    },
    prompt: {
      es: "El puesto tiene turnos, noches y festivos. ¿Cómo lo has hablado con tu entorno y qué vas a cambiar?",
      ca: "La feina té torns, nits i festius. Com ho has parlat amb el teu entorn i què canviaràs?",
    },
    looksFor: {
      es: "Que conoces las condiciones reales y has pensado en ellas, no solo que «no hay problema».",
      ca: "Que coneixes les condicions reals i hi has pensat, no només que «no hi ha problema».",
    },
    structure: {
      es: "Qué sabes del horario, con quién lo has hablado, qué cambia en tu vida y qué te costará más.",
      ca: "Què saps de l'horari, amb qui ho has parlat, què canvia a la teva vida i què et costarà més.",
    },
  },
  {
    id: "diferente",
    ...ITEM,
    slugs: [],
    competency: {
      es: "Habilidades sociales y comunicación",
      ca: "Habilitats socials i comunicació",
    },
    prompt: {
      es: "Cuéntame una vez en la que tuviste que entenderte con alguien de edad, cultura o ideas muy distintas a las tuyas.",
      ca: "Explica'm una vegada en què et vas haver d'entendre amb algú d'edat, cultura o idees molt diferents de les teves.",
    },
    looksFor: {
      es: "Respeto y trato igual a todas las personas, con un ejemplo. Cuidado con los estereotipos al contarlo.",
      ca: "Respecte i tracte igual a totes les persones, amb un exemple. Compte amb els estereotips en explicar-ho.",
    },
    structure: {
      es: "Quién era, qué os separaba, qué hiciste para entenderos y qué aprendiste.",
      ca: "Qui era, què us separava, què vas fer per entendre-us i què en vas aprendre.",
    },
  },
  {
    id: "preparacion",
    ...ITEM,
    slugs: [],
    competency: {
      es: "Orientación a metas",
      ca: "Orientació a metes",
    },
    prompt: {
      es: "¿Cómo te estás preparando la oposición y qué haces cuando un mes no sale como esperabas?",
      ca: "Com t'estàs preparant l'oposició i què fas quan un mes no surt com esperaves?",
    },
    looksFor: {
      es: "Constancia y método. Datos concretos: horas, planificación, cómo mides el avance.",
      ca: "Constància i mètode. Dades concretes: hores, planificació, com mesures l'avenç.",
    },
    structure: {
      es: "Tu rutina real, cómo controlas el progreso, un mal momento y lo que cambiaste.",
      ca: "La teva rutina real, com controles el progrés, un mal moment i el que vas canviar.",
    },
  },
  {
    id: "biodata",
    ...ITEM,
    slugs: ["guardia-civil-cabos-guardias", "policia-nacional-basica"],
    competency: {
      es: "Coherencia con el cuestionario biográfico",
      ca: "Coherència amb el qüestionari biogràfic",
    },
    prompt: {
      es: "En tu cuestionario dices que dejaste unos estudios o un trabajo. ¿Por qué y qué hiciste después?",
      ca: "Al teu qüestionari dius que vas deixar uns estudis o una feina. Per què i què vas fer després?",
    },
    looksFor: {
      es: "Que lo que cuentas cuadra con lo que escribiste y que explicas el cambio sin culpar a otros.",
      ca: "Que el que expliques quadra amb el que vas escriure i que expliques el canvi sense culpar els altres.",
    },
    structure: {
      es: "Repasa antes tu cuestionario. Qué dejaste, el motivo real, qué hiciste a continuación y qué sacaste de ello.",
      ca: "Repassa abans el teu qüestionari. Què vas deixar, el motiu real, què vas fer tot seguit i què en vas treure.",
    },
  },
  {
    id: "destinos",
    ...ITEM,
    slugs: ["guardia-civil-cabos-guardias"],
    competency: {
      es: "Adaptación",
      ca: "Adaptació",
    },
    prompt: {
      es: "La Guardia Civil es un cuerpo de naturaleza militar con destinos en toda España. ¿Qué sabes de eso y cómo encaja en tu vida?",
      ca: "La Guàrdia Civil és un cos de naturalesa militar amb destinacions a tot Espanya. Què en saps i com encaixa a la teva vida?",
    },
    looksFor: {
      es: "Que conoces la disciplina, la jerarquía y la posibilidad de un destino lejos de casa, y que lo has asumido.",
      ca: "Que coneixes la disciplina, la jerarquia i la possibilitat d'una destinació lluny de casa, i que ho has assumit.",
    },
    structure: {
      es: "Qué sabes del cuerpo, qué te supone moverte y una experiencia tuya de adaptarte a un sitio o a unas normas nuevas.",
      ca: "Què saps del cos, què et suposa moure't i una experiència teva d'adaptar-te a un lloc o a unes normes noves.",
    },
  },
  {
    id: "circulo",
    ...ITEM,
    slugs: ["policia-nacional-basica"],
    competency: {
      es: "Socialización",
      ca: "Socialització",
    },
    prompt: {
      es: "Háblame de tu círculo de amigos y de tu familia. ¿Qué papel tienes en ellos?",
      ca: "Parla'm del teu cercle d'amics i de la teva família. Quin paper hi tens?",
    },
    looksFor: {
      es: "Relaciones estables y apoyo. No hace falta tener muchos amigos, sí saber describir cómo te relacionas.",
      ca: "Relacions estables i suport. No cal tenir molts amics, sí saber descriure com et relaciones.",
    },
    structure: {
      es: "Con quién te relacionas, desde cuándo, qué haces por los demás y qué hacen ellos por ti.",
      ca: "Amb qui et relaciones, des de quan, què fas pels altres i què fan ells per tu.",
    },
  },
  {
    id: "motivo-local",
    ...ITEM,
    slugs: ["guardia-urbana-barcelona", "policia-local"],
    competency: {
      es: "Motivación",
      ca: "Motivació",
    },
    prompt: {
      es: "¿Por qué policía en este municipio y no en otro cuerpo?",
      ca: "Per què policia en aquest municipi i no en un altre cos?",
    },
    looksFor: {
      es: "Que conoces la ciudad y el trabajo de una policía local, no que «es lo que salía».",
      ca: "Que coneixes la ciutat i la feina d'una policia local, no que «és el que sortia».",
    },
    structure: {
      es: "Qué sabes del municipio y de sus funciones, qué te une a él y qué te atrae del trabajo de proximidad.",
      ca: "Què saps del municipi i de les seves funcions, què t'hi uneix i què t'atrau de la feina de proximitat.",
    },
  },
  {
    id: "proximidad",
    ...ITEM,
    slugs: ["mossos-esquadra", "guardia-urbana-barcelona", "policia-local"],
    competency: {
      es: "Orientación al servicio",
      ca: "Orientació al servei",
    },
    prompt: {
      es: "Cuéntame una vez en la que ayudaste a alguien que no sabía a quién acudir.",
      ca: "Explica'm una vegada en què vas ajudar algú que no sabia a qui adreçar-se.",
    },
    looksFor: {
      es: "Trato cercano y útil: escuchar, orientar y seguir el caso, no solo «le indiqué».",
      ca: "Tracte proper i útil: escoltar, orientar i fer seguiment, no només «li vaig indicar».",
    },
    structure: {
      es: "Quién era, qué necesitaba, qué hiciste tú y cómo supiste que le había servido.",
      ca: "Qui era, què necessitava, què vas fer tu i com vas saber que li havia servit.",
    },
  },
  {
    id: "convivencia",
    ...ITEM,
    slugs: ["guardia-urbana-barcelona", "policia-local"],
    competency: {
      es: "Mediación",
      ca: "Mediació",
    },
    prompt: {
      es: "Un vecino se queja cada noche del ruido de un bar y el dueño dice que cumple. ¿Cómo lo abordarías?",
      ca: "Un veí es queixa cada nit del soroll d'un bar i el propietari diu que compleix. Com ho abordaries?",
    },
    looksFor: {
      es: "Que escuchas a las dos partes, compruebas los hechos y conoces el límite entre mediar y sancionar.",
      ca: "Que escoltes les dues parts, comproves els fets i coneixes el límit entre mediar i sancionar.",
    },
    structure: {
      es: "Primero escuchar, después comprobar, luego proponer, y qué harías si no funciona.",
      ca: "Primer escoltar, després comprovar, llavors proposar, i què faries si no funciona.",
    },
  },
];

export function questionsFor(slug: string): InterviewQuestion[] {
  return INTERVIEW_QUESTIONS.filter(
    (question) => question.slugs.length === 0 || question.slugs.includes(slug),
  );
}
