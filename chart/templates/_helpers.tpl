{{/* Chart name (overridable). */}}
{{- define "miniweb.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/* Common labels. */}}
{{- define "miniweb.labels" -}}
app.kubernetes.io/name: {{ include "miniweb.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ .Chart.Name }}-{{ .Chart.Version }}
app: {{ include "miniweb.name" . }}
{{- end -}}

{{/* Selector labels (stable across upgrades). */}}
{{- define "miniweb.selectorLabels" -}}
app: {{ include "miniweb.name" . }}
{{- end -}}
