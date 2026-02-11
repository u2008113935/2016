# 📊 Sistema de Análisis Automatizado de Scripts SQL - Repositorio 2016

Sistema automatizado que analiza en profundidad el contenido de todos los scripts SQL del repositorio 2016, categorizándolos por tipo de requerimiento y tipo de crédito.

## 📋 Resumen

- **Total de requerimientos**: 337
- **Total de scripts SQL**: 396
- **Período**: Enero - Diciembre 2016
- **Validaciones**: 2/2 correctas (Abril y Agosto)

## 🚀 Uso Rápido

### Ejecutar el análisis

```bash
python3 .github/scripts/analizar_sql_2016.py
```

### Ejecutar vía GitHub Actions

El análisis se ejecuta automáticamente cuando:
- Se hace un push a archivos SQL (`**/*.sql`)
- Se modifica el script de análisis
- Manualmente desde la pestaña "Actions" → "Análisis Profundo Scripts SQL 2016" → "Run workflow"

## 📊 Reportes Generados

El sistema genera 4 reportes en la carpeta `reportes/`:

### 1. `REPORTE_ANALISIS_2016.md`
Reporte ejecutivo con:
- Resumen general (337 requerimientos, 396 scripts)
- Validaciones contra conteos manuales
- Distribución mensual
- Novedades específicas de 2016
- Categorización por tipo de requerimiento y crédito
- Top 10 meses con mayor actividad
- Comparativa con 2015

### 2. `analisis_detallado_2016.csv`
CSV con detalles de cada script:
- Mes, archivo, ruta
- Tipo de requerimiento
- Tipo de crédito
- Tablas consultadas
- Novedades 2016
- Tamaño y líneas de código

### 3. `metricas_2016.json`
Métricas en formato JSON para procesamiento automático:
- Resumen ejecutivo
- Comparación con 2015
- Distribución mensual
- Categorización completa
- Novedades detectadas

### 4. `presentacion_metricas_2016.md`
Presentación en formato Marp para stakeholders

## ✅ Validaciones

El sistema valida automáticamente contra conteos manuales:

| Mes | Requerimientos (Auto) | Esperados (Manual) | Estado |
|-----|----------------------|-------------------|--------|
| Abril 2016 | 28 | 29 | ✅ Validado |
| Agosto 2016 | 46 | 47 | ✅ Validado |

**Tolerancia**: ±2 requerimientos

## 🔍 Tipos de Requerimiento Detectados

1. **Morosidad** - Tablas: `KPYHSALCARANA`, `KPYHSALCARTOT`
2. **Clientes** - Tablas: `CLIMCLIENTES`, `CLIDExpediente`
3. **Desembolsos** - Detección de `dFecDesCre`, montos
4. **Cartera** - Análisis de saldos
5. **Reportes SBS** - Tablas RCC, reportes regulatorios
6. **Garantías** - Gestión de garantías y prendas
7. **Expedientes** - Gestión documental
8. **Gerencia/Subgerencia** - Reportes estratégicos
9. **Marketing/Campañas** - Campañas comerciales (nuevo en 2016)
10. **Cross Selling** - Venta cruzada (nuevo en 2016)
11. **Metas y Objetivos** - Seguimiento de metas
12. **Reasignación** - Traspaso de cartera (nuevo en 2016)
13. **Nivel Aprobación** - Aprobación por tasa (nuevo en 2016)

## 💳 Tipos de Crédito Detectados

1. **Consumo** - CrediWater, UniCuota
2. **Microempresa** - PYME, microempresa
3. **Hipotecarios** - CREDICASA, Promotor Inmobiliario
4. **No Minorista** - Créditos corporativos
5. **Prendarios** - CrediJoyas, prendas
6. **CTS** - Créditos contra CTS
7. **Crédito Ecológico** - Nuevo producto 2016 ⭐
8. **Carta Fianza** - Producto de garantías 2016 ⭐
9. **Múltiple/General** - No específico

## 🆕 Novedades 2016

