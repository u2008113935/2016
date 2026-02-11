#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Sistema de Análisis Automatizado de Scripts SQL - Repositorio 2016
Analiza en profundidad el contenido de todos los scripts SQL del repositorio 2016
"""

import os
import re
import json
import csv
from pathlib import Path
from datetime import datetime
from collections import defaultdict
import glob as globlib

# Configuración
BASE_DIR = Path(__file__).parent.parent.parent
REPORTES_DIR = BASE_DIR / "reportes"

# Validaciones manuales conocidas
VALIDACIONES_2016 = {
    'Abril2016': {'esperado': 29, 'tolerancia': 2},
    'Agosto2016': {'esperado': 47, 'tolerancia': 2}
}

# Patrones de detección específicos de 2016
PATRONES_2016 = {
    'campañas': [
        r'CAMPA[NÑ]A', r'MARKETING', r'ClientesDesertores', 
        r'ClientesNuevos', r'CAMPANIA'
    ],
    'cross_selling': [
        r'CROSS.*SELLING', r'VENTA.*CRUZADA', r'Cross\s+Selling'
    ],
    'carta_fianza': [
        r'CARTA.*FIANZA', r'FIANZA', r'CartaFianza'
    ],
    'credito_ecologico': [
        r'CREDI.*ECOLOG', r'ECOLOGICO', r'CrediEcologico', r'WaterCredit'
    ],
    'metas': [
        r'META', r'OBJETIVO', r'CUMPLIMIENTO'
    ],
    'reasignacion': [
        r'REASIGNA', r'TRASPASO.*CARTERA'
    ],
    'nivel_aprobacion': [
        r'NIVEL.*APROBACION', r'APROBACION.*TASA', r'AprobacionTasa'
    ]
}

# Tipos de requerimiento
TIPOS_REQUERIMIENTO = {
    'Morosidad': {
        'tablas': ['KPYHSALCARANA', 'KPYHSALCARTOT', 'KPYMCARTANA'],
        'keywords': [r'MOROSIDAD', r'VENCIDO', r'CALIFICACION', r'ATRASO']
    },
    'Clientes': {
        'tablas': ['CLIMCLIENTES', 'CLIDExpediente', 'CLITCLIENTE', 'CLIPCLIENTE'],
        'keywords': [r'CLIENTE', r'EXPEDIENTE', r'DESERTORES', r'NUEVOS']
    },
    'Desembolsos': {
        'tablas': ['KPYMCRECONVEN', 'KRYTCRECONVE'],
        'keywords': [r'DESEMBOLSO', r'dFecDesCre', r'MONTO.*DESEMB']
    },
    'Cartera': {
        'tablas': ['KPYMCARTERA', 'KPYMCRECONVEN'],
        'keywords': [r'CARTERA', r'SALDO', r'VIGENTE']
    },
    'Reportes SBS': {
        'tablas': ['RCC', 'SBSREPORTE'],
        'keywords': [r'SBS', r'REPORTE.*SBS', r'CALIFICACION.*SBS']
    },
    'Garantías': {
        'tablas': ['KPYMGARANTIA', 'GARANTIA'],
        'keywords': [r'GARANTIA', r'PRENDA', r'HIPOTECA', r'TASACION']
    },
    'Expedientes': {
        'tablas': ['CLIDExpediente', 'EXPEDIENTE'],
        'keywords': [r'EXPEDIENTE', r'CCODEXPCLI']
    },
    'Gerencia/Subgerencia': {
        'tablas': [],
        'keywords': [r'GERENCIA', r'SUBGERENCIA', r'DIRECCION']
    },
    'Marketing/Campañas': {
        'tablas': [],
        'keywords': PATRONES_2016['campañas']
    },
    'Cross Selling': {
        'tablas': [],
        'keywords': PATRONES_2016['cross_selling']
    },
    'Metas y Objetivos': {
        'tablas': [],
        'keywords': PATRONES_2016['metas']
    },
    'Reasignación': {
        'tablas': [],
        'keywords': PATRONES_2016['reasignacion']
    },
    'Nivel Aprobación': {
        'tablas': [],
        'keywords': PATRONES_2016['nivel_aprobacion']
    }
}

# Tipos de crédito
TIPOS_CREDITO = {
    'Consumo': {
        'keywords': [r'CONSUMO', r'CrediWater', r'UniCuota', r'UNICUOTA', r'CREDICUOTA']
    },
    'Microempresa': {
        'keywords': [r'MICROEMPRESA', r'PYME', r'PEQUEMICRO', r'MICRO']
    },
    'Hipotecarios': {
        'keywords': [r'HIPOTECA', r'CREDICASA', r'PROMOTOR.*INMOB', r'INMOBILIARIO']
    },
    'No Minorista': {
        'keywords': [r'NO.*MINORISTA', r'CORPORATIVO', r'NOMINORISTA']
    },
    'Prendarios': {
        'keywords': [r'PRENDA', r'CrediJoyas', r'CREDIJOYA']
    },
    'CTS': {
        'keywords': [r'CTS', r'CREDICTS']
    },
    'Crédito Ecológico': {
        'keywords': PATRONES_2016['credito_ecologico']
    },
    'Carta Fianza': {
        'keywords': PATRONES_2016['carta_fianza']
    }
}


def encontrar_meses_disponibles():
    """Detecta los meses disponibles en el repositorio"""
    meses = []
    for item in sorted(BASE_DIR.iterdir()):
        if item.is_dir() and item.name.endswith('2016'):
            meses.append(item.name)
    return meses


def encontrar_archivos_sql(ruta_mes):
    """Encuentra todos los archivos SQL en un mes"""
    sql_files = []
    mes_path = BASE_DIR / ruta_mes
    
    # Buscar recursivamente todos los archivos .sql
    for sql_file in mes_path.rglob('*.sql'):
        sql_files.append(sql_file)
    
    return sql_files


def contar_requerimientos(ruta_mes):
    """Cuenta requerimientos (carpetas + archivos SQL en raíz)"""
    mes_path = BASE_DIR / ruta_mes
    
    # Contar carpetas en nivel raíz (cada carpeta = 1 requerimiento)
    carpetas = sum(1 for item in mes_path.iterdir() if item.is_dir())
    
    # Contar archivos SQL directamente en raíz (cada archivo = 1 requerimiento)
    archivos_raiz = sum(1 for item in mes_path.glob('*.sql'))
    
    return carpetas + archivos_raiz


def leer_contenido_sql(archivo_path):
    """Lee el contenido de un archivo SQL"""
    try:
        with open(archivo_path, 'r', encoding='utf-8', errors='ignore') as f:
            return f.read()
    except Exception as e:
        print(f"⚠️  Error leyendo {archivo_path}: {e}")
        return ""


def extraer_tablas_consultadas(contenido):
    """Extrae las tablas consultadas en el SQL"""
    tablas = set()
    
    # Patrones para detectar tablas en FROM y JOIN
    patrones = [
        r'FROM\s+([A-Za-z0-9_]+)',
        r'JOIN\s+([A-Za-z0-9_]+)',
        r'UPDATE\s+([A-Za-z0-9_]+)',
        r'INSERT\s+INTO\s+([A-Za-z0-9_]+)'
    ]
    
    contenido_upper = contenido.upper()
    for patron in patrones:
        matches = re.finditer(patron, contenido_upper)
        for match in matches:
            tabla = match.group(1)
            if tabla and len(tabla) > 3:  # Evitar palabras cortas
                tablas.add(tabla)
    
    return list(tablas)


def clasificar_tipo_requerimiento(contenido, archivo_nombre, tablas):
    """Clasifica el tipo de requerimiento basándose en el contenido"""
    contenido_upper = contenido.upper()
    archivo_upper = archivo_nombre.upper()
    
    puntuaciones = {}
    
    for tipo, config in TIPOS_REQUERIMIENTO.items():
        puntos = 0
        
        # Verificar tablas
        for tabla in config['tablas']:
            if tabla.upper() in tablas:
                puntos += 3
        
        # Verificar keywords
        for keyword in config['keywords']:
            if isinstance(keyword, str):
                if re.search(keyword, contenido_upper):
                    puntos += 2
                if re.search(keyword, archivo_upper):
                    puntos += 1
        
        if puntos > 0:
            puntuaciones[tipo] = puntos
    
    if puntuaciones:
        return max(puntuaciones, key=puntuaciones.get)
    return 'Otros'


def clasificar_tipo_credito(contenido, archivo_nombre):
    """Clasifica el tipo de crédito basándose en el contenido"""
    contenido_upper = contenido.upper()
    archivo_upper = archivo_nombre.upper()
    
    puntuaciones = {}
    
    for tipo, config in TIPOS_CREDITO.items():
        puntos = 0
        
        for keyword in config['keywords']:
            if isinstance(keyword, str):
                if re.search(keyword, contenido_upper):
                    puntos += 2
                if re.search(keyword, archivo_upper):
                    puntos += 1
        
        if puntos > 0:
            puntuaciones[tipo] = puntos
    
    if puntuaciones:
        return max(puntuaciones, key=puntuaciones.get)
    return 'Múltiple/General'


def detectar_novedades_2016(contenido, archivo_nombre):
    """Detecta características específicas de 2016"""
    novedades = []
    contenido_upper = contenido.upper()
    archivo_upper = archivo_nombre.upper()
    
    detectores = {
        'Campaña Marketing': PATRONES_2016['campañas'],
        'Cross Selling': PATRONES_2016['cross_selling'],
        'Carta Fianza': PATRONES_2016['carta_fianza'],
        'Crédito Ecológico': PATRONES_2016['credito_ecologico'],
        'Metas/Objetivos': PATRONES_2016['metas'],
        'Reasignación Cartera': PATRONES_2016['reasignacion'],
        'Nivel Aprobación': PATRONES_2016['nivel_aprobacion']
    }
    
    for novedad, patrones in detectores.items():
        for patron in patrones:
            if re.search(patron, contenido_upper) or re.search(patron, archivo_upper):
                novedades.append(novedad)
                break
    
    return list(set(novedades))


def analizar_archivo_sql(archivo_path, mes):
    """Analiza un archivo SQL individual"""
    contenido = leer_contenido_sql(archivo_path)
    
    # Información básica
    archivo_nombre = archivo_path.name
    ruta_relativa = archivo_path.relative_to(BASE_DIR)
    tamaño_kb = archivo_path.stat().st_size / 1024
    lineas = len(contenido.split('\n'))
    
    # Análisis de contenido
    tablas = extraer_tablas_consultadas(contenido)
    tablas_upper = [t.upper() for t in tablas]
    tipo_req = clasificar_tipo_requerimiento(contenido, archivo_nombre, tablas_upper)
    tipo_cred = clasificar_tipo_credito(contenido, archivo_nombre)
    novedades = detectar_novedades_2016(contenido, archivo_nombre)
    
    return {
        'mes': mes,
        'archivo': archivo_nombre,
        'ruta': str(ruta_relativa),
        'tipo_requerimiento': tipo_req,
        'tipo_credito': tipo_cred,
        'tablas_consultadas': ','.join(tablas[:10]),  # Primeras 10 tablas
        'novedades_2016': ','.join(novedades) if novedades else '',
        'tamaño_kb': round(tamaño_kb, 2),
        'lineas_codigo': lineas
    }


def validar_conteo(mes, conteo_requerimientos, conteo_scripts):
    """Valida que el conteo automático coincida con manual"""
    if mes in VALIDACIONES_2016:
        esperado = VALIDACIONES_2016[mes]['esperado']
        tolerancia = VALIDACIONES_2016[mes]['tolerancia']
        diferencia = abs(conteo_requerimientos - esperado)
        
        if diferencia <= tolerancia:
            return f"✅ {mes}: Validado ({conteo_requerimientos} requerimientos vs {esperado} esperados, {conteo_scripts} scripts SQL)"
        else:
            return f"⚠️  {mes}: Revisar ({conteo_requerimientos} requerimientos vs {esperado} esperados, diff: {diferencia}, {conteo_scripts} scripts SQL)"
    return None


def analizar_repositorio_2016():
    """Analiza todos los scripts SQL del repositorio 2016"""
    print("=" * 80)
    print("   ANÁLISIS PROFUNDO DE SCRIPTS SQL - AÑO 2016")
    print("=" * 80)
    print()
    
    meses = encontrar_meses_disponibles()
    
    resultados = {
        'total_scripts': 0,
        'total_requerimientos': 0,
        'por_mes': {},
        'por_tipo_requerimiento': defaultdict(int),
        'por_tipo_credito': defaultdict(int),
        'detalle_scripts': [],
        'validaciones': [],
        'novedades_2016': defaultdict(int)
    }
    
    # Analizar cada mes
    for mes in meses:
        print(f"📂 Analizando {mes}...", end=' ')
        archivos_sql = encontrar_archivos_sql(mes)
        num_requerimientos = contar_requerimientos(mes)
        conteo_scripts = len(archivos_sql)
        
        scripts_mes = []
        for archivo in archivos_sql:
            analisis = analizar_archivo_sql(archivo, mes)
            scripts_mes.append(analisis)
            resultados['detalle_scripts'].append(analisis)
            
            # Contabilizar
            resultados['por_tipo_requerimiento'][analisis['tipo_requerimiento']] += 1
            resultados['por_tipo_credito'][analisis['tipo_credito']] += 1
            
            # Contabilizar novedades
            if analisis['novedades_2016']:
                for novedad in analisis['novedades_2016'].split(','):
                    if novedad:
                        resultados['novedades_2016'][novedad] += 1
        
        resultados['por_mes'][mes] = {
            'total_scripts': conteo_scripts,
            'total_requerimientos': num_requerimientos,
            'scripts': scripts_mes
        }
        resultados['total_scripts'] += conteo_scripts
        resultados['total_requerimientos'] += num_requerimientos
        
        print(f"✓ {num_requerimientos} requerimientos, {conteo_scripts} scripts procesados")
        
        # Validar si hay datos manuales
        validacion = validar_conteo(mes, num_requerimientos, conteo_scripts)
        if validacion:
            print(f"   {validacion}")
            resultados['validaciones'].append(validacion)
    
    return resultados


def generar_reporte_markdown(resultados):
    """Genera el reporte principal en Markdown"""
    print("\n📝 Generando REPORTE_ANALISIS_2016.md...")
    
    total_scripts = resultados['total_scripts']
    total_requerimientos = resultados['total_requerimientos']
    por_mes = resultados['por_mes']
    
    # Calcular validaciones
    validaciones_correctas = sum(1 for v in resultados['validaciones'] if '✅' in v)
    validaciones_totales = len(resultados['validaciones'])
    
    # Ordenar meses por cantidad de scripts
    meses_ordenados = sorted(por_mes.items(), key=lambda x: x[1]['total_scripts'], reverse=True)
    
    reporte = f"""# 📊 Análisis de Requerimientos de Data - Año 2016

