#!/usr/bin/env python3
"""Ampliación del banco de Correos: +30 preguntas por tema (240 → 600)."""
from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "content" / "correos-personal-laboral"

# Copia local de SRC/TOPICS/Q: no importar build_correos.py, que reescribe el lote original.
SRC = {
    "bases": {
        "title": "Primer desarrollo de las bases de ingreso de personal laboral fijo, Grupo IV (Correos, 14/10/2022)",
        "url": "https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf",
        "kind": "web_oficial",
        "publisher": "Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.",
        "published_on": "2022-10-14",
    },
    "l43": {
        "title": "Ley 43/2010, del servicio postal universal (texto consolidado, BOE)",
        "url": "https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139",
        "kind": "boe",
        "publisher": "Agencia Estatal Boletín Oficial del Estado",
        "published_on": None,
    },
    "lopdgdd": {
        "title": "Ley Orgánica 3/2018, de Protección de Datos Personales y garantía de los derechos digitales (BOE)",
        "url": "https://www.boe.es/buscar/act.php?id=BOE-A-2018-16673",
        "kind": "boe",
        "publisher": "Agencia Estatal Boletín Oficial del Estado",
        "published_on": None,
    },
    "lprl": {
        "title": "Ley 31/1995, de Prevención de Riesgos Laborales (texto consolidado, BOE)",
        "url": "https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292",
        "kind": "boe",
        "publisher": "Agencia Estatal Boletín Oficial del Estado",
        "published_on": None,
    },
    "loi": {
        "title": "Ley Orgánica 3/2007, para la igualdad efectiva de mujeres y hombres (BOE)",
        "url": "https://www.boe.es/buscar/act.php?id=BOE-A-2007-6115",
        "kind": "boe",
        "publisher": "Agencia Estatal Boletín Oficial del Estado",
        "published_on": None,
    },
    "lbc": {
        "title": "Ley 10/2010, de prevención del blanqueo de capitales y de la financiación del terrorismo (BOE)",
        "url": "https://www.boe.es/buscar/act.php?id=BOE-A-2010-6737",
        "kind": "boe",
        "publisher": "Agencia Estatal Boletín Oficial del Estado",
        "published_on": None,
    },
    "ltrans": {
        "title": "Ley 19/2013, de transparencia, acceso a la información pública y buen gobierno (BOE)",
        "url": "https://www.boe.es/buscar/act.php?id=BOE-A-2013-12887",
        "kind": "boe",
        "publisher": "Agencia Estatal Boletín Oficial del Estado",
        "published_on": None,
    },
    "paq": {
        "title": "Correos · Envíos nacionales (particulares)",
        "url": "https://www.correos.es/es/es/particulares/enviar/envios-nacionales",
        "kind": "web_oficial",
        "publisher": "Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.",
        "published_on": None,
    },
    "citypaq": {
        "title": "Correos · Citypaq",
        "url": "https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq",
        "kind": "web_oficial",
        "publisher": "Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.",
        "published_on": None,
    },
    "premium": {
        "title": "Correos · Paq Premium",
        "url": "https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium",
        "kind": "web_oficial",
        "publisher": "Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.",
        "published_on": None,
    },
    "recibir": {
        "title": "Correos · Recibir y gestionar la entrega",
        "url": "https://www.correos.es/es/es/particulares/recibir",
        "kind": "web_oficial",
        "publisher": "Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.",
        "published_on": None,
    },
    "enviar": {
        "title": "Correos · Enviar",
        "url": "https://www.correos.es/es/es/particulares/enviar",
        "kind": "web_oficial",
        "publisher": "Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.",
        "published_on": None,
    },
}