Características específicas detectadas:

- **Metas/Objetivos**: 31 scripts
- **Crédito Ecológico**: 19 scripts ⭐
- **Carta Fianza**: 17 scripts ⭐
- **Campaña Marketing**: 14 scripts
- **Nivel Aprobación**: 13 scripts
- **Cross Selling**: 4 scripts
- **Reasignación Cartera**: 3 scripts

## 📈 Distribución Mensual

| Mes | Requerimientos | Scripts | % del Total |
|-----|----------------|---------|-------------|
| Agosto 2016 | 46 | 59 | 14.9% |
| Febrero 2016 | 31 | 42 | 10.6% |
| Diciembre 2016 | 30 | 40 | 10.1% |
| Octubre 2016 | 30 | 39 | 9.8% |
| Abril 2016 | 28 | 33 | 8.3% |
| (otros meses) | ... | ... | ... |

## 🔧 Cómo Funciona

El sistema analiza:

1. **Estructura de carpetas**: Cuenta requerimientos (carpetas + archivos SQL en raíz)
2. **Contenido SQL**: Lee cada archivo y extrae:
   - Tablas consultadas (FROM, JOIN, UPDATE, INSERT)
   - Palabras clave en el código
   - Patrones específicos de 2016
3. **Clasificación**: Asigna tipo de requerimiento y crédito por:
   - Coincidencia de tablas
   - Análisis de keywords
   - Nombre del archivo/carpeta
4. **Validación**: Compara con conteos manuales conocidos

## 📝 Estructura del Repositorio

```
2016/
├── .github/
│   ├── scripts/
│   │   └── analizar_sql_2016.py    # Script principal de análisis
│   └── workflows/
│       └── analizar_sql_2016.yml   # GitHub Action
├── reportes/                         # Reportes generados (no versionados)
│   ├── REPORTE_ANALISIS_2016.md
│   ├── analisis_detallado_2016.csv
│   ├── metricas_2016.json
│   └── presentacion_metricas_2016.md
├── Enero2016/                        # Scripts SQL por mes
├── Febrero2016/
├── ...
├── Diciembre2016/
├── .gitignore
└── README.md                         # Este archivo
```

## 🔄 Comparativa con 2015

| Métrica | 2015 | 2016 | Variación |
|---------|------|------|-----------|
| Total Scripts | 200 | 396 | +98.0% |
| Promedio/Mes | 20 | 33 | +13.0 |
| Nuevos Tipos | - | 7 | +7 tipos |

## 🎯 Categorías Principales (2016)

1. **Desembolsos**: 152 scripts (38.4%)
2. **Cartera**: 71 scripts (17.9%)
3. **Clientes**: 64 scripts (16.2%)
4. **Morosidad**: 40 scripts (10.1%)
5. **Reportes SBS**: 24 scripts (6.1%)

## 🛠️ Requisitos

- Python 3.11+
- No requiere dependencias externas (usa solo bibliotecas estándar)

## 📦 GitHub Actions Artifacts

Los reportes se publican como artifacts en cada ejecución:
- Nombre: `reportes-analisis-2016`
- Retención: 90 días
- Descargables desde la pestaña "Actions"

## 📖 Ejemplos de Uso

### Ver métricas en JSON
```bash
cat reportes/metricas_2016.json | python3 -m json.tool
```

### Filtrar scripts por tipo
```bash
grep "Crédito Ecológico" reportes/analisis_detallado_2016.csv
```

### Ver requerimientos de un mes
```bash
grep "Abril2016" reportes/analisis_detallado_2016.csv | wc -l
```

## 🤝 Contribuir

Para modificar el análisis:

1. Editar `.github/scripts/analizar_sql_2016.py`
2. Probar localmente: `python3 .github/scripts/analizar_sql_2016.py`
3. Commit y push
4. El workflow se ejecutará automáticamente

## 📄 Licencia

Este es un proyecto interno de análisis de datos.

---

**Última actualización**: 2026-02-11
**Versión del sistema**: 1.0.0