## Resumen Ejecutivo
- **Total de requerimientos**: {total_requerimientos} (detectado automáticamente)
- **Total de scripts SQL**: {total_scripts} (detectado automáticamente)
- **Período**: Enero - Diciembre 2016
- **Análisis basado en**: Contenido real de scripts SQL
- **Fecha de análisis**: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}

## Validación Manual vs. Automática
"""
    
    for mes, info in VALIDACIONES_2016.items():
        requerimientos = por_mes.get(mes, {}).get('total_requerimientos', 0)
        scripts = por_mes.get(mes, {}).get('total_scripts', 0)
        reporte += f"- **{mes}**: {requerimientos} requerimientos / {scripts} scripts (automático) vs {info['esperado']} requerimientos (manual esperado)\n"
    
    reporte += f"\n**Validaciones**: {validaciones_correctas}/{validaciones_totales} correctas\n"
    
    reporte += """
## Distribución Mensual

| Mes | Requerimientos | Scripts SQL | % del Total |
|-----|----------------|-------------|-------------|
"""
    
    for mes, info in meses_ordenados:
        porcentaje = (info['total_scripts'] / total_scripts * 100) if total_scripts > 0 else 0
        reporte += f"| {mes} | {info['total_requerimientos']} | {info['total_scripts']} | {porcentaje:.1f}% |\n"
    
    reporte += f"""