TOPICS = [
    ("01", "correos-01-marco-normativo", "Tema 1. Correos: marco normativo postal y naturaleza jurídica. Organismos reguladores nacionales e internacionales. Organizaciones postales internacionales en las que participa o tienen vinculación con Correos. Organización del Grupo Correos. Correos y su adaptación a los cambios", "l43"),
    ("02", "correos-02-personas-igualdad-prl", "Tema 2. Experiencia de personas en Correos. Diversidad, Inclusión e Igualdad. Prevención de riesgos y bienestar. Responsabilidad Social Corporativa (RSC). Objetivos de Desarrollo Sostenible (ODS). Ejes de la sostenibilidad en Correos. Emprendimiento e Innovación", "lprl"),
    ("03", "correos-03-comunicacion-paqueteria", "Tema 3. Productos y servicios: Comunicación. Paquetería de Correos y de Correos Express. Servicios e-commerce y Citypaq", "paq"),
    ("04", "correos-04-oficinas-financieros", "Tema 4. Productos y servicios: En Oficinas. Servicios Financieros. Soluciones Digitales. Filatelia", "l43"),
    ("05", "correos-05-nuevos-negocios", "Tema 5. Nuevas líneas de negocio: Correos Logística. Correos Frío. Otros negocios", "enviar"),
    ("06", "correos-06-herramientas", "Tema 6. Herramientas. Funciones y utilidad", "l43"),
    ("07", "correos-07-admision", "Tema 7. Procesos operativos I: Admisión", "l43"),
    ("08", "correos-08-tratamiento-transporte", "Tema 8. Procesos operativos II: Tratamiento y Transporte", "l43"),
    ("09", "correos-09-distribucion-entrega", "Tema 9. Procesos operativos III: Distribución y Entrega", "l43"),
    ("10", "correos-10-cliente-calidad", "Tema 10. El cliente: Atención al cliente y calidad. Protocolos de Ventas", "l43"),
    ("11", "correos-11-internacional-aduanas", "Tema 11. Internacionalización y Aduanas", "l43"),
    ("12", "correos-12-cumplimiento", "Tema 12. Normas de cumplimiento: Protección de datos. Prevención de Blanqueo de Capitales. Compromiso ético y transparencia. Seguridad de la Información y Ciberseguridad", "lopdgdd"),
]


def Q(src, ref, stem, options, correct, explanation, excerpt, difficulty=2):
    return {
        "src": src,
        "ref": ref,
        "stem": stem,
        "options": options,
        "correct": correct,
        "difficulty": difficulty,
        "explanation": explanation,
        "excerpt": excerpt,
        "excerpt_status": "completo",
    }


