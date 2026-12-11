{{/* vim: set filetype=mustache: */}}

{{/* Common labels */}}
{{- define "valkeyStandalone.labels" -}}
app.kubernetes.io/name: {{ .Values.valkeyStandalone.name | default .Release.Name }}
helm.sh/chart: {{ .Chart.Name }}-{{ .Chart.Version | replace "+" "_" }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
app.kubernetes.io/instance: {{ .Values.valkeyStandalone.name | default .Release.Name }}
app.kubernetes.io/version: {{ .Chart.AppVersion }}
app.kubernetes.io/component: middleware
{{- end -}}