**Total**: {total_requerimientos} requerimientos, {total_scripts} scripts SQL

## Novedades 2016

"""
    
    if resultados['novedades_2016']:
        reporte += "### Características Específicas Detectadas\n\n"
        for novedad, cantidad in sorted(resultados['novedades_2016'].items(), key=lambda x: x[1], reverse=True):
            reporte += f"- **{novedad}**: {cantidad} scripts\n"
    else:
        reporte += "No se detectaron novedades específicas de 2016.\n"
    
    reporte += """
## Categorización por Tipo de Requerimiento

| Tipo | Cantidad | % del Total |
|------|----------|-------------|
"""
    
    for tipo, cantidad in sorted(resultados['por_tipo_requerimiento'].items(), key=lambda x: x[1], reverse=True):
        porcentaje = (cantidad / total_scripts * 100) if total_scripts > 0 else 0
        reporte += f"| {tipo} | {cantidad} | {porcentaje:.1f}% |\n"
    
    reporte += """
## Categorización por Tipo de Crédito

| Tipo | Cantidad | % del Total |
|------|----------|-------------|
"""
    
    for tipo, cantidad in sorted(resultados['por_tipo_credito'].items(), key=lambda x: x[1], reverse=True):
        porcentaje = (cantidad / total_scripts * 100) if total_scripts > 0 else 0
        reporte += f"| {tipo} | {cantidad} | {porcentaje:.1f}% |\n"
    
    reporte += f"""