def items():
    B: dict[str, list] = {}

    B["01"] = [
        Q("l43", "Art. 3.14 Ley 43/2010", "Según el artículo 3.14 de la Ley 43/2010, el usuario es:",
          ["Solo el empleado de Correos que reparte.",
           "La persona natural o jurídica o ente sin personalidad beneficiaria de un servicio postal como remitente o destinatario.",
           "Únicamente el operador designado.",
           "Cualquier transportista de mercancías peligrosas."],
          1, "La definición incluye a remitente y destinatario y remite a los derechos del título II.",
          "«Usuario»: la persona natural o jurídica o ente sin personalidad beneficiaria de la prestación de un servicio postal como remitente o como destinatario y titular de los derechos a que se refiere el Título II de esta ley."),
        Q("l43", "Art. 3.10 Ley 43/2010", "La autorización administrativa, según el artículo 3.10, es aquella que:",
          ["Sustituye al DNI del destinatario.",
           "Permite la prestación de servicios postales de acuerdo con lo previsto en la ley.",
           "Autoriza a abrir cualquier envío.",
           "Exime del secreto postal."],
          1, "El art. 3.10 define la autorización administrativa en el ámbito postal.",
          "«Autorización administrativa»: aquella que permite la prestación de servicios postales de acuerdo con lo previsto en esta ley."),
        Q("l43", "Art. 3.11 Ley 43/2010", "Los requisitos esenciales del artículo 3.11 son:",
          ["Solo tarifas comerciales.",
           "Motivos de interés general y de carácter no económico recogidos en el artículo 40.2.",
           "Únicamente el peso máximo de los paquetes.",
           "Las normas internas de cada oficina."],
          1, "Sirven de fundamento para las condiciones de prestación de los servicios postales.",
          "«Requisitos esenciales»: son motivos de interés general y de carácter no económico recogidos en el apartado 2 del artículo 40 que sirven como fundamento para la determinación de las condiciones de prestación de los servicios postales."),
        Q("l43", "Art. 3.17 Ley 43/2010", "Los servicios prestados según tarifa por unidad son aquellos cuyo precio:",
          ["Se pacta siempre en secreto.",
           "Figura en las condiciones generales aplicables a los envíos postales individuales.",
           "Lo fija el destinatario al recoger el envío.",
           "Solo existe para envíos internacionales."],
          1, "El art. 3.17 se refiere a envíos individuales según condiciones generales.",
          "«Servicios prestados según tarifa por unidad»: servicios postales cuyo precio figure en las condiciones generales del operador designado o de los operadores que actúen en el ámbito del servicio postal universal aplicables a los envíos postales individuales."),
        Q("l43", "Art. 3.18 Ley 43/2010", "El remitente, según el artículo 3.18, es:",
          ["Quien recibe el envío en destino.",
           "La persona física, jurídica o entidad sin personalidad de quien proceden los envíos postales.",
           "El cartero de la sección.",
           "La Comisión Nacional del Sector Postal."],
          1, "La definición identifica el origen del envío.",
          "«Remitente»: la persona física, jurídica o entidad sin personalidad de quien proceden los envíos postales."),
        Q("l43", "Art. 4 párrafo 2 Ley 43/2010", "Hay régimen de autoprestación cuando los servicios postales:",
          ["Los presta cualquier operador con autorización.",
           "Los efectúa directamente el propio remitente o un tercero que actúa en exclusiva para él.",
           "Se limitan a telegramas.",
           "Solo cubren Ceuta y Melilla."],
          1, "El art. 4 exige, si interviene un tercero, que cubra todo el proceso postal.",
          "Se entiende que existe régimen de autoprestación cuando la prestación de los servicios postales se efectúe directamente por el propio remitente de los envíos, o bien cuando se realice valiéndose de un tercero que actúe, en exclusiva, para el mismo."),
        Q("l43", "Art. 3.2 párrafo 3 Ley 43/2010", "Las dimensiones mínimas y máximas de los envíos postales son las establecidas:",
          ["Por cada ayuntamiento.",
           "En las disposiciones pertinentes adoptadas por la Unión Postal Universal.",
           "Por el destinatario en el aviso de llegada.",
           "Solo en el convenio colectivo de Correos."],
          1, "La ley remite a las normas de la UPU.",
          "Las dimensiones mínimas y máximas de los envíos postales considerados serán las establecidas en las disposiciones pertinentes adoptadas por la Unión Postal Universal."),
        Q("l43", "Art. 8 párrafo 2 Ley 43/2010", "El alcance del servicio postal universal debe responder, entre otros, a los principios de:",
          ["Monopolio y secreto comercial.",
           "Cohesión social y territorial, no discriminación, continuidad, eficacia y eficiencia.",
           "Solo rentabilidad de las oficinas urbanas.",
           "Exclusión de las zonas rurales."],
          1, "El art. 8 enumera esos principios y la adecuación a las necesidades de los usuarios.",
          "deberán responder a los principios de cohesión social y territorial, no discriminación por razón de cualquier circunstancia o condición personal, social o geográfica, continuidad, eficacia y eficiencia en el servicio"),
        Q("l43", "Art. 8 párrafo 3 Ley 43/2010", "Para el adecuado cumplimiento de las obligaciones de servicio público, el Estado:",
          ["Deja el servicio sin operador designado.",
           "Designa un operador y establece medios y garantías suficientes.",
           "Privatiza de forma obligatoria todas las oficinas.",
           "Crea un impuesto municipal por cada carta."],
          1, "El art. 8 vincula la garantía estatal a la designación y a las obligaciones de servicio público.",
          "el Estado garantizará, mediante la designación de un operador y el establecimiento de medios y garantías suficientes, el adecuado cumplimiento de las obligaciones de servicio público del servicio postal universal."),
        Q("l43", "Art. 22.3 Ley 43/2010", "El Plan de Prestación del Servicio Postal Universal lo aprueba:",
          ["Cada oficina de Correos.",
           "El Gobierno.",
           "El destinatario del envío.",
           "La Unión Postal Universal en exclusiva."],
          1, "El art. 22.3 atribuye la aprobación del Plan al Gobierno, con informe de la CNSP y del Consejo Superior Postal.",
          "la prestación del servicio postal universal se realizará de conformidad con las previsiones legalmente establecidas y las que se contengan en el Plan de Prestación del Servicio Postal Universal aprobado por el Gobierno"),
        Q("l43", "Art. 22.3 contrato Ley 43/2010", "El contrato regulador del servicio postal universal tiene naturaleza de:",
          ["Contrato laboral del cartero.",
           "Contrato administrativo especial.",
           "Contrato de seguro privado.",
           "Arrendamiento de local."],
          1, "Así lo califica el art. 22.3.",
          "Dicho contrato tendrá naturaleza de contrato administrativo especial."),
        Q("l43", "Art. 22.2 Ley 43/2010", "Tras el plazo de 15 años de la disposición adicional primera, se podrá designar:",
          ["Solo a un operador extranjero sin establecimiento en España.",
           "A una o varias empresas como proveedores del servicio universal para cubrir todo el territorio.",
           "Únicamente a los ayuntamientos.",
           "A ningún operador, porque el servicio desaparece."],
          1, "El art. 22.2 prevé una o varias empresas y cobertura de todo el territorio.",
          "Transcurrido el plazo de 15 años a que se refiere la Disposición adicional primera de esta ley se podrá designar a una o varias empresas como proveedores del servicio universal de modo que quede cubierto la totalidad del territorio nacional."),
        Q("l43", "Art. 22.5 Ley 43/2010", "El Gobierno puede imponer al operador designado otras obligaciones de servicio público cuando lo exijan, entre otras, razones de:",
          ["Conveniencia comercial de un competidor.",
           "Interés general o de cohesión social o territorial, o para salvaguardar procesos electorales.",
           "Publicidad de una marca privada.",
           "Cierre de oficinas rentables."],
          1, "El art. 22.5 enumera esas razones y exige compensación.",
          "El Gobierno podrá imponer al operador designado para prestar el servicio postal universal otras obligaciones de servicio público, cuando así lo exijan razones de interés general o de cohesión social o territorial"),
        Q("l43", "Art. 26.1 Ley 43/2010", "El operador designado debe llevar una contabilidad analítica que permita:",
          ["Ocultar el coste de cada servicio.",
           "Conocer el coste de la prestación de los diferentes servicios.",
           "Fijar el precio del sello sin control.",
           "Eliminar las cuentas separadas."],
          1, "El art. 26.1 exige contabilidad analítica y cuentas separadas.",
          "El operador designado deberá llevar una contabilidad analítica, que permita conocer el coste de la prestación de los diferentes servicios."),
        Q("l43", "Art. 34.2 Ley 43/2010", "El operador designado debe comunicar a la Comisión Nacional del Sector Postal los nuevos precios de servicios con obligaciones de servicio público con al menos:",
          ["Un día de antelación.",
           "Tres meses de antelación a la fecha prevista para su aplicación.",
           "Diez años de antelación.",
           "Ninguna antelación."],
          1, "El art. 34.2 fija tres meses y exige memoria justificativa.",
          "deberá comunicar a la Comisión Nacional del Sector Postal tanto el establecimiento de nuevos precios como la modificación de los precios ya vigentes de los servicios prestados con obligaciones de servicio público con, al menos, tres meses de antelación"),
        Q("l43", "Art. 34.4 Ley 43/2010", "Para servicios con obligaciones de servicio público, se pueden establecer precios máximos y mínimos para:",
          ["Impedir la asequibilidad.",
           "Garantizar el cumplimiento de los principios de precios asequibles, transparentes y no discriminatorios.",
           "Eliminar el servicio universal.",
           "Obligar a usar solo mensajería privada."],
          1, "El art. 34.4 remite a los principios del apartado 1 y permite precios uniformes.",
          "podrá establecer precios máximos y mínimos, con el fin de garantizar el cumplimiento de los principios indicados en el apartado 1 del presente artículo."),
        Q("l43", "Art. 35.1 Ley 43/2010", "Si el operador designado aplica descuentos a envíos masivos, debe:",
          ["Reservarlos a un único cliente sin publicidad.",
           "Respetar transparencia y no discriminación y ofrecerlos a otros usuarios en condiciones similares.",
           "Prohibirlos a las pymes.",
           "Aplicarlos solo fuera de España."],
          1, "El art. 35.1 extiende los mismos descuentos a particulares, pymes y entidades en condiciones similares.",
          "deberá respetar los principios de transparencia y no discriminación, tanto en lo que se refiere a los precios como a las condiciones asociadas."),
        Q("l43", "Art. 37.2.b Ley 43/2010", "Además de los servicios del servicio postal universal, la ley distingue:",
          ["Solo servicios militares.",
           "Servicios no incluidos en el ámbito del servicio postal universal.",
           "Únicamente el telégrafo.",
           "Servicios sin destinatario obligatorio."],
          1, "El art. 37.2 clasifica los servicios en incluidos y no incluidos en el servicio universal.",
          "b) Servicios no incluidos en el ámbito del servicio postal universal."),
        Q("l43", "Art. 38.1 Ley 43/2010", "Para prestar servicios postales hay que cumplir las condiciones de la ley:",
          ["Solo si el operador es extranjero.",
           "Incluso si se actúa en nombre, representación o por cuenta de otro operador.",
           "Únicamente en envíos certificados.",
           "Nunca si hay contrato privado."],
          1, "El art. 38.1 extiende las condiciones a quienes actúan por cuenta de otro operador.",
          "Para la prestación de servicios postales se requerirá el cumplimiento de las condiciones establecidas en esta ley, incluso para aquellos operadores que actúen en nombre, representación o por cuenta de otro u otros operadores postales."),
        Q("l43", "Art. 38.2 Ley 43/2010", "El operador debe disponer, al menos, de:",
          ["Una flota aérea propia.",
           "Un establecimiento permanente en territorio español.",
           "Cien oficinas en cada provincia.",
           "Un banco propio."],
          1, "El art. 38.2 exige establecimiento permanente y comunicación al Registro.",
          "En todo caso el operador deberá disponer de, al menos, un establecimiento permanente en territorio español"),
        Q("l43", "Art. 39.1 Ley 43/2010", "El Registro General de Empresas Prestadoras de Servicios Postales:",
          ["Es secreto y depende de cada oficina.",
           "Depende de la Comisión Nacional del Sector Postal y tiene carácter público.",
           "Solo inscribe a Correos Express.",
           "Lo gestiona cada comunidad autónoma en exclusiva."],
          1, "El art. 39.1 fija dependencia y publicidad del Registro.",
          "el Registro General de Empresas Prestadoras de Servicios Postales, que dependerá de la Comisión Nacional del Sector Postal y tendrá carácter público."),
        Q("l43", "Art. 40.1 Ley 43/2010", "Quienes pretendan prestar servicios postales no incluidos en el servicio postal universal deben presentar previamente:",
          ["Una licencia municipal de obras.",
           "Una declaración responsable ante la Comisión Nacional del Sector Postal.",
           "Un examen de oposición.",
           "Un aval bancario del destinatario."],
          1, "El art. 40.1 exige declaración responsable previa.",
          "Quienes pretendan prestar servicios postales no incluidos en el ámbito del servicio postal universal deberán presentar previamente a la Comisión Nacional del Sector Postal una declaración responsable"),
        Q("l43", "Art. 40.2 Ley 43/2010", "Entre los requisitos esenciales figura el respeto a:",
          ["La publicidad comercial de un operador.",
           "La inviolabilidad de la correspondencia y la protección de datos y de la privacidad.",
           "El uso exclusivo de un único embalaje.",
           "La prohibición de oficinas rurales."],
          1, "El art. 40.2 cita el art. 18.3 CE y la protección de datos y privacidad.",
          "el respeto, conforme al artículo 18.3 de la Constitución Española, al derecho a la inviolabilidad de la correspondencia, la obligación de protección de los datos y de la privacidad"),
        Q("l43", "Art. 3.16 independencia Ley 43/2010", "Las autoridades nacionales de reglamentación ejercen sus funciones:",
          ["Bajo dependencia orgánica del operador designado.",
           "Con plena independencia orgánica y funcional de los operadores postales y del operador designado.",
           "Solo cuando lo autorice el destinatario.",
           "Únicamente en periodo electoral."],
          1, "El art. 3.16 exige independencia respecto de los operadores.",
          "Estas autoridades ejercerán sus funciones con plena independencia orgánica y funcional de los operadores postales y del operador designado."),
        Q("l43", "Art. 3.8 exclusión Ley 43/2010", "Queda excluido de la definición de operador postal:",
          ["Cualquier empresa con autorización.",
           "El tercero que presta servicios postales en exclusiva para un único remitente en régimen de autoprestación.",
           "El operador designado.",
           "Cualquier oficina de Correos."],
          1, "El art. 3.8 excluye ese supuesto de autoprestación.",
          "El tercero que preste servicios postales en exclusiva para un único remitente que actúe en régimen de autoprestación queda excluido de esta definición."),
        Q("l43", "Art. 4 párrafo 2 in fine Ley 43/2010", "Si la autoprestación se hace mediante un tercero, los servicios de ese tercero deben comprender:",
          ["Solo el transporte aéreo.",
           "La totalidad del proceso postal de recogida, admisión, clasificación, transporte, distribución y entrega.",
           "Únicamente la venta de sellos.",
           "Solo la atención telefónica."],
          1, "El art. 4 exige el proceso postal completo.",
          "los servicios prestados al remitente por el tercero deberán comprender la totalidad del proceso postal de recogida, admisión, clasificación, transporte, distribución y entrega de los envíos."),
        Q("l43", "Art. 22.5 compensación Ley 43/2010", "La imposición de obligaciones adicionales de servicio público debe ser objeto de:",
          ["Sanción al usuario.",
           "Compensación.",
           "Supresión del secreto postal.",
           "Cierre de la red de oficinas."],
          1, "El art. 22.5 cierra con la compensación de esas obligaciones.",
          "La imposición de obligaciones adicionales de servicio público deberá ser objeto de compensación."),
        Q("l43", "Art. 26.1 cuentas Ley 43/2010", "El operador designado debe llevar cuentas separadas para diferenciar:",
          ["Solo los envíos urgentes de los ordinarios de una misma oficina.",
           "Los servicios y productos del servicio universal y los demás que no forman parte de él.",
           "Únicamente los ingresos de filatelia.",
           "Las cartas de un mismo remitente."],
          1, "El art. 26.1 exige separación entre servicio universal y el resto.",
          "llevará en sus sistemas de contabilidad interna cuentas separadas de modo que se diferencie claramente entre cada uno los servicios y productos que forman parte del servicio universal y los demás servicios y productos que no forman parte del mismo."),
        Q("l43", "Art. 34.2 publicación Ley 43/2010", "Los precios de los servicios con obligaciones de servicio público se publican:",
          ["Solo en el tablón de una oficina.",
           "En los sitios web de la Comisión y del operador designado.",
           "Únicamente en el BOE de hace diez años.",
           "Nunca, porque son secretos."],
          1, "El art. 34.2 impone esa doble publicación.",
          "Los precios serán publicados en los sitios web de la Comisión y del operador designado."),
        Q("bases", "Anexo III, tema 1 (ampliación)", "El tema 1 del programa oficial menciona expresamente:",
          ["Solo el Código de Circulación.",
           "Organismos reguladores nacionales e internacionales y organizaciones postales internacionales vinculadas con Correos.",
           "Únicamente técnicas de soldadura.",
           "Solo el Reglamento de explosivos."],
          1, "El Anexo III del primer desarrollo de 14/10/2022 incluye esos contenidos en el tema 1.",
          "Organismos reguladores nacionales e internacionales. Organizaciones postales internacionales en las que participa o tienen vinculación con Correos."),
    ]

    return B


