{{/* vim: set filetype=mustache: */}}

{{/* Common labels */}}
{{- define "valkeyOperator.labels" -}}
app.kubernetes.io/name: {{ .Values.valkeyOperator.name }}
helm.sh/chart: {{ .Chart.Name }}-{{ .Chart.Version | replace "+" "_" }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/version: {{ .Chart.AppVersion }}
{{- end -}}

{{/* Selector labels */}}
{{- define "valkeyOperator.selectorLabels" -}}
name: {{ .Values.valkeyOperator.name }}
{{- end -}}