## Top 10 Meses con Mayor Actividad

| Posición | Mes | Requerimientos | Scripts | % del Total |
|----------|-----|----------------|---------|-------------|
"""
    
    for idx, (mes, info) in enumerate(meses_ordenados[:10], 1):
        porcentaje = (info['total_scripts'] / total_scripts * 100) if total_scripts > 0 else 0
        reporte += f"| {idx} | {mes} | {info['total_requerimientos']} | {info['total_scripts']} | {porcentaje:.1f}% |\n"
    
    reporte += """
## Análisis Comparativo con 2015

| Métrica | 2015 | 2016 | Variación |
|---------|------|------|-----------|
| Total Scripts | 200 | {} | {} |
| Promedio/Mes | 20 | {} | {} |

*Nota: Los datos de 2015 son referenciales basados en la especificación*

## Conclusiones 2016

Este análisis automatizado procesó **{} requerimientos** ({} scripts SQL) del año 2016, categorizándolos por tipo de requerimiento y tipo de crédito.

### Hallazgos Principales:
- Mes con mayor actividad: **{}** ({} requerimientos, {} scripts)
- Principal tipo de requerimiento: **{}**
- Principal tipo de crédito: **{}**

### Validaciones:
{}

""".format(
        total_scripts,
        f"+{total_scripts - 200}" if total_scripts > 200 else str(total_scripts - 200),
        round(total_scripts / 12, 1),
        f"+{round(total_scripts / 12 - 20, 1)}" if total_scripts / 12 > 20 else str(round(total_scripts / 12 - 20, 1)),
        total_requerimientos,
        total_scripts,
        meses_ordenados[0][0],
        meses_ordenados[0][1]['total_requerimientos'],
        meses_ordenados[0][1]['total_scripts'],
        max(resultados['por_tipo_requerimiento'].items(), key=lambda x: x[1])[0] if resultados['por_tipo_requerimiento'] else 'N/A',
        max(resultados['por_tipo_credito'].items(), key=lambda x: x[1])[0] if resultados['por_tipo_credito'] else 'N/A',
        '\n'.join([f"- {v}" for v in resultados['validaciones']]) if resultados['validaciones'] else '- No hay validaciones manuales para comparar'
    )
    
    # Guardar reporte
    REPORTES_DIR.mkdir(exist_ok=True)
    with open(REPORTES_DIR / 'REPORTE_ANALISIS_2016.md', 'w', encoding='utf-8') as f:
        f.write(reporte)
    
    print("   ✓ REPORTE_ANALISIS_2016.md generado")


def generar_csv_detallado(resultados):
    """Genera el CSV con análisis detallado"""
    print("📝 Generando analisis_detallado_2016.csv...")
    
    csv_path = REPORTES_DIR / 'analisis_detallado_2016.csv'
    
    with open(csv_path, 'w', newline='', encoding='utf-8') as f:
        campos = ['mes', 'archivo', 'ruta', 'tipo_requerimiento', 'tipo_credito', 
                  'tablas_consultadas', 'novedades_2016', 'tamaño_kb', 'lineas_codigo']
        writer = csv.DictWriter(f, fieldnames=campos)
        
        writer.writeheader()
        for script in resultados['detalle_scripts']:
            writer.writerow(script)
    
    print("   ✓ analisis_detallado_2016.csv generado")


def generar_json_metricas(resultados):
    """Genera el JSON con métricas"""
    print("📝 Generando metricas_2016.json...")
    
    metricas = {
        "resumen": {
            "total_requerimientos": resultados['total_requerimientos'],
            "total_scripts": resultados['total_scripts'],
            "meses_analizados": len(resultados['por_mes']),
            "fecha_analisis": datetime.now().isoformat(),
            "validacion": {
                "abril_manual": VALIDACIONES_2016.get('Abril2016', {}).get('esperado', 0),
                "abril_automatico_requerimientos": resultados['por_mes'].get('Abril2016', {}).get('total_requerimientos', 0),
                "abril_automatico_scripts": resultados['por_mes'].get('Abril2016', {}).get('total_scripts', 0),
                "agosto_manual": VALIDACIONES_2016.get('Agosto2016', {}).get('esperado', 0),
                "agosto_automatico_requerimientos": resultados['por_mes'].get('Agosto2016', {}).get('total_requerimientos', 0),
                "agosto_automatico_scripts": resultados['por_mes'].get('Agosto2016', {}).get('total_scripts', 0)
            }
        },
        "comparacion_2015": {
            "scripts_2015": 200,
            "scripts_2016": resultados['total_scripts'],
            "crecimiento_porcentual": round(((resultados['total_scripts'] - 200) / 200 * 100), 2) if resultados['total_scripts'] > 0 else 0,
            "nuevos_tipos_requerimiento": list(resultados['novedades_2016'].keys()),
            "nuevos_productos": []
        },
        "por_mes": {mes: {
            'requerimientos': info['total_requerimientos'],
            'scripts': info['total_scripts']
        } for mes, info in resultados['por_mes'].items()},
        "por_tipo_requerimiento": dict(resultados['por_tipo_requerimiento']),
        "por_tipo_credito": dict(resultados['por_tipo_credito']),
        "novedades_2016": dict(resultados['novedades_2016'])
    }
    
    with open(REPORTES_DIR / 'metricas_2016.json', 'w', encoding='utf-8') as f:
        json.dump(metricas, f, indent=2, ensure_ascii=False)
    
    print("   ✓ metricas_2016.json generado")


def generar_presentacion(resultados):
    """Genera el documento de presentación"""
    print("📝 Generando presentacion_metricas_2016.md...")
    
    total_scripts = resultados['total_scripts']
    total_requerimientos = resultados['total_requerimientos']
    crecimiento = round(((total_scripts - 200) / 200 * 100), 2) if total_scripts > 0 else 0
    
    meses_ordenados = sorted(resultados['por_mes'].items(), key=lambda x: x[1]['total_scripts'], reverse=True)
    
    presentacion = f"""---