def more():
    """Temas 2-12. Separado para mantener el módulo legible."""
    from correos_ampliacion_rest import fill
    return fill(Q)


def write_amp():
    for old in OUT.glob("*-amp.json"):
        old.unlink()
    bank = items()
    bank.update(more())
    existing_stems = set()
    for p in OUT.glob("*.json"):
        if p.name.endswith("-amp.json"):
            continue
        data = json.loads(p.read_text(encoding="utf-8"))
        for q in data.get("questions", []):
            existing_stems.add(q["stem"].strip().lower())
    total = 0
    for n, slug, title, _default in TOPICS:
        qs = bank[n]
        if len(qs) != 30:
            raise SystemExit(f"{slug}: se esperaban 30 preguntas nuevas, hay {len(qs)}")
        stems = [q["stem"].strip().lower() for q in qs]
        if len(set(stems)) != 30:
            raise SystemExit(f"{slug}: enunciados repetidos en la ampliación")
        for s in stems:
            if s in existing_stems:
                raise SystemExit(f"{slug}: enunciado ya existente: {s}")
        by_src: dict[str, list] = {}
        for q in qs:
            if len(q["options"]) != 4:
                raise SystemExit(f"{slug}: se exigen 4 opciones")
            if q["correct"] not in (0, 1, 2, 3):
                raise SystemExit(f"{slug}: índice correcto inválido")
            by_src.setdefault(q["src"], []).append(q)
        for src_key, group in by_src.items():
            payload = {
                "meta": {
                    "set": f"{slug}-{src_key}-amp-v1",
                    "exam": "correos-personal-laboral",
                    "also_exams": [],
                    "topic": title,
                    "topic_slug": slug,
                    "locale": "es",
                    "category": slug.replace("-", "_"),
                    "author": "Grok (borrador, pendiente de revisión humana)",
                    "created": "2026-12-28",
                    "source": SRC[src_key],
                    "notes": "Ampliación original (+30 por tema). Excerpt literal de fuente oficial. No copia exámenes ni bancos de academias. No inventa procedimientos internos del documento de referencia de 2022.",
                },
                "questions": [
                    {
                        "ref": q["ref"],
                        "stem": q["stem"],
                        "options": q["options"],
                        "correct": q["correct"],
                        "difficulty": q["difficulty"],
                        "explanation": q["explanation"],
                        "excerpt": q["excerpt"],
                        "excerpt_status": q["excerpt_status"],
                    }
                    for q in group
                ],
            }
            path = OUT / f"{slug}-{src_key}-amp.json"
            path.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
            total += len(group)
    print(f"escritas {total} preguntas de ampliación")


if __name__ == "__main__":
    write_amp()
