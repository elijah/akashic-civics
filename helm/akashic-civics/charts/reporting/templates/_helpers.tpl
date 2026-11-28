{{- define "akashic-civics.reporting.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "akashic-civics.reporting.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{- define "akashic-civics.reporting.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "akashic-civics.reporting.labels" -}}
helm.sh/chart: {{ include "akashic-civics.reporting.chart" . }}
{{ include "akashic-civics.reporting.name" . }}/managed-by: {{ .Release.Service }}
{{- end }}

{{- define "akashic-civics.reporting.selectorLabels" -}}
app.kubernetes.io/name: {{ include "akashic-civics.reporting.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}