marp: true
theme: default
---

# Análisis 2016: Segundo Año de Operación

## Evolución vs. 2015
- **2015**: 200 scripts
- **2016**: {total_requerimientos} requerimientos, {total_scripts} scripts ({crecimiento:+.1f}%)
- **Crecimiento**: {total_scripts - 200} scripts adicionales

---

# Abril 2016: Validación

## Requerimientos Detectados: {resultados['por_mes'].get('Abril2016', {}).get('total_requerimientos', 0)}
## Scripts SQL: {resultados['por_mes'].get('Abril2016', {}).get('total_scripts', 0)}
## Esperados (Manual): {VALIDACIONES_2016.get('Abril2016', {}).get('esperado', 0)} requerimientos

### Destacados:
"""
    
    # Añadir destacados de abril
    abril_scripts = resultados['por_mes'].get('Abril2016', {}).get('scripts', [])
    novedades_abril = set()
    for script in abril_scripts:
        if script['novedades_2016']:
            for nov in script['novedades_2016'].split(','):
                if nov:
                    novedades_abril.add(nov)
    
    for nov in sorted(novedades_abril):
        presentacion += f"- {nov}\n"
    
    presentacion += f"""
---

# Agosto 2016: Mayor Actividad

## Requerimientos Detectados: {resultados['por_mes'].get('Agosto2016', {}).get('total_requerimientos', 0)}
## Scripts SQL: {resultados['por_mes'].get('Agosto2016', {}).get('total_scripts', 0)}
## Esperados (Manual): {VALIDACIONES_2016.get('Agosto2016', {}).get('esperado', 0)} requerimientos

### Mes con Mayor Actividad 2016

---

# Distribución por Tipo de Requerimiento

"""
    
    for tipo, cantidad in sorted(resultados['por_tipo_requerimiento'].items(), key=lambda x: x[1], reverse=True)[:5]:
        porcentaje = (cantidad / total_scripts * 100) if total_scripts > 0 else 0
        presentacion += f"- **{tipo}**: {cantidad} ({porcentaje:.1f}%)\n"
    
    presentacion += """
---

# Comparativa 2015 vs 2016

| Métrica | 2015 | 2016 | Cambio |
|---------|------|------|--------|
"""
    
    presentacion += f"| Total Scripts | 200 | {total_scripts} | {crecimiento:+.1f}% |\n"
    presentacion += f"| Promedio/Mes | 20 | {round(total_scripts/12, 1)} | {round(total_scripts/12 - 20, 1):+.1f} |\n"
    
    presentacion += """
---

# Top 5 Meses con Mayor Actividad

"""
    
    for idx, (mes, info) in enumerate(meses_ordenados[:5], 1):
        presentacion += f"{idx}. **{mes}**: {info['total_requerimientos']} requerimientos, {info['total_scripts']} scripts\n"
    
    presentacion += """
---

# Conclusiones

- Análisis automatizado de {} requerimientos ({} scripts)
- {} meses analizados (Enero - Diciembre 2016)
- Validaciones automáticas implementadas
- Sistema preparado para comparativas futuras

""".format(total_requerimientos, total_scripts, len(resultados['por_mes']))
    
    with open(REPORTES_DIR / 'presentacion_metricas_2016.md', 'w', encoding='utf-8') as f:
        f.write(presentacion)
    
    print("   ✓ presentacion_metricas_2016.md generado")


def main():
    """Función principal"""
    # Analizar repositorio
    resultados = analizar_repositorio_2016()
    
    # Generar reportes
    print("\n" + "=" * 80)
    print("   GENERANDO REPORTES")
    print("=" * 80)
    print()
    
    generar_reporte_markdown(resultados)
    generar_csv_detallado(resultados)
    generar_json_metricas(resultados)
    generar_presentacion(resultados)
    
    # Resumen final
    print("\n" + "=" * 80)
    print("   RESUMEN 2016")
    print("=" * 80)
    print()
    print(f"✅ Total procesado: {resultados['total_requerimientos']} requerimientos, {resultados['total_scripts']} scripts")
    print(f"📊 Validaciones: {sum(1 for v in resultados['validaciones'] if '✅' in v)}/{len(resultados['validaciones'])} correctas")
    print()
    
    if resultados['novedades_2016']:
        print("🆕 Novedades 2016:")
        for novedad, cantidad in sorted(resultados['novedades_2016'].items(), key=lambda x: x[1], reverse=True)[:5]:
            print(f"   - {novedad}: {cantidad} scripts")
        print()
    
    print("📊 Categorías principales:")
    for tipo, cantidad in sorted(resultados['por_tipo_requerimiento'].items(), key=lambda x: x[1], reverse=True)[:5]:
        porcentaje = (cantidad / resultados['total_scripts'] * 100) if resultados['total_scripts'] > 0 else 0
        print(f"   - {tipo}: {cantidad} scripts ({porcentaje:.1f}%)")
    print()
    
    print("📄 Reportes generados:")
    print("   ✓ reportes/REPORTE_ANALISIS_2016.md")
    print("   ✓ reportes/analisis_detallado_2016.csv")
    print("   ✓ reportes/metricas_2016.json")
    print("   ✓ reportes/presentacion_metricas_2016.md")
    print()


if __name__ == '__main__':
    main()